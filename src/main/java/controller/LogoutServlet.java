package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import dao.AuditDAO;
import model.AuditLog;

/**
 * Servlet handling user logout.
 * Records a secure 'LOGOUT' audit log, invalidates the HTTP session, and redirects to the login screen.
 */
public class LogoutServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final AuditDAO auditDAO = new AuditDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session != null) {
            String username = (String) session.getAttribute("username");
            String role = (String) session.getAttribute("role");
            
            if (username != null) {
                try {
                    // Log the LOGOUT action before closing session
                    AuditLog log = new AuditLog();
                    log.setUsername(username);
                    log.setAction("LOGOUT");
                    log.setPatientId(null);
                    log.setDetails("User logged out of the system.");
                    auditDAO.insertLog(log);
                } catch (Exception e) {
                    System.err.println("Failed to insert LOGOUT audit log: " + e.getMessage());
                    e.printStackTrace();
                }
            }
            // Terminate session
            session.invalidate();
        }
        
        // Redirect to login page
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doGet(request, response);
    }
}
