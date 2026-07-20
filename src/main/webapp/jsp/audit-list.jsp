<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="model.AuditLog" %>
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

    // Retrieve logs and current filters from request
    List<AuditLog> logs = (List<AuditLog>) request.getAttribute("logs");
    String filterUsername = (String) request.getAttribute("filterUsername");
    String filterAction = (String) request.getAttribute("filterAction");
    String filterPatientId = (String) request.getAttribute("filterPatientId");
    String filterDate = (String) request.getAttribute("filterDate");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>System Audit Logs - HealthGuard</title>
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
        .hash-code {
            font-size: 0.72rem;
            max-width: 100px;
            display: inline-block;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        
        /* Print media stylesheet rules */
        @media print {
            body {
                background: #ffffff !important;
                color: #000000 !important;
                font-size: 10pt !important;
            }
            .navbar, .sidebar-wrapper, .card, .btn, .print-btn-group, footer, hr {
                display: none !important;
            }
            .container-fluid, .d-flex {
                width: 100% !important;
                padding: 0 !important;
                margin: 0 !important;
                display: block !important;
            }
            .table-responsive {
                box-shadow: none !important;
                border: none !important;
                overflow: visible !important;
            }
            table {
                width: 100% !important;
                border-collapse: collapse !important;
            }
            th, td {
                border: 1px solid #666666 !important;
                padding: 6px !important;
                font-size: 8pt !important;
            }
            .hash-code {
                max-width: none !important;
                text-overflow: clip !important;
                white-space: normal !important;
                word-break: break-all !important;
                background: none !important;
                border: none !important;
                padding: 0 !important;
            }
            .print-header {
                display: block !important;
                margin-bottom: 20px;
                border-bottom: 2px solid #000;
                padding-bottom: 10px;
            }
        }
        
        .print-header {
            display: none;
        }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- Navbar -->
    <%@ include file="navbar.jsp" %>

    <div class="d-flex flex-row flex-grow-1">
        <!-- Sidebar -->
        <%@ include file="sidebar.jsp" %>

        <div class="container-fluid p-4">
            
            <!-- Print Header Banner (Hidden by default, visible only on paper) -->
            <div class="print-header">
                <h3 style="margin: 0;">🏥 HealthGuard Security Operations</h3>
                <p style="margin: 5px 0 0 0; font-size: 10pt; color: #555;">Official Cryptographic Tamper-Evident System Audit Trail Ledger</p>
                <small style="display:block; margin-top:5px; color:#777;">Printed on: <%= new java.util.Date() %> | Auditor: <%= loggedUser.getUsername() %></small>
            </div>

            <div class="row mb-4 align-items-center">
                <div class="col-md-6 col-12">
                    <h2 class="fw-bold text-dark mb-1">System Audit Trail</h2>
                    <p class="text-muted mb-0">Review secure, tamper-evident logs mapping all system modifications, reads, and sessions.</p>
                </div>
                <div class="col-md-6 col-12 text-md-end mt-2 mt-md-0 print-btn-group">
                    <button onclick="window.print()" class="btn btn-outline-secondary px-4 rounded-pill me-2">
                        🖨️ Print Ledger
                    </button>
                    <%
                        // Build link to download CSV matching current active search filters
                        String csvUrl = request.getContextPath() + "/audit?export=csv" +
                                        "&filterPatientId=" + (filterPatientId != null ? filterPatientId : "") +
                                        "&filterUsername=" + (filterUsername != null ? filterUsername : "") +
                                        "&filterAction=" + (filterAction != null ? filterAction : "") +
                                        "&filterDate=" + (filterDate != null ? filterDate : "");
                    %>
                    <a href="<%= csvUrl %>" class="btn btn-outline-success px-4 rounded-pill me-2">
                        📥 Export to CSV
                    </a>
                    <a href="<%= request.getContextPath() %>/audit/verify" class="btn btn-primary px-4 rounded-pill shadow-sm">
                        🛡️ Run Verifier
                    </a>
                </div>
            </div>

            <!-- Search Filters -->
            <div class="card shadow-sm border-0 mb-4 bg-white">
                <div class="card-body p-4">
                    <h5 class="fw-bold text-dark mb-3">Query Filters</h5>
                    <form action="<%= request.getContextPath() %>/audit" method="get" class="row g-3">
                        
                        <div class="col-md-3">
                            <label for="filterUsername" class="form-label small text-muted">Operator Username</label>
                            <input type="text" class="form-control" id="filterUsername" name="filterUsername" placeholder="e.g. admin" value="<%= filterUsername != null ? filterUsername : "" %>" autocomplete="off">
                        </div>
                        
                        <div class="col-md-2">
                            <label for="filterAction" class="form-label small text-muted">Action Type</label>
                            <select class="form-select" id="filterAction" name="filterAction">
                                <option value="ALL" <%= "ALL".equals(filterAction) ? "selected" : "" %>>ALL ACTIONS</option>
                                <option value="CREATE" <%= "CREATE".equals(filterAction) ? "selected" : "" %>>CREATE</option>
                                <option value="READ" <%= "READ".equals(filterAction) ? "selected" : "" %>>READ</option>
                                <option value="UPDATE" <%= "UPDATE".equals(filterAction) ? "selected" : "" %>>UPDATE</option>
                                <option value="DELETE" <%= "DELETE".equals(filterAction) ? "selected" : "" %>>DELETE</option>
                                <option value="VERIFY" <%= "VERIFY".equals(filterAction) ? "selected" : "" %>>VERIFY</option>
                                <option value="LOGIN" <%= "LOGIN".equals(filterAction) ? "selected" : "" %>>LOGIN</option>
                                <option value="LOGOUT" <%= "LOGOUT".equals(filterAction) ? "selected" : "" %>>LOGOUT</option>
                            </select>
                        </div>
                        
                        <div class="col-md-2">
                            <label for="filterPatientId" class="form-label small text-muted">Patient ID</label>
                            <input type="number" class="form-control" id="filterPatientId" name="filterPatientId" placeholder="e.g. 1" value="<%= filterPatientId != null ? filterPatientId : "" %>" min="1">
                        </div>
                        
                        <div class="col-md-3">
                            <label for="filterDate" class="form-label small text-muted">Operation Date</label>
                            <input type="date" class="form-control" id="filterDate" name="filterDate" value="<%= filterDate != null ? filterDate : "" %>">
                        </div>

                        <div class="col-md-2 d-flex align-items-end justify-content-end">
                            <a href="<%= request.getContextPath() %>/audit" class="btn btn-outline-secondary me-2 rounded-pill flex-grow-1">Reset</a>
                            <button type="submit" class="btn btn-primary rounded-pill shadow-sm flex-grow-1">Search</button>
                        </div>

                    </form>
                </div>
            </div>

            <!-- Audit Trail Table -->
            <div class="table-responsive bg-white">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-dark">
                        <tr>
                            <th scope="col" class="py-3 px-3">Audit ID</th>
                            <th scope="col" class="py-3">Timestamp</th>
                            <th scope="col" class="py-3">Username</th>
                            <th scope="col" class="py-3">Action</th>
                            <th scope="col" class="py-3">Patient ID</th>
                            <th scope="col" class="py-3" style="width: 30%;">Details of Action</th>
                            <th scope="col" class="py-3">Previous Hash</th>
                            <th scope="col" class="py-3">Current Hash</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            if (logs != null && !logs.isEmpty()) {
                                for (AuditLog log : logs) {
                                    // Style badge based on action type
                                    String badgeClass = "bg-secondary";
                                    if ("CREATE".equals(log.getAction())) badgeClass = "bg-success";
                                    else if ("DELETE".equals(log.getAction())) badgeClass = "bg-danger";
                                    else if ("UPDATE".equals(log.getAction())) badgeClass = "bg-warning text-dark";
                                    else if ("READ".equals(log.getAction())) badgeClass = "bg-primary";
                                    else if ("VERIFY".equals(log.getAction())) badgeClass = "bg-info text-dark";
                        %>
                            <tr>
                                <th scope="row" class="px-3 font-monospace text-muted">#<%= log.getAuditId() %></th>
                                <td class="small" style="font-size: 0.8rem; white-space: nowrap;"><%= log.getTimestamp() %></td>
                                <td><strong class="text-dark"><%= log.getUsername() %></strong></td>
                                <td><span class="badge <%= badgeClass %>"><%= log.getAction() %></span></td>
                                <td class="font-monospace text-center"><%= log.getPatientId() != null ? "#" + log.getPatientId() : "-" %></td>
                                <td class="small"><%= log.getDetails() %></td>
                                <td>
                                    <code class="hash-code font-monospace bg-light p-1 rounded border" title="<%= log.getPreviousHash() %>">
                                        <%= log.getPreviousHash() %>
                                    </code>
                                </td>
                                <td>
                                    <code class="hash-code font-monospace bg-light p-1 rounded border text-primary" title="<%= log.getCurrentHash() %>">
                                        <%= log.getCurrentHash() %>
                                    </code>
                                </td>
                            </tr>
                        <%
                                }
                            } else {
                        %>
                            <tr>
                                <td colspan="8" class="text-center text-muted py-5">
                                    No audit trail records found matching these criteria.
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
