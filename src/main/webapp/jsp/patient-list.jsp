<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="model.Patient" %>
<%@ page import="model.User" %>
<%
    // Session and Authorization Validation
    User loggedUser = (User) session.getAttribute("user");
    if (loggedUser == null) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
    if (!"ADMIN".equalsIgnoreCase(loggedUser.getRole())) {
        response.sendRedirect(request.getContextPath() + "/jsp/error.jsp?message=Access Denied. Admin privilege required.");
        return;
    }

    // Retrieve patients list
    List<Patient> patients = (List<Patient>) request.getAttribute("patients");
    String query = (String) request.getAttribute("searchQuery");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Patient Directory - HealthGuard</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href="<%= request.getContextPath() %>/css/style.css" rel="stylesheet">
    <style>
        body {
            font-family: 'Inter', sans-serif;
            background-color: #f8f9fa;
        }
        .table-responsive {
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 4px 15px rgba(0,0,0,0.05);
        }
        .table-hover tbody tr:hover {
            background-color: rgba(30, 60, 114, 0.05);
            transition: background-color 0.2s ease;
        }
    </style>
    <script type="text/javascript">
        /**
         * Confirms delete action to avoid accidental deletions and alerts that
         * a permanent delete audit record will be logged.
         */
        function confirmDeletion(name) {
            return confirm("Are you sure you want to permanently delete the patient record for '" + name + "'?\n\nThis modification will generate a secured DELETE audit trail entry.");
        }
    </script>
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- Header Navbar -->
    <%@ include file="navbar.jsp" %>

    <div class="d-flex flex-row flex-grow-1">
        <!-- Sidebar -->
        <%@ include file="sidebar.jsp" %>

        <div class="container-fluid p-4">
            
            <div class="row mb-4 align-items-center">
                <div class="col-md-6 col-12">
                    <h2 class="fw-bold text-dark mb-1">Patient Directory</h2>
                    <p class="text-muted mb-0">List of registered patient records.</p>
                </div>
                <div class="col-md-6 col-12 text-md-end mt-2 mt-md-0">
                    <a href="<%= request.getContextPath() %>/patients/add" class="btn btn-primary px-4 py-2 rounded-pill">
                        ➕ Register New Patient
                    </a>
                </div>
            </div>

            <!-- Notification Alerts -->
            <%
                String successMsg = (String) session.getAttribute("successMessage");
                String errorMsg = (String) session.getAttribute("errorMessage");
                if (successMsg != null) {
                    session.removeAttribute("successMessage");
            %>
                <div class="alert alert-success alert-dismissible fade show shadow-sm" role="alert">
                    🎉 <%= successMsg %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <%
                }
                if (errorMsg != null) {
                    session.removeAttribute("errorMessage");
            %>
                <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
                    ⚠️ <%= errorMsg %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <%
                }
            %>

            <!-- Search Filters -->
            <div class="card shadow-sm border-0 mb-4 bg-white">
                <div class="card-body p-3">
                    <form action="<%= request.getContextPath() %>/patients/search" method="get" class="row g-2">
                        <div class="col-md-10">
                            <input type="text" class="form-control py-2" name="query" placeholder="Search by patient name, phone number, doctor, or disease..." value="<%= query != null ? query : "" %>" required autocomplete="off">
                        </div>
                        <div class="col-md-2 d-grid">
                            <button type="submit" class="btn btn-outline-primary py-2 rounded-pill">🔍 Search</button>
                        </div>
                    </form>
                    <% if (query != null && !query.trim().isEmpty()) { %>
                        <div class="mt-2 text-muted small">
                            Showing search results for: "<strong><%= query %></strong>" 
                            | <a href="<%= request.getContextPath() %>/patients?action=list" class="text-decoration-none">Clear search</a>
                        </div>
                    <% } %>
                </div>
            </div>

            <!-- Patients List Table -->
            <div class="table-responsive bg-white">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-dark">
                        <tr>
                            <th scope="col" class="py-3 px-3">Patient ID</th>
                            <th scope="col" class="py-3">Name</th>
                            <th scope="col" class="py-3">Age / Gender</th>
                            <th scope="col" class="py-3">Blood Group</th>
                            <th scope="col" class="py-3">Primary Diagnosis</th>
                            <th scope="col" class="py-3">Doctor</th>
                            <th scope="col" class="py-3">Phone</th>
                            <th scope="col" class="py-3 text-center">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            if (patients != null && !patients.isEmpty()) {
                                for (Patient patient : patients) {
                         %>
                            <tr>
                                <th scope="row" class="px-3 font-monospace text-primary">#<%= patient.getPatientId() %></th>
                                <td><strong class="text-dark"><%= patient.getName() %></strong></td>
                                <td><%= patient.getAge() %> yrs / <%= patient.getGender() %></td>
                                <td><span class="badge bg-secondary font-monospace"><%= patient.getBloodGroup() %></span></td>
                                <td><span class="text-truncate d-inline-block" style="max-width: 150px;"><%= patient.getDisease() %></span></td>
                                <td><%= patient.getDoctor() %></td>
                                <td><%= patient.getPhone() %></td>
                                <td class="text-center">
                                    <div class="btn-group btn-group-sm">
                                        <a href="<%= request.getContextPath() %>/patients?action=view&id=<%= patient.getPatientId() %>" class="btn btn-outline-info">👁️ View</a>
                                        <a href="<%= request.getContextPath() %>/patients/edit?id=<%= patient.getPatientId() %>" class="btn btn-outline-warning">✏️ Edit</a>
                                        <a href="<%= request.getContextPath() %>/patients/delete?id=<%= patient.getPatientId() %>" onclick="return confirmDeletion('<%= patient.getName() %>')" class="btn btn-outline-danger">🗑️ Delete</a>
                                    </div>
                                </td>
                            </tr>
                        <%
                                }
                            } else {
                        %>
                            <tr>
                                <td colspan="8" class="text-center text-muted py-5">
                                    No patient records found. Click "Register New Patient" to add one.
                                </td>
                            </tr>
                        <%
                            }
                        %>
                    </tbody>
                </table>
            </div>

        </div>
    </div>

    <!-- Footer -->
    <%@ include file="footer.jsp" %>

    <!-- Bootstrap Bundle with Popper -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
