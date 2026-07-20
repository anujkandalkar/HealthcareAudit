package controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import dao.AuditDAO;
import dao.PatientDAO;
import model.AuditLog;
import model.Patient;

/**
 * Servlet handling patient listing and detailed chart view (READ).
 * Verifies ADMIN access and records 'READ' action logs in the audit trail.
 */
public class PatientServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final PatientDAO patientDAO = new PatientDAO();
    private final AuditDAO auditDAO = new AuditDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String username = (String) session.getAttribute("username");
        String role = (String) session.getAttribute("role");

        // Restrict patient management views to ADMIN role
        if (!"ADMIN".equalsIgnoreCase(role)) {
            response.sendRedirect(request.getContextPath() + "/jsp/error.jsp?message=Access Denied. Admin privilege required.");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }

        try {
            if ("view".equalsIgnoreCase(action)) {
                // View patient details
                String idStr = request.getParameter("id");
                if (idStr == null || idStr.trim().isEmpty()) {
                    response.sendRedirect(request.getContextPath() + "/patients?action=list");
                    return;
                }
                int patientId = Integer.parseInt(idStr.trim());
                Patient patient = patientDAO.getPatientById(patientId);
                
                if (patient != null) {
                    // Record 'READ' audit log for clinical access audit compliance (HIPAA)
                    AuditLog log = new AuditLog();
                    log.setUsername(username);
                    log.setAction("READ");
                    log.setPatientId(patientId);
                    log.setDetails("Accessed patient health chart details for: " + patient.getName() + " (Patient ID: " + patientId + ")");
                    auditDAO.insertLog(log);
                    
                    request.setAttribute("patient", patient);
                    request.getRequestDispatcher("/jsp/patient-view.jsp").forward(request, response);
                } else {
                    response.sendRedirect(request.getContextPath() + "/patients?action=list");
                }
            } else {
                // List all patients
                List<Patient> patients = patientDAO.getAllPatients();
                request.setAttribute("patients", patients);
                request.getRequestDispatcher("/jsp/patient-list.jsp").forward(request, response);
            }
        } catch (Throwable e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/jsp/error.jsp?message=Error processing patient records: " + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doGet(request, response);
    }
}
