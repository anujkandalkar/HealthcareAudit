package controller;

import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import dao.AuditDAO;
import dao.UserDAO;
import model.AuditLog;
import model.User;
import util.ValidationUtil;

/**
 * Servlet handling user authentication (Login).
 * Records a secure 'LOGIN' audit log on success.
 */
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final UserDAO userDAO = new UserDAO();
    private final AuditDAO auditDAO = new AuditDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // Forward to the login page
        request.getRequestDispatcher("/jsp/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        
        // Input validation
        if (ValidationUtil.isEmpty(username) || ValidationUtil.isEmpty(password)) {
            request.setAttribute("errorMessage", "Username and Password are required fields.");
            request.getRequestDispatcher("/jsp/login.jsp").forward(request, response);
            return;
        }

        try {
            // Authenticate user
            User user = userDAO.authenticateUser(username.trim(), password.trim());
            
            if (user != null) {
                // Set session attributes
                HttpSession session = request.getSession(true);
                session.setAttribute("user", user);
                session.setAttribute("username", user.getUsername());
                session.setAttribute("role", user.getRole());
                
                // Securely log the LOGIN action in the append-only audit trail
                AuditLog log = new AuditLog();
                log.setUsername(user.getUsername());
                log.setAction("LOGIN");
                log.setPatientId(null);
                log.setDetails("User successfully authenticated and logged in.");
                auditDAO.insertLog(log);
                
                // Redirect to respective dashboards
                if ("ADMIN".equalsIgnoreCase(user.getRole())) {
                    response.sendRedirect(request.getContextPath() + "/jsp/admin-dashboard.jsp");
                } else if ("AUDITOR".equalsIgnoreCase(user.getRole())) {
                    response.sendRedirect(request.getContextPath() + "/jsp/auditor-dashboard.jsp");
                }
            } else {
                request.setAttribute("errorMessage", "Invalid Username or Password.");
                request.getRequestDispatcher("/jsp/login.jsp").forward(request, response);
            }
        } catch (Throwable e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "Error: " + e.getClass().getName() + " - " + e.getMessage());
            request.getRequestDispatcher("/jsp/login.jsp").forward(request, response);
        }
    }
}
