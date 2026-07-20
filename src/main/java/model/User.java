package model;

/**
 * Model class representing a User in the Healthcare Audit system.
 * This class stores authentication and authorization details for application users.
 * Supported roles are ADMIN and AUDITOR.
 * 
 * Beginner Note: A model class (or POJO - Plain Old Java Object) is used to transport
 * data between different layers of our application (Database -> DAO -> Servlet -> JSP).
 */
public class User {
    private int id;
    private String username;
    private String password;
    private String role; // Can be 'ADMIN' or 'AUDITOR'

    /**
     * Default constructor required for JavaBean specifications.
     */
    public User() {
    }

    /**
     * Parameterized constructor to initialize a user with details.
     * 
     * @param id The unique identifier of the user
     * @param username The unique login username
     * @param password The login password
     * @param role The security role (ADMIN or AUDITOR)
     */
    public User(int id, String username, String password, String role) {
        this.id = id;
        this.username = username;
        this.password = password;
        this.role = role;
    }

    // Getters and Setters

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role;
    }

    @Override
    public String toString() {
        return "User{" +
                "id=" + id +
                ", username='" + username + '\'' +
                ", role='" + role + '\'' +
                '}';
    }
}
