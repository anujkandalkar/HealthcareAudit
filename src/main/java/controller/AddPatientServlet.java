package controller;

import java.io.IOException;
import java.sql.SQLException;
import java.sql.Timestamp;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import dao.PatientDAO;
import model.Patient;
import util.ValidationUtil;

/**
 * Servlet handling new patient registration (CREATE).
 * Validates demographic data and executes a transaction-safe database insert with audit logging.
 */
public class AddPatientServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final PatientDAO patientDAO = new PatientDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String role = (String) session.getAttribute("role");
        if (!"ADMIN".equalsIgnoreCase(role)) {
            response.sendRedirect(request.getContextPath() + "/jsp/error.jsp?message=Access Denied. Admin privilege required.");
            return;
        }

        // Set action to 'add' so the form knows how to configure itself
        request.setAttribute("formAction", "add");
        request.getRequestDispatcher("/jsp/patient-form.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String username = (String) session.getAttribute("username");
        String role = (String) session.getAttribute("role");

        if (!"ADMIN".equalsIgnoreCase(role)) {
            response.sendRedirect(request.getContextPath() + "/jsp/error.jsp?message=Access Denied. Admin privilege required.");
            return;
        }

        // Retrieve form fields
        String name = request.getParameter("name");
        String ageStr = request.getParameter("age");
        String gender = request.getParameter("gender");
        String bloodGroup = request.getParameter("bloodGroup");
        String disease = request.getParameter("disease");
        String doctor = request.getParameter("doctor");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");

        // Validate required fields
        if (ValidationUtil.isEmpty(name) || ValidationUtil.isEmpty(ageStr) || 
            ValidationUtil.isEmpty(gender) || ValidationUtil.isEmpty(bloodGroup) || 
            ValidationUtil.isEmpty(disease) || ValidationUtil.isEmpty(doctor) || 
            ValidationUtil.isEmpty(phone) || ValidationUtil.isEmpty(address)) {
            
            request.setAttribute("errorMessage", "All fields are mandatory.");
            request.setAttribute("formAction", "add");
            request.getRequestDispatcher("/jsp/patient-form.jsp").forward(request, response);
            return;
        }

        int age = -1;
        try {
            age = Integer.parseInt(ageStr.trim());
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "Age must be a valid number.");
            request.setAttribute("formAction", "add");
            request.getRequestDispatcher("/jsp/patient-form.jsp").forward(request, response);
            return;
        }

        // Validate formats
        if (!ValidationUtil.isValidAge(age)) {
            request.setAttribute("errorMessage", "Age must be a positive integer between 0 and 125.");
            request.setAttribute("formAction", "add");
            request.getRequestDispatcher("/jsp/patient-form.jsp").forward(request, response);
            return;
        }

        if (!ValidationUtil.isValidPhone(phone)) {
            request.setAttribute("errorMessage", "Invalid Phone number format.");
            request.setAttribute("formAction", "add");
            request.getRequestDispatcher("/jsp/patient-form.jsp").forward(request, response);
            return;
        }

        try {
            // Check for duplicate patient (same name and phone)
            if (patientDAO.isPatientExists(name.trim(), phone.trim())) {
                request.setAttribute("errorMessage", "Patient record with this Name and Phone number already exists.");
                request.setAttribute("formAction", "add");
                request.getRequestDispatcher("/jsp/patient-form.jsp").forward(request, response);
                return;
            }

            // Create Patient model object
            Patient patient = new Patient();
            patient.setName(name.trim());
            patient.setAge(age);
            patient.setGender(gender.trim());
            patient.setBloodGroup(bloodGroup.trim());
            patient.setDisease(disease.trim());
            patient.setDoctor(doctor.trim());
            patient.setPhone(phone.trim());
            patient.setAddress(address.trim());
            patient.setAdmissionDate(new Timestamp(System.currentTimeMillis()));

            // Add patient (PatientDAO wraps this with CREATE audit log entry in transaction)
            boolean success = patientDAO.addPatient(patient, username, role);
            
            if (success) {
                request.getSession().setAttribute("successMessage", "Patient record created successfully!");
                response.sendRedirect(request.getContextPath() + "/patients?action=list");
            } else {
                request.setAttribute("errorMessage", "Failed to save patient record. Please check inputs.");
                request.setAttribute("formAction", "add");
                request.getRequestDispatcher("/jsp/patient-form.jsp").forward(request, response);
            }

        } catch (Throwable e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "Database error occurred: " + e.getMessage());
            request.setAttribute("formAction", "add");
            request.getRequestDispatcher("/jsp/patient-form.jsp").forward(request, response);
        }
    }
}
