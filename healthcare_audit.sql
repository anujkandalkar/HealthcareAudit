-- =========================================================
-- DATABASE INITIALIZATION SCRIPT FOR HEALTHCARE AUDIT SYSTEM
-- =========================================================
-- Target Database: MySQL
-- File Name: healthcare_audit.sql
-- =========================================================

CREATE DATABASE IF NOT EXISTS healthcare_audit;
USE healthcare_audit;

-- ---------------------------------------------------------
-- Table: users
-- ---------------------------------------------------------
DROP TABLE IF EXISTS audit_logs;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL,
    role VARCHAR(20) NOT NULL,
    CONSTRAINT chk_role CHECK (role IN ('ADMIN', 'AUDITOR'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------
-- Table: patients
-- ---------------------------------------------------------
CREATE TABLE patients (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    age INT NOT NULL,
    gender VARCHAR(20) NOT NULL,
    blood_group VARCHAR(10) NOT NULL,
    disease VARCHAR(150) NOT NULL,
    doctor VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    address TEXT NOT NULL,
    admission_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_age CHECK (age >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------
-- Table: audit_logs
-- ---------------------------------------------------------
CREATE TABLE audit_logs (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NULL,
    username VARCHAR(50) NOT NULL,
    action VARCHAR(20) NOT NULL,
    details TEXT NOT NULL,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    previous_hash VARCHAR(64) NOT NULL,
    current_hash VARCHAR(64) NOT NULL,
    CONSTRAINT fk_audit_patient FOREIGN KEY (patient_id) 
        REFERENCES patients(patient_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------
-- DATABASE TRIGGERS TO FORCE APPEND-ONLY BEHAVIOR
-- ---------------------------------------------------------
DELIMITER $$

CREATE TRIGGER prevent_audit_logs_update BEFORE UPDATE ON audit_logs
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'ERROR: Update operations are strictly prohibited on the tamper-evident audit_logs table.';
END$$

CREATE TRIGGER prevent_audit_logs_delete BEFORE DELETE ON audit_logs
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'ERROR: Delete operations are strictly prohibited on the tamper-evident audit_logs table.';
END$$

DELIMITER ;

-- ---------------------------------------------------------
-- SEED DATA
-- ---------------------------------------------------------
INSERT INTO users (username, password, role) VALUES 
('admin', 'admin123', 'ADMIN'),
('auditor', 'audit123', 'AUDITOR');

-- Seed Sample Patients
INSERT INTO patients (patient_id, name, age, gender, blood_group, disease, doctor, phone, address, admission_date) VALUES
(1, 'John Doe', 45, 'Male', 'O+', 'Hypertension', 'Dr. Smith', '555-0199', '123 Pine St, Seattle, WA', '2026-07-20 12:01:00'),
(2, 'Jane Miller', 29, 'Female', 'A-', 'Type 2 Diabetes', 'Dr. Adams', '555-0143', '456 Oak Ave, Boston, MA', '2026-07-20 12:02:00');

-- ---------------------------------------------------------
-- SEED AUDIT LOGS WITH CRYPTOGRAPHIC HASH CHAIN
-- ---------------------------------------------------------
-- Formulas for Hashing (matches updated requirements):
-- Current Hash = SHA256(previousHash + patientId + username + action + timestamp + details)
-- Format of timestamp: 'YYYY-MM-DD HH:mm:ss' (24-hour style)
-- If patientId is NULL, we use empty string '' in concatenation.
-- ---------------------------------------------------------

-- 1. Genesis Record (System Initialization)
-- Data: "GENESIS" + "" + "system" + "CREATE" + "2026-07-20 12:00:00" + "Database initialized."
SET @timestamp1 = '2026-07-20 12:00:00';
SET @prev_hash1 = 'GENESIS';
SET @hash1 = SHA2(CONCAT(@prev_hash1, '', 'system', 'CREATE', @timestamp1, 'Database initialized.'), 256);

INSERT INTO audit_logs (audit_id, patient_id, username, action, details, timestamp, previous_hash, current_hash) VALUES
(1, NULL, 'system', 'CREATE', 'Database initialized.', @timestamp1, @prev_hash1, @hash1);

-- 2. Patient 1 Creation Record
-- Data: hash1 + "1" + "admin" + "CREATE" + "2026-07-20 12:01:00" + "Created patient record for John Doe (ID: 1)"
SET @timestamp2 = '2026-07-20 12:01:00';
SET @prev_hash2 = @hash1;
SET @hash2 = SHA2(CONCAT(@prev_hash2, '1', 'admin', 'CREATE', @timestamp2, 'Created patient record for John Doe (ID: 1)'), 256);

INSERT INTO audit_logs (audit_id, patient_id, username, action, details, timestamp, previous_hash, current_hash) VALUES
(2, 1, 'admin', 'CREATE', 'Created patient record for John Doe (ID: 1)', @timestamp2, @prev_hash2, @hash2);

-- 3. Patient 2 Creation Record
-- Data: hash2 + "2" + "admin" + "CREATE" + "2026-07-20 12:02:00" + "Created patient record for Jane Miller (ID: 2)"
SET @timestamp3 = '2026-07-20 12:02:00';
SET @prev_hash3 = @hash2;
SET @hash3 = SHA2(CONCAT(@prev_hash3, '2', 'admin', 'CREATE', @timestamp3, 'Created patient record for Jane Miller (ID: 2)'), 256);

INSERT INTO audit_logs (audit_id, patient_id, username, action, details, timestamp, previous_hash, current_hash) VALUES
(3, 2, 'admin', 'CREATE', 'Created patient record for Jane Miller (ID: 2)', @timestamp3, @prev_hash3, @hash3);
