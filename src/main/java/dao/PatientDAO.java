package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.AuditLog;
import model.Patient;
import util.DBConnection;

/**
 * Data Access Object (DAO) for Patient records.
 * Manages database CRUD operations for patients and coordinates
 * transaction-bound audit logging for modifications (CREATE, UPDATE, DELETE).
 */
public class PatientDAO {
    private final AuditDAO auditDAO = new AuditDAO();

    /**
     * Inserts a new patient record and records a CREATE audit log atomically in one transaction.
     */
    public boolean addPatient(Patient patient, String actorUsername, String actorRole) throws SQLException {
        String insertPatientSql = "INSERT INTO patients (name, age, gender, blood_group, disease, doctor, phone, address, admission_date) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false); // Begin transaction
            
            try (PreparedStatement ps = conn.prepareStatement(insertPatientSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, patient.getName());
                ps.setInt(2, patient.getAge());
                ps.setString(3, patient.getGender());
                ps.setString(4, patient.getBloodGroup());
                ps.setString(5, patient.getDisease());
                ps.setString(6, patient.getDoctor());
                ps.setString(7, patient.getPhone());
                ps.setString(8, patient.getAddress());
                
                // If admission date is not set, default to now
                if (patient.getAdmissionDate() != null) {
                    ps.setTimestamp(9, patient.getAdmissionDate());
                } else {
                    ps.setTimestamp(9, new java.sql.Timestamp(System.currentTimeMillis()));
                }
                
                int affectedRows = ps.executeUpdate();
                if (affectedRows == 0) {
                    conn.rollback();
                    return false;
                }
                
                int patientId = 0;
                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        patientId = generatedKeys.getInt(1);
                        patient.setPatientId(patientId);
                    }
                }
                
                // Construct and insert the audit log within the same transaction
                AuditLog auditLog = new AuditLog();
                auditLog.setUsername(actorUsername);
                auditLog.setAction("CREATE");
                auditLog.setPatientId(patientId);
                auditLog.setDetails("Created patient record for " + patient.getName() + " (Patient ID: " + patientId + ")");
                
                auditDAO.insertLog(conn, auditLog);
                
