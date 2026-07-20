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
 * Servlet handling searches within patient records (SEARCH -> READ action).
 * Displays filtered results and logs the search query in the audit system for HIPAA access-tracking.
 */
public class SearchPatientServlet extends HttpServlet {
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

        if (!"ADMIN".equalsIgnoreCase(role)) {
            response.sendRedirect(request.getContextPath() + "/jsp/error.jsp?message=Access Denied. Admin privilege required.");
            return;
        }

        String query = request.getParameter("query");
        if (query == null || query.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/patients?action=list");
            return;
        }

        try {
            // Find patients matching the query term
            List<Patient> searchResults = patientDAO.searchPatients(query.trim());
            
            // Securely log the READ (search) operation with details of the query term
            AuditLog log = new AuditLog();
            log.setUsername(username);
            log.setAction("READ");
            log.setPatientId(null);
            log.setDetails("Searched patient database with query term: '" + query.trim() + "'");
            auditDAO.insertLog(log);

            request.setAttribute("patients", searchResults);
            request.setAttribute("searchQuery", query);
            request.getRequestDispatcher("/jsp/patient-list.jsp").forward(request, response);
            
        } catch (Throwable e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/jsp/error.jsp?message=Database search error: " + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doGet(request, response);
    }
}
