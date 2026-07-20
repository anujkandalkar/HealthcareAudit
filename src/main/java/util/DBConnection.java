package util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Utility class to manage MySQL Database Connections.
 * This class uses standard JDBC DriverManager to load the MySQL Driver
 * and establish connections using easy-to-configure connection credentials.
 */
public class DBConnection {

    // Connection parameters (easy to modify)
    private static final String URL = "jdbc:mysql://127.0.0.1:3306/healthcare_audit?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASSWORD = "87358978"; // Default MySQL Workbench root password

    static {
        try {
            // Explicitly load the MySQL JDBC driver.
            // This is required in older Servlet containers and Eclipse runtime environments.
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("MySQL JDBC Driver not found. Ensure mysql-connector-j-*.jar is placed in WEB-INF/lib.");
            e.printStackTrace();
        }
    }

    /**
     * Obtains a new database connection.
     * Caller is responsible for closing the connection after usage (e.g. via Try-With-Resources).
     * 
     * @return Connection object
     * @throws SQLException If connection cannot be established
     */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
