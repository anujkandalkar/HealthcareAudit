<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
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

    // Determine if form is in ADD or EDIT mode
    String formAction = (String) request.getAttribute("formAction");
    if (formAction == null) {
        formAction = "add"; // Default fallback
    }

    boolean isEditMode = "edit".equalsIgnoreCase(formAction);
    Patient patient = (Patient) request.getAttribute("patient");
    if (patient == null) {
        patient = new Patient(); // Empty fallback object
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= isEditMode ? "Edit Patient Record" : "Register Patient" %> - HealthGuard</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href="<%= request.getContextPath() %>/css/style.css" rel="stylesheet">
    <style>
        body {
            font-family: 'Inter', sans-serif;
            background-color: #f8f9fa;
        }
        .form-card {
            border: none;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.05);
        }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- Header Navbar -->
    <%@ include file="navbar.jsp" %>

    <div class="d-flex flex-row flex-grow-1">
        <!-- Sidebar -->
        <%@ include file="sidebar.jsp" %>

        <div class="container p-4">
            
            <div class="row mb-4">
                <div class="col-12">
                    <h2 class="fw-bold text-dark"><%= isEditMode ? "Modify Patient Record" : "Register New Patient" %></h2>
                    <p class="text-muted"><%= isEditMode ? "Update the clinical and contact details of the patient." : "Enter patient demographics and clinical diagnostics to register a new chart." %></p>
                </div>
            </div>

            <!-- Error notifications alert -->
            <%
                String errorMsg = (String) request.getAttribute("errorMessage");
                if (errorMsg != null) {
            %>
                <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
                    ⚠️ <%= errorMsg %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <%
                }
            %>

            <!-- Form Card -->
            <div class="card form-card bg-white p-4">
                <form action="<%= request.getContextPath() %>/patients/<%= isEditMode ? "edit" : "add" %>" method="post" class="needs-validation">
                    
                    <!-- Hidden ID parameter for editing -->
                    <% if (isEditMode) { %>
                        <input type="hidden" name="id" value="<%= patient.getPatientId() %>">
                        <input type="hidden" name="admissionDate" value="<%= patient.getAdmissionDate().toString() %>">
                    <% } %>

                    <div class="row g-3">
                        
                        <!-- Demographics -->
                        <h5 class="fw-bold text-primary mt-4 mb-2">1. Patient Demographics</h5>
                        
                        <div class="col-md-6">
                            <label for="name" class="form-label">Full Name</label>
                            <input type="text" class="form-control" id="name" name="name" value="<%= patient.getName() != null ? patient.getName() : "" %>" placeholder="e.g. Johnathan Doe" required autocomplete="off">
                        </div>
                        
                        <div class="col-md-3">
                            <label for="age" class="form-label">Age</label>
                            <input type="number" class="form-control" id="age" name="age" value="<%= isEditMode ? String.valueOf(patient.getAge()) : "" %>" placeholder="e.g. 35" min="0" max="125" required>
                        </div>
                        
                        <div class="col-md-3">
                            <label for="gender" class="form-label">Gender</label>
                            <select class="form-select" id="gender" name="gender" required>
                                <option value="" disabled <%= !isEditMode ? "selected" : "" %>>Select</option>
                                <option value="Male" <%= "Male".equalsIgnoreCase(patient.getGender()) ? "selected" : "" %>>Male</option>
                                <option value="Female" <%= "Female".equalsIgnoreCase(patient.getGender()) ? "selected" : "" %>>Female</option>
                                <option value="Other" <%= "Other".equalsIgnoreCase(patient.getGender()) ? "selected" : "" %>>Other</option>
                            </select>
                        </div>

                        <!-- Clinical Details -->
                        <h5 class="fw-bold text-primary mt-4 mb-2">2. Clinical Diagnostics</h5>

                        <div class="col-md-3">
                            <label for="bloodGroup" class="form-label">Blood Group</label>
                            <select class="form-select" id="bloodGroup" name="bloodGroup" required>
                                <option value="" disabled <%= !isEditMode ? "selected" : "" %>>Select</option>
                                <% 
                                    String[] bgOpts = {"A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"};
                                    for (String bg : bgOpts) {
                                %>
                                    <option value="<%= bg %>" <%= bg.equals(patient.getBloodGroup()) ? "selected" : "" %>><%= bg %></option>
                                <% } %>
                            </select>
                        </div>

                        <div class="col-md-5">
                            <label for="disease" class="form-label">Disease / Diagnosis</label>
                            <input type="text" class="form-control" id="disease" name="disease" value="<%= patient.getDisease() != null ? patient.getDisease() : "" %>" placeholder="e.g. Chronic Asthma" required autocomplete="off">
                        </div>

                        <div class="col-md-4">
                            <label for="doctor" class="form-label">Assigned Doctor</label>
                            <input type="text" class="form-control" id="doctor" name="doctor" value="<%= patient.getDoctor() != null ? patient.getDoctor() : "" %>" placeholder="e.g. Dr. House" required autocomplete="off">
                        </div>

                        <!-- Contact Info -->
                        <h5 class="fw-bold text-primary mt-4 mb-2">3. Contact Details</h5>

                        <div class="col-md-6">
                            <label for="phone" class="form-label">Phone Number</label>
                            <input type="text" class="form-control" id="phone" name="phone" value="<%= patient.getPhone() != null ? patient.getPhone() : "" %>" placeholder="e.g. 555-0199" required autocomplete="off">
                        </div>

                        <div class="col-12">
                            <label for="address" class="form-label">Address</label>
                            <textarea class="form-control" id="address" name="address" rows="3" placeholder="Enter physical home address details" required><%= patient.getAddress() != null ? patient.getAddress() : "" %></textarea>
                        </div>

                    </div>

                    <!-- Submit Actions Row -->
                    <div class="row mt-5">
                        <div class="col-12 text-end">
                            <a href="<%= request.getContextPath() %>/patients?action=list" class="btn btn-outline-secondary me-2 px-4 rounded-pill">Cancel</a>
                            <button type="submit" class="btn btn-primary px-5 rounded-pill shadow-sm">
                                <%= isEditMode ? "Update Record" : "Register Patient" %>
                            </button>
                        </div>
                    </div>

                </form>
            </div>

        </div>
    </div>

    <!-- Footer -->
    <%@ include file="footer.jsp" %>

    <!-- Bootstrap Bundle with Popper -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
