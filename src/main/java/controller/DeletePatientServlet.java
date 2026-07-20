package controller;

import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import dao.PatientDAO;

/**
 * Servlet handling patient record deletion (DELETE).
 * Verifies admin permissions and performs deletion atomically with a secure DELETE audit log.
 */
public class DeletePatientServlet extends HttpServlet {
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

        String username = (String) session.getAttribute("username");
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
            int patientId = Integer.parseInt(idStr.trim());
            // Perform delete (PatientDAO handles patient removal & audit log insert atomically)
            boolean success = patientDAO.deletePatient(patientId, username, role);
            
            if (success) {
                request.getSession().setAttribute("successMessage", "Patient record deleted successfully!");
            } else {
                request.getSession().setAttribute("errorMessage", "Failed to delete patient record. Record may not exist.");
            }
        } catch (Throwable e) {
            e.printStackTrace();
            request.getSession().setAttribute("errorMessage", "Error deleting patient record: " + e.getMessage());
        }

        response.sendRedirect(request.getContextPath() + "/patients?action=list");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doGet(request, response);
    }
}
