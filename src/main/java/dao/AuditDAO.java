package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.List;
import model.AuditLog;
import util.DBConnection;
import util.HashUtil;

/**
 * Data Access Object (DAO) for AuditLog entity.
 * Coordinates all secure append-only audit logging actions.
 * 
 * IMPORTANT: To maintain the security guarantees, UPDATE and DELETE queries 
 * are strictly prohibited at both the application level (in this class) 
 * and database level (via BEFORE UPDATE/DELETE database triggers).
 */
public class AuditDAO {

    /**
     * Inserts a new audit log record.
     * Crucially, it fetches the hash of the previous log record, chains it to the new log,
     * calculates the new SHA-256 current hash, and inserts the record.
     */
    public synchronized void insertLog(AuditLog log) throws SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            insertLog(conn, log);
            conn.commit();
        }
    }

    /**
     * Transaction-aware overload of insertLog. Inserts the audit log using the provided active connection.
     * Allows linking database state modifications and audit logs under a single atomic transaction.
     * 
     * Formula: SHA-256(previousHash + patientId + username + action + timestamp + details)
     */
    public void insertLog(Connection conn, AuditLog log) throws SQLException {
        String previousHash = "GENESIS";
        String lastLogSql = "SELECT current_hash FROM audit_logs ORDER BY audit_id DESC LIMIT 1";
        
        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(lastLogSql)) {
            if (rs.next()) {
                previousHash = rs.getString("current_hash");
            }
        }

        // Set current timestamp
        Timestamp now = new Timestamp(System.currentTimeMillis());
        log.setTimestamp(now);
        log.setPreviousHash(previousHash);

        // Format timestamp consistently to avoid milliseconds timezone deviations during verification
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
        String timestampStr = sdf.format(now);

        String patientIdStr = (log.getPatientId() == null) ? "" : String.valueOf(log.getPatientId());
        
        // Calculate current hash using the new formula order: previousHash + patientId + username + action + timestamp + details
        String dataToHash = previousHash + patientIdStr + log.getUsername() + 
                            log.getAction() + timestampStr + log.getDetails();
        
        String currentHash = HashUtil.calculateSHA256(dataToHash);
        log.setCurrentHash(currentHash);

        // Insert into the database
        String insertSql = "INSERT INTO audit_logs (patient_id, username, action, details, timestamp, previous_hash, current_hash) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(insertSql)) {
            if (log.getPatientId() != null) {
                ps.setInt(1, log.getPatientId());
            } else {
                ps.setNull(1, java.sql.Types.INTEGER);
            }
            ps.setString(2, log.getUsername());
            ps.setString(3, log.getAction());
            ps.setString(4, log.getDetails());
            ps.setTimestamp(5, now);
            ps.setString(6, log.getPreviousHash());
            ps.setString(7, log.getCurrentHash());
            ps.executeUpdate();
        }
    }

    /**
     * Retrieves all audit logs from the database, ordered by audit_id ascending.
     */
    public List<AuditLog> getAllLogs() throws SQLException {
        List<AuditLog> logs = new ArrayList<>();
        String sql = "SELECT * FROM audit_logs ORDER BY audit_id ASC";
        
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                logs.add(mapRowToAuditLog(rs));
            }
        }
        return logs;
    }

    /**
     * Search/Filter audit logs based on parameters.
     */
    public List<AuditLog> searchLogs(String patientId, String username, String action, String date) throws SQLException {
        List<AuditLog> logs = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT * FROM audit_logs WHERE 1=1");
        
        if (patientId != null && !patientId.trim().isEmpty()) {
            sql.append(" AND patient_id = ?");
        }
        if (username != null && !username.trim().isEmpty()) {
            sql.append(" AND username LIKE ?");
        }
        if (action != null && !action.trim().isEmpty() && !action.equals("ALL")) {
            sql.append(" AND action = ?");
        }
        if (date != null && !date.trim().isEmpty()) {
            sql.append(" AND DATE(timestamp) = ?");
        }
        
        sql.append(" ORDER BY audit_id ASC");
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            
            int index = 1;
            if (patientId != null && !patientId.trim().isEmpty()) {
                ps.setInt(index++, Integer.parseInt(patientId.trim()));
            }
            if (username != null && !username.trim().isEmpty()) {
                ps.setString(index++, "%" + username.trim() + "%");
            }
            if (action != null && !action.trim().isEmpty() && !action.equals("ALL")) {
                ps.setString(index++, action);
            }
            if (date != null && !date.trim().isEmpty()) {
                ps.setString(index++, date.trim());
            }
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    logs.add(mapRowToAuditLog(rs));
                }
            }
        }
        return logs;
    }

    /**
     * Helper method to map a ResultSet row to an AuditLog object.
     */
    private AuditLog mapRowToAuditLog(ResultSet rs) throws SQLException {
        AuditLog log = new AuditLog();
        log.setAuditId(rs.getInt("audit_id"));
        int patientId = rs.getInt("patient_id");
        log.setPatientId(rs.wasNull() ? null : patientId);
        log.setUsername(rs.getString("username"));
        log.setAction(rs.getString("action"));
        log.setDetails(rs.getString("details"));
        log.setTimestamp(rs.getTimestamp("timestamp"));
        log.setPreviousHash(rs.getString("previous_hash"));
        log.setCurrentHash(rs.getString("current_hash"));
        return log;
    }

    /**
     * UPDATE query prevention check (Strict Security Constraint).
     */
    public void updateLog(AuditLog log) {
        throw new UnsupportedOperationException("ERROR: Modifying audit logs is strictly prohibited to guarantee tamper-evidence.");
    }

    /**
     * DELETE query prevention check (Strict Security Constraint).
     */
    public void deleteLog(int id) {
        throw new UnsupportedOperationException("ERROR: Deleting audit logs is strictly prohibited to guarantee tamper-evidence.");
    }
}
