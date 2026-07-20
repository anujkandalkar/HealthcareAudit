package model;

import java.sql.Timestamp;

/**
 * Model class representing an Audit Log entry in the Healthcare Audit system.
 * This class matches the updated schema where keys and variables are aligned with strict rules.
 */
public class AuditLog {
    private int auditId;
    private Integer patientId; // Nullable if the action is not patient-specific (e.g. LOGIN)
    private String username;
    private String action; // CREATE, READ, UPDATE, DELETE
    private String details; // Description of transaction
    private Timestamp timestamp;
    private String previousHash;
    private String currentHash;

    /**
     * Default constructor.
     */
    public AuditLog() {
    }

    /**
     * Parameterized constructor.
     */
    public AuditLog(int auditId, Integer patientId, String username, String action, String details, 
                    Timestamp timestamp, String previousHash, String currentHash) {
        this.auditId = auditId;
        this.patientId = patientId;
        this.username = username;
        this.action = action;
        this.details = details;
        this.timestamp = timestamp;
        this.previousHash = previousHash;
        this.currentHash = currentHash;
    }

    // Getters and Setters

    public int getAuditId() {
        return auditId;
    }

    public void setAuditId(int auditId) {
        this.auditId = auditId;
    }

    public Integer getPatientId() {
        return patientId;
    }

    public void setPatientId(Integer patientId) {
        this.patientId = patientId;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getAction() {
        return action;
    }

    public void setAction(String action) {
        this.action = action;
    }

    public String getDetails() {
        return details;
    }

    public void setDetails(String details) {
        this.details = details;
    }

    public Timestamp getTimestamp() {
        return timestamp;
    }

    public void setTimestamp(Timestamp timestamp) {
        this.timestamp = timestamp;
    }

    public String getPreviousHash() {
        return previousHash;
    }

    public void setPreviousHash(String previousHash) {
        this.previousHash = previousHash;
    }

    public String getCurrentHash() {
        return currentHash;
    }

    public void setCurrentHash(String currentHash) {
        this.currentHash = currentHash;
    }

    @Override
    public String toString() {
        return "AuditLog{" +
                "auditId=" + auditId +
                ", patientId=" + patientId +
                ", username='" + username + '\'' +
                ", action='" + action + '\'' +
                ", details='" + details + '\'' +
                ", timestamp=" + timestamp +
                ", previousHash='" + previousHash + '\'' +
                ", currentHash='" + currentHash + '\'' +
                '}';
    }
}
