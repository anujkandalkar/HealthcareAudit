package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import model.User;
import util.DBConnection;

/**
 * Data Access Object (DAO) for User entity.
 * Handles database operations related to user accounts, specifically authentication.
 */
public class UserDAO {

    /**
     * Authenticates a user based on username and password.
     * 
     * @param username The login username
     * @param password The login password
     * @return User object if credentials are correct, null otherwise
     * @throws SQLException If database access error occurs
     */
    public User authenticateUser(String username, String password) throws SQLException {
        String sql = "SELECT * FROM users WHERE username = ? AND password = ?";
        
        // Try-with-resources statement ensures that resources are closed after program finished
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, username);
            ps.setString(2, password);
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User user = new User();
                    user.setId(rs.getInt("id"));
                    user.setUsername(rs.getString("username"));
                    user.setPassword(rs.getString("password"));
                    user.setRole(rs.getString("role"));
                    return user;
                }
            }
        }
        return null;
    }
}
