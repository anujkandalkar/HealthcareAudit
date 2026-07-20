# HealthGuard - Cryptographic Medical Audit System

HealthGuard is a secure Patient Demographics CRUD directory and write-once, append-only cryptographic transaction audit trail designed to meet strict data integrity compliance (HIPAA). 

---

## 🚀 Key Features

1. **Demographics Directory**: Complete CREATE, READ, UPDATE, and DELETE operations for managing patient folders.
2. **Append-Only Logging**: Automatic logging of database mutations and access queries. Update and Delete operations are blocked via DB triggers.
3. **SHA-256 Hash Chain**: Every transaction row is cryptographically chained to its predecessor.
4. **Integrity Chain Verifier**: Recalculates signatures starting from the Genesis block to flag and pinpoint modified or deleted records.
5. **Double Distribution Charts**: Real-time demographic pie charts and transaction bar charts using Chart.js.
6. **Ledger Printing**: Print media stylesheets hide navigation sidebars and headers, formatting the audit log cleanly.
7. **CSV Exporter**: Downloads custom CSV ledger reports based on active query filters.

---

## 🛠️ Tech Stack & Setup

* **IDE**: Eclipse IDE for Enterprise Java Developers
* **Server**: Apache Tomcat 9
* **Database**: MySQL Server 8.0 (Workbench)
* **API Standards**: Servlets, JSP, JDBC, Bootstrap 5, Chart.js

### 1. Database Setup
Execute the complete [healthcare_audit.sql](file:///f:/HealthcareAudit/healthcare_audit.sql) script in MySQL Workbench to initialize the schema, constraints, triggers, and seed records.

### 2. Connection Settings
Ensure that your database URL and credentials match in [DBConnection.java](file:///f:/HealthcareAudit/src/main/java/util/DBConnection.java):
```java
private static final String URL = "jdbc:mysql://127.0.0.1:3306/healthcare_audit?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
private static final String USER = "root";
private static final String PASSWORD = "YOUR_PASSWORD";
```

### 3. Compilation & Deployment
To manually compile the application classes outside Eclipse, you can use the command line compiler:
```powershell
javac -encoding UTF-8 -cp "<TOMCAT_HOME>/lib/servlet-api.jar;<PROJECT_ROOT>/src/main/webapp/WEB-INF/lib/mysql-connector-j-9.7.0.jar" -d <PROJECT_ROOT>/build/classes <PROJECT_ROOT>/src/main/java/model/*.java <PROJECT_ROOT>/src/main/java/util/*.java <PROJECT_ROOT>/src/main/java/dao/*.java <PROJECT_ROOT>/src/main/java/controller/*.java
```

Copy the compiled files under `build/classes/` directly to:
`<TOMCAT_DEPLOY_DIR>/wtpwebapps/HealthcareAudit/WEB-INF/classes`

---

## 🔒 Verification Credentials

* **Administrative Privileges** (Manage Directory, Logs, Verifier):
  * **Username**: `admin`
  * **Password**: `admin123`
* **Auditing Privileges** (Logs & Verifier Only):
  * **Username**: `auditor`
  * **Password**: `audit123`