                conn.commit(); // Commit transaction
                return true;
            } catch (SQLException e) {
                conn.rollback(); // Rollback on error
                throw e;
            }
        }
    }

    /**
     * Updates an existing patient record and records an UPDATE audit log atomically in one transaction.
     */
    public boolean updatePatient(Patient patient, String actorUsername, String actorRole) throws SQLException {
        String updatePatientSql = "UPDATE patients SET name = ?, age = ?, gender = ?, blood_group = ?, disease = ?, doctor = ?, phone = ?, address = ?, admission_date = ? WHERE patient_id = ?";
        
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false); // Begin transaction
            
            try (PreparedStatement ps = conn.prepareStatement(updatePatientSql)) {
                ps.setString(1, patient.getName());
                ps.setInt(2, patient.getAge());
                ps.setString(3, patient.getGender());
                ps.setString(4, patient.getBloodGroup());
                ps.setString(5, patient.getDisease());
                ps.setString(6, patient.getDoctor());
                ps.setString(7, patient.getPhone());
                ps.setString(8, patient.getAddress());
                ps.setTimestamp(9, patient.getAdmissionDate());
                ps.setInt(10, patient.getPatientId());
                
                int affectedRows = ps.executeUpdate();
                if (affectedRows == 0) {
                    conn.rollback();
                    return false;
                }
                
                // Construct and insert the audit log within the same transaction
                AuditLog auditLog = new AuditLog();
                auditLog.setUsername(actorUsername);
                auditLog.setAction("UPDATE");
                auditLog.setPatientId(patient.getPatientId());
                auditLog.setDetails("Updated patient record for " + patient.getName() + " (Patient ID: " + patient.getPatientId() + ")");
                
                auditDAO.insertLog(conn, auditLog);
                
                conn.commit(); // Commit transaction
                return true;
            } catch (SQLException e) {
                conn.rollback(); // Rollback on error
                throw e;
            }
        }
    }

    /**
     * Deletes a patient record and records a DELETE audit log atomically in one transaction.
     */
    public boolean deletePatient(int patientId, String actorUsername, String actorRole) throws SQLException {
        String deleteSql = "DELETE FROM patients WHERE patient_id = ?";
        
        // Fetch patient details to include their name in the log before deleting
        Patient patient = getPatientById(patientId);
        if (patient == null) {
            return false;
        }
        
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false); // Begin transaction
            
            try (PreparedStatement ps = conn.prepareStatement(deleteSql)) {
                ps.setInt(1, patientId);
                int affectedRows = ps.executeUpdate();
                if (affectedRows == 0) {
                    conn.rollback();
                    return false;
                }
                
                // Construct and insert the audit log within the same transaction
                // NOTE: We set patient_id to null since the record is deleted, preventing FK violation,
                // but capture the record identifiers in the log details.
                AuditLog auditLog = new AuditLog();
                auditLog.setUsername(actorUsername);
                auditLog.setAction("DELETE");
                auditLog.setPatientId(null);
                auditLog.setDetails("Deleted patient record: " + patient.getName() + " (Patient ID: " + patientId + ")");
                
                auditDAO.insertLog(conn, auditLog);
                
                conn.commit(); // Commit transaction
                return true;
            } catch (SQLException e) {
                conn.rollback(); // Rollback on error
                throw e;
            }
        }
    }

    /**
     * Retrieves a patient record by ID.
     */
    public Patient getPatientById(int patientId) throws SQLException {
        String sql = "SELECT * FROM patients WHERE patient_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRowToPatient(rs);
                }
            }
        }
        return null;
    }

    /**
     * Retrieves all patient records.
     */
    public List<Patient> getAllPatients() throws SQLException {
        List<Patient> list = new ArrayList<>();
        String sql = "SELECT * FROM patients ORDER BY patient_id DESC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                list.add(mapRowToPatient(rs));
            }
        }
        return list;
    }

    /**
     * Search patients by name, doctor or disease.
     */
    public List<Patient> searchPatients(String keyword) throws SQLException {
        List<Patient> list = new ArrayList<>();
        String sql = "SELECT * FROM patients WHERE name LIKE ? OR doctor LIKE ? OR disease LIKE ? ORDER BY patient_id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            String wildCard = "%" + keyword + "%";
            ps.setString(1, wildCard);
            ps.setString(2, wildCard);
            ps.setString(3, wildCard);
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRowToPatient(rs));
                }
            }
        }
        return list;
    }

    /**
     * Checks if a patient with same name and phone number exists.
     */
    public boolean isPatientExists(String name, String phone) throws SQLException {
        String sql = "SELECT COUNT(*) FROM patients WHERE name = ? AND phone = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, name);
            ps.setString(2, phone);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        return false;
    }

    /**
     * Checks if a patient with same name and phone number exists (excluding current patient during updates).
     */
    public boolean isPatientExistsForOther(String name, String phone, int currentPatientId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM patients WHERE name = ? AND phone = ? AND patient_id != ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, name);
            ps.setString(2, phone);
            ps.setInt(3, currentPatientId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        return false;
    }

    /**
     * Helper to map a database ResultSet row to a Patient object.
     */
    private Patient mapRowToPatient(ResultSet rs) throws SQLException {
        Patient p = new Patient();
        p.setPatientId(rs.getInt("patient_id"));
        p.setName(rs.getString("name"));
        p.setAge(rs.getInt("age"));
        p.setGender(rs.getString("gender"));
        p.setBloodGroup(rs.getString("blood_group"));
        p.setDisease(rs.getString("disease"));
        p.setDoctor(rs.getString("doctor"));
        p.setPhone(rs.getString("phone"));
        p.setAddress(rs.getString("address"));
        p.setAdmissionDate(rs.getTimestamp("admission_date"));
        return p;
    }
}
