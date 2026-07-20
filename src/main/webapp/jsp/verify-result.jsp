<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User" %>
<%
    // Session and Authorization Validation
    User loggedUser = (User) session.getAttribute("user");
    if (loggedUser == null) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
    String role = loggedUser.getRole();
    if (!"AUDITOR".equalsIgnoreCase(role) && !"ADMIN".equalsIgnoreCase(role)) {
        response.sendRedirect(request.getContextPath() + "/jsp/error.jsp?message=Access Denied. Auditor privilege required.");
        return;
    }

    // Retrieve verification parameters
    Boolean isVerified = (Boolean) request.getAttribute("isVerified");
    Integer firstInvalidLogId = (Integer) request.getAttribute("firstInvalidLogId");
    String expectedHash = (String) request.getAttribute("expectedHash");
    String actualHash = (String) request.getAttribute("actualHash");
    String tamperType = (String) request.getAttribute("tamperType");
    
    if (isVerified == null) {
        response.sendRedirect(request.getContextPath() + "/audit/verify");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Integrity Verification Results - HealthGuard</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href="<%= request.getContextPath() %>/css/style.css" rel="stylesheet">
    <style>
        body {
            font-family: 'Inter', sans-serif;
            background-color: #f8f9fa;
        }
        .result-card {
            border: none;
            border-radius: 16px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.05);
        }
        .code-box {
            background-color: #f1f3f5;
            font-family: 'Courier New', Courier, monospace;
            padding: 0.75rem;
            border-radius: 6px;
            word-break: break-all;
            font-size: 0.85rem;
            border: 1px solid #dee2e6;
        }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">

    <%-- Include Common Header --%>
    <%@ include file="navbar.jsp" %>

    <div class="d-flex flex-row flex-grow-1">
        <%-- Include Common Sidebar --%>
        <%@ include file="sidebar.jsp" %>

        <div class="container p-4">
            
            <div class="row mb-4">
                <div class="col-12">
                    <h2 class="fw-bold text-dark mb-1">Integrity Verification Status</h2>
                    <p class="text-muted">Reports cryptographic verification of the append-only audit log chain.</p>
                </div>
            </div>

            <div class="row justify-content-center">
                <div class="col-lg-10 col-12">
                    
                    <% if (isVerified) { %>
                        <!-- Success View -->
                        <div class="card result-card bg-white p-5 text-center">
                            <span class="fs-1 mb-3 d-block text-success">✅</span>
                            <h2 class="fw-bold text-success mb-3">Audit Log Verified Successfully</h2>
                            <p class="text-muted fs-5 mb-4">
                                Cryptographic check completed successfully. 
                                The SHA-256 hash chaining is intact, and no unauthorized inserts, 
                                edits, or deletions were detected.
                            </p>
                            <div class="alert alert-success d-inline-block text-start mb-4 px-4 py-3 mx-auto" style="max-width: 600px;">
                                <h6 class="fw-bold mb-1">Checks Run:</h6>
                                <ul class="mb-0 small">
                                    <li>Recalculated every stored audit record's hash.</li>
                                    <li>Asserted genesis block property (first record previous_hash = GENESIS).</li>
                                    <li>Checked subsequent logs' hash linkages against preceding elements.</li>
                                </ul>
                            </div>
                            <div>
                                <a href="<%= request.getContextPath() %>/audit" class="btn btn-primary px-5 rounded-pill shadow-sm">View Audit Trail</a>
                            </div>
                        </div>

                    <% } else { %>
                        <!-- Tamper Failure View -->
                        <div class="card result-card bg-white p-5">
                            <div class="text-center mb-4">
                                <span class="fs-1 mb-2 d-block text-danger">🚨</span>
                                <h2 class="fw-bold text-danger mb-2">Tampering Detected!</h2>
                                <p class="text-muted fs-5">
                                    The cryptographic audit chain validation failed. 
                                    A breach has been detected in the database log record trail.
                                </p>
                            </div>

                            <div class="alert alert-danger px-4 py-3 mb-4 shadow-xs">
                                <h5 class="alert-heading fw-bold mb-2">🚨 Breach Alert Summary:</h5>
                                <p class="mb-0 small">
                                    The data in the `audit_logs` table has been modified outside standard application code paths 
                                    (e.g. manual updates, direct DB deletion, or fake log additions). 
                                    HIPAA logs are append-only and cannot be legally modified.
                                </p>
                            </div>

                            <div class="card border border-danger-subtle bg-light-subtle rounded-3 p-4">
                                <h5 class="fw-bold text-dark border-bottom border-light pb-2 mb-3">Technical Diagnostics:</h5>
                                
                                <div class="row g-3">
                                    <div class="col-md-4">
                                        <span class="text-muted small fw-semibold">First Invalid Log ID</span>
                                        <div class="fs-5 fw-bold text-danger">#<%= firstInvalidLogId %></div>
                                    </div>
                                    <div class="col-md-8">
                                        <span class="text-muted small fw-semibold">Tamper Classification</span>
                                        <div class="fs-6 fw-bold text-dark"><%= tamperType %></div>
                                    </div>
                                    
                                    <div class="col-12 mt-3">
                                        <span class="text-muted small fw-semibold">Expected Hash (Recalculated)</span>
                                        <div class="code-box text-success font-monospace mt-1"><%= expectedHash %></div>
                                    </div>
                                    
                                    <div class="col-12 mt-3">
                                        <span class="text-muted small fw-semibold">Actual Hash (Stored in Database)</span>
                                        <div class="code-box text-danger font-monospace mt-1"><%= actualHash %></div>
                                    </div>
                                </div>
                            </div>

                            <div class="text-center mt-5">
                                <a href="<%= request.getContextPath() %>/audit" class="btn btn-outline-secondary px-4 me-2 rounded-pill">View Raw Logs</a>
                                <a href="<%= request.getContextPath() %>/jsp/auditor-dashboard.jsp" class="btn btn-danger px-5 rounded-pill shadow-sm">Return to Dashboard</a>
                            </div>
                        </div>
                    <% } %>

                </div>
            </div>

        </div>
    </div>

    <%-- Include Common Footer --%>
    <%@ include file="footer.jsp" %>

    <!-- Bootstrap Bundle with Popper -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
