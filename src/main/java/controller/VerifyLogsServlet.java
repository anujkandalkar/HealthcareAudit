package controller;

import java.io.IOException;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import dao.AuditDAO;
import model.AuditLog;
import util.HashUtil;

/**
 * Servlet coordinating the cryptographic verification of the audit log chain (VERIFY).
 * Recalculates hashes from the genesis block forward to detect inserts, updates, deletes, or chain breaches.
 * Records the 'VERIFY' action in the audit trail.
 */
public class VerifyLogsServlet extends HttpServlet {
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

        String username = (String) session.getAttribute("username");
        String role = (String) session.getAttribute("role");

        // Authorized roles: AUDITOR and ADMIN
        if (!"AUDITOR".equalsIgnoreCase(role) && !"ADMIN".equalsIgnoreCase(role)) {
            response.sendRedirect(request.getContextPath() + "/jsp/error.jsp?message=Access Denied. Auditor authority required.");
            return;
        }

        try {
            // Retrieve all audit logs in chronological order (audit_id ASC)
            List<AuditLog> logs = auditDAO.getAllLogs();
            
            boolean isVerified = true;
            int firstInvalidLogId = -1;
            String expectedHash = "";
            String actualHash = "";
            String tamperType = "";

            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");

            for (int i = 0; i < logs.size(); i++) {
                AuditLog log = logs.get(i);
                
                // 1. Recalculate hash for the current record
                String timestampStr = sdf.format(log.getTimestamp());
                String patientIdStr = (log.getPatientId() == null) ? "" : String.valueOf(log.getPatientId());
                
                // New Hashing Order: previousHash + patientId + username + action + timestamp + details
                String dataToHash = log.getPreviousHash() + patientIdStr + log.getUsername() + 
                                    log.getAction() + timestampStr + log.getDetails();
                
                String calculatedHash = HashUtil.calculateSHA256(dataToHash);
                
                // 2. Validate current record integrity (Detect modification in record details or hash)
                if (!calculatedHash.equals(log.getCurrentHash())) {
                    isVerified = false;
                    firstInvalidLogId = log.getAuditId();
                    expectedHash = calculatedHash;
                    actualHash = log.getCurrentHash();
                    tamperType = "Record detail modification detected (Hash mismatch)";
                    break;
                }

                // 3. Validate chain linkage
                if (i == 0) {
                    // Genesis log validation
                    if (!"GENESIS".equals(log.getPreviousHash())) {
                        isVerified = false;
                        firstInvalidLogId = log.getAuditId();
                        expectedHash = "GENESIS";
                        actualHash = log.getPreviousHash();
                        tamperType = "Genesis block breach. Invalid link in first record.";
                        break;
                    }
                } else {
                    // Chained log validation: current.previousHash must match preceding.currentHash
                    AuditLog prevLog = logs.get(i - 1);
                    if (!log.getPreviousHash().equals(prevLog.getCurrentHash())) {
                        isVerified = false;
                        firstInvalidLogId = log.getAuditId();
                        expectedHash = prevLog.getCurrentHash();
                        actualHash = log.getPreviousHash();
                        tamperType = "Broken chain detected. Preceding hash mismatch (indicates deleted, inserted, or re-ordered logs).";
                        break;
                    }
                }
            }

            // 4. Record the integrity verification execution in the audit trail (Using 'VERIFY' action mapped to 'READ' or direct)
            AuditLog verificationLog = new AuditLog();
            verificationLog.setUsername(username);
            verificationLog.setAction("VERIFY");
            verificationLog.setPatientId(null);
            
            if (isVerified) {
                verificationLog.setDetails("Audit log integrity verification completed successfully. All records secure.");
            } else {
                verificationLog.setDetails("Audit log integrity verification completed: TAMPERING DETECTED! First failure at audit ID: " + firstInvalidLogId + " (" + tamperType + ").");
            }
            // Append verification log to the database
            auditDAO.insertLog(verificationLog);

            // Bind values to request attributes
            request.setAttribute("isVerified", isVerified);
            request.setAttribute("firstInvalidLogId", firstInvalidLogId);
            request.setAttribute("expectedHash", expectedHash);
            request.setAttribute("actualHash", actualHash);
            request.setAttribute("tamperType", tamperType);

            // Forward results to verify-result JSP
            request.getRequestDispatcher("/jsp/verify-result.jsp").forward(request, response);

        } catch (Throwable e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/jsp/error.jsp?message=Error during integrity check: " + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doGet(request, response);
    }
}
