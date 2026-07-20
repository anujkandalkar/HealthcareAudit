package controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import dao.AuditDAO;
import model.AuditLog;

/**
 * Servlet handling Audit Log viewing, search queries, and CSV Export.
 * Authorizes AUDITOR and ADMIN access.
 */
public class AuditServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final AuditDAO auditDAO = new AuditDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String role = (String) session.getAttribute("role");
        // Authorized roles: AUDITOR and ADMIN
        if (!"AUDITOR".equalsIgnoreCase(role) && !"ADMIN".equalsIgnoreCase(role)) {
            response.sendRedirect(request.getContextPath() + "/jsp/error.jsp?message=Access Denied. Auditor authority required.");
            return;
        }

        // Retrieve search filters
        String filterPatientId = request.getParameter("filterPatientId");
        String filterUsername = request.getParameter("filterUsername");
        String filterAction = request.getParameter("filterAction");
        String filterDate = request.getParameter("filterDate");
        String export = request.getParameter("export");

        try {
            List<AuditLog> logs;
            boolean hasFilters = (filterPatientId != null && !filterPatientId.trim().isEmpty()) ||
                                 (filterUsername != null && !filterUsername.trim().isEmpty()) ||
                                 (filterAction != null && !filterAction.equals("ALL") && !filterAction.trim().isEmpty()) ||
                                 (filterDate != null && !filterDate.trim().isEmpty());

            if (hasFilters) {
                logs = auditDAO.searchLogs(filterPatientId, filterUsername, filterAction, filterDate);
            } else {
                logs = auditDAO.getAllLogs();
            }

            // Check if CSV export is requested
            if ("csv".equalsIgnoreCase(export)) {
                exportToCSV(response, logs);
                return;
            }

            // Bind values back to request to display current filters in JSP
            request.setAttribute("logs", logs);
            request.setAttribute("filterPatientId", filterPatientId);
            request.setAttribute("filterUsername", filterUsername);
            request.setAttribute("filterAction", filterAction);
            request.setAttribute("filterDate", filterDate);

            // Forward to audit-list JSP
            request.getRequestDispatcher("/jsp/audit-list.jsp").forward(request, response);

        } catch (Throwable e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/jsp/error.jsp?message=Error retrieving audit logs: " + e.getMessage());
        }
    }

    /**
     * Generates a CSV file from the logs list and writes it directly to the response output stream.
     */
    private void exportToCSV(HttpServletResponse response, List<AuditLog> logs) throws IOException {
        response.setContentType("text/csv");
        response.setCharacterEncoding("UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=\"audit_logs.csv\"");

        try (PrintWriter writer = response.getWriter()) {
            // Write CSV BOM (Byte Order Mark) to ensure Excel opens UTF-8 correctly
            writer.write('\ufeff');

            // Write CSV Header
            writer.println("Audit ID,Timestamp,Username,Action,Patient ID,Details,Previous Hash,Current Hash");

            // Write CSV rows
            for (AuditLog log : logs) {
                String patientIdStr = log.getPatientId() != null ? String.valueOf(log.getPatientId()) : "N/A";
                
                // Clean CSV values to escape commas and quotes
                String cleanDetails = escapeCSV(log.getDetails());
                String cleanPrevHash = escapeCSV(log.getPreviousHash());
                String cleanCurrHash = escapeCSV(log.getCurrentHash());
                String cleanUser = escapeCSV(log.getUsername());

                writer.println(String.format("%d,%s,%s,%s,%s,%s,%s,%s",
                        log.getAuditId(),
                        log.getTimestamp().toString(),
                        cleanUser,
                        log.getAction(),
                        patientIdStr,
                        cleanDetails,
                        cleanPrevHash,
                        cleanCurrHash
                ));
            }
            writer.flush();
        }
    }

    /**
     * Helper to escape special characters (commas, double quotes, newlines) for valid CSV output.
     */
    private String escapeCSV(String value) {
        if (value == null) {
            return "";
        }
        if (value.contains(",") || value.contains("\"") || value.contains("\n") || value.contains("\r")) {
            // Replace single quotes with double quotes
            value = value.replace("\"", "\"\"");
            // Wrap the whole cell value in double quotes
            return "\"" + value + "\"";
        }
        return value;
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doGet(request, response);
    }
}
