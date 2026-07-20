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
 * Servlet handling modifications to existing patient records (UPDATE).
 * Performs format validations, duplicate checks, and writes to database atomically with UPDATE audit logging.
 */
public class UpdatePatientServlet extends HttpServlet {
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

        String idStr = request.getParameter("id");
        if (idStr == null || idStr.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/patients?action=list");
            return;
        }

        try {
            int id = Integer.parseInt(idStr.trim());
            Patient patient = patientDAO.getPatientById(id);
            if (patient != null) {
                request.setAttribute("patient", patient);
                request.setAttribute("formAction", "edit");
                request.getRequestDispatcher("/jsp/patient-form.jsp").forward(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/patients?action=list");
            }
        } catch (Throwable e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/jsp/error.jsp?message=Error loading patient details: " + e.getMessage());
        }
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

        // Retrieve fields including ID
        String idStr = request.getParameter("id");
        String name = request.getParameter("name");
        String ageStr = request.getParameter("age");
        String gender = request.getParameter("gender");
        String bloodGroup = request.getParameter("bloodGroup");
        String disease = request.getParameter("disease");
        String doctor = request.getParameter("doctor");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String admissionDateStr = request.getParameter("admissionDate");

        if (ValidationUtil.isEmpty(idStr) || ValidationUtil.isEmpty(name) || 
            ValidationUtil.isEmpty(ageStr) || ValidationUtil.isEmpty(gender) || 
            ValidationUtil.isEmpty(bloodGroup) || ValidationUtil.isEmpty(disease) || 
            ValidationUtil.isEmpty(doctor) || ValidationUtil.isEmpty(phone) || 
            ValidationUtil.isEmpty(address)) {
            
            request.setAttribute("errorMessage", "All fields are mandatory.");
            request.setAttribute("formAction", "edit");
            request.getRequestDispatcher("/jsp/patient-form.jsp").forward(request, response);
            return;
        }

        int id = -1;
        int age = -1;
        try {
            id = Integer.parseInt(idStr.trim());
            age = Integer.parseInt(ageStr.trim());
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "Invalid numeric values provided.");
            request.setAttribute("formAction", "edit");
            request.getRequestDispatcher("/jsp/patient-form.jsp").forward(request, response);
            return;
        }

        // Field validations
        if (!ValidationUtil.isValidAge(age)) {
            request.setAttribute("errorMessage", "Age must be between 0 and 125.");
            request.setAttribute("formAction", "edit");
            request.getRequestDispatcher("/jsp/patient-form.jsp").forward(request, response);
            return;
        }

        if (!ValidationUtil.isValidPhone(phone)) {
            request.setAttribute("errorMessage", "Invalid Phone number format.");
            request.setAttribute("formAction", "edit");
            request.getRequestDispatcher("/jsp/patient-form.jsp").forward(request, response);
            return;
        }

        try {
            // Confirm the updated patient name and phone is not duplicated elsewhere
            if (patientDAO.isPatientExistsForOther(name.trim(), phone.trim(), id)) {
                request.setAttribute("errorMessage", "Another patient record is already using this Name and Phone combination.");
                
                Patient currentPatient = patientDAO.getPatientById(id);
                request.setAttribute("patient", currentPatient);
                request.setAttribute("formAction", "edit");
                request.getRequestDispatcher("/jsp/patient-form.jsp").forward(request, response);
                return;
            }

            Patient patient = new Patient();
            patient.setPatientId(id);
            patient.setName(name.trim());
            patient.setAge(age);
            patient.setGender(gender.trim());
            patient.setBloodGroup(bloodGroup.trim());
            patient.setDisease(disease.trim());
            patient.setDoctor(doctor.trim());
            patient.setPhone(phone.trim());
            patient.setAddress(address.trim());
            
            if (admissionDateStr != null && !admissionDateStr.trim().isEmpty()) {
                patient.setAdmissionDate(Timestamp.valueOf(admissionDateStr.trim()));
            } else {
                patient.setAdmissionDate(new Timestamp(System.currentTimeMillis()));
            }

            // Commit modifications (PatientDAO wraps this with UPDATE audit log in transaction)
            boolean success = patientDAO.updatePatient(patient, username, role);
            
            if (success) {
                request.getSession().setAttribute("successMessage", "Patient record updated successfully!");
                response.sendRedirect(request.getContextPath() + "/patients?action=list");
            } else {
                request.setAttribute("errorMessage", "Failed to update patient record.");
                request.setAttribute("patient", patient);
                request.setAttribute("formAction", "edit");
                request.getRequestDispatcher("/jsp/patient-form.jsp").forward(request, response);
            }
        } catch (Throwable e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "Database error occurred: " + e.getMessage());
            request.setAttribute("formAction", "edit");
            request.getRequestDispatcher("/jsp/patient-form.jsp").forward(request, response);
        }
    }
}
