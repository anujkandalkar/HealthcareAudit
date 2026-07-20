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

    // Retrieve Patient details
    Patient patient = (Patient) request.getAttribute("patient");
    if (patient == null) {
        response.sendRedirect(request.getContextPath() + "/patients?action=list");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Patient Chart - <%= patient.getName() %> - HealthGuard</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href="<%= request.getContextPath() %>/css/style.css" rel="stylesheet">
    <style>
        body {
            font-family: 'Inter', sans-serif;
            background-color: #f8f9fa;
        }
        .profile-card {
            border: none;
            border-radius: 16px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.05);
        }
        .field-label {
            font-size: 0.8rem;
            text-transform: uppercase;
            color: #6c757d;
            font-weight: 600;
        }
        .field-value {
            font-size: 1.05rem;
            color: #212529;
            font-weight: 500;
        }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- Navbar -->
    <%@ include file="navbar.jsp" %>

    <div class="d-flex flex-row flex-grow-1">
        <!-- Sidebar -->
        <%@ include file="sidebar.jsp" %>

        <div class="container p-4">
            
            <!-- Breadcrumbs -->
            <div class="row mb-4">
                <div class="col-12">
                    <nav aria-label="breadcrumb">
                        <ol class="breadcrumb">
                            <li class="breadcrumb-item"><a href="<%= request.getContextPath() %>/patients?action=list" class="text-decoration-none">Patient Directory</a></li>
                            <li class="breadcrumb-item active" aria-current="page">Chart View</li>
                        </ol>
                    </nav>
                    <h2 class="fw-bold text-dark mb-1">Patient Health Record</h2>
                    <p class="text-muted">Detailed patient record folder. Access is audited under HIPAA guidelines.</p>
                </div>
            </div>

            <!-- Profile Card -->
            <div class="card profile-card bg-white p-4">
                <div class="row border-bottom border-light pb-4 mb-4 align-items-center">
                    <div class="col-md-2 col-12 text-center mb-3 mb-md-0">
                        <div class="bg-light-blue rounded-circle d-flex align-items-center justify-content-center mx-auto" style="width: 100px; height: 100px; font-size: 3rem; background: #e8f0fe;">
                            👤
                        </div>
                    </div>
                    <div class="col-md-6 col-12 text-center text-md-start">
                        <h3 class="fw-bold mb-1"><%= patient.getName() %></h3>
                        <p class="text-muted mb-0 font-monospace">Patient ID: #<%= patient.getPatientId() %></p>
                    </div>
                    <div class="col-md-4 col-12 text-center text-md-end mt-3 mt-md-0">
                        <a href="<%= request.getContextPath() %>/patients/edit?id=<%= patient.getPatientId() %>" class="btn btn-outline-warning me-2 px-4 rounded-pill">✏️ Edit Chart</a>
                        <a href="<%= request.getContextPath() %>/patients?action=list" class="btn btn-outline-secondary px-4 rounded-pill">Back to Directory</a>
                    </div>
                </div>

                <div class="row g-4">
                    
                    <!-- Col 1: Medical Info -->
                    <div class="col-md-6 border-end border-light">
                        <h5 class="fw-bold text-primary mb-3">Clinical Profile</h5>
                        
                        <div class="row g-3">
                            <div class="col-sm-6">
                                <div class="field-label">Age</div>
                                <div class="field-value"><%= patient.getAge() %> Years</div>
                            </div>
                            <div class="col-sm-6">
                                <div class="field-label">Gender</div>
                                <div class="field-value"><%= patient.getGender() %></div>
                            </div>
                            <div class="col-sm-6">
                                <div class="field-label">Blood Group</div>
                                <div class="field-value"><span class="badge bg-secondary"><%= patient.getBloodGroup() %></span></div>
                            </div>
                            <div class="col-sm-6">
                                <div class="field-label">Assigned Doctor</div>
                                <div class="field-value"><%= patient.getDoctor() %></div>
                            </div>
                            <div class="col-12">
                                <div class="field-label">Primary Diagnosis</div>
                                <div class="field-value text-danger fw-semibold"><%= patient.getDisease() %></div>
                            </div>
                        </div>
                    </div>

                    <!-- Col 2: Contact Info -->
                    <div class="col-md-6">
                        <h5 class="fw-bold text-primary mb-3">Contact & Logistical Details</h5>
                        
                        <div class="row g-3">
                            <div class="col-12">
                                <div class="field-label">Phone Number</div>
                                <div class="field-value"><%= patient.getPhone() %></div>
                            </div>
                            <div class="col-12">
                                <div class="field-label">Residential Address</div>
                                <div class="field-value"><%= patient.getAddress() %></div>
                            </div>
                        </div>
                    </div>

                    <!-- Timestamps Audit trail info -->
                    <div class="col-12 border-top border-light mt-4 pt-3">
                        <div class="row text-muted small">
                            <div class="col-12">
                                📅 Patient Admission Date: <strong><%= patient.getAdmissionDate() %></strong>
                            </div>
                        </div>
                    </div>

                </div>
            </div>

        </div>
    </div>

    <!-- Footer -->
    <%@ include file="footer.jsp" %>

    <!-- Bootstrap Bundle with Popper -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
