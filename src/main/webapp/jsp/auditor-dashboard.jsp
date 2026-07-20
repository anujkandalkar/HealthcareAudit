<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="util.DBConnection" %>
<%@ page import="model.User" %>
<%@ page import="util.HashUtil" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
    // Session and Authorization Validation
    User loggedUser = (User) session.getAttribute("user");
    if (loggedUser == null) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
    if (!"AUDITOR".equalsIgnoreCase(loggedUser.getRole()) && !"ADMIN".equalsIgnoreCase(loggedUser.getRole())) {
        response.sendRedirect(request.getContextPath() + "/jsp/error.jsp?message=Access Denied. Auditor privilege required.");
        return;
    }

    int logCount = 0;
    int loginActivityCount = 0;
    int modificationCount = 0;
    boolean isChainIntact = true;

    // Charts metrics
    int countCreate = 0;
    int countRead = 0;
    int countUpdate = 0;
    int countDelete = 0;
    int countVerify = 0;
    int countLogin = 0;

    // Retrieve metrics for Auditor view
    try (Connection conn = DBConnection.getConnection();
         Statement stmt = conn.createStatement()) {
        
        try (ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM audit_logs")) {
            if (rs.next()) {
                logCount = rs.getInt(1);
            }
        }
        
        try (ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM audit_logs WHERE action IN ('LOGIN', 'LOGOUT')")) {
            if (rs.next()) {
                loginActivityCount = rs.getInt(1);
            }
        }
        
        try (ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM audit_logs WHERE action IN ('CREATE', 'UPDATE', 'DELETE')")) {
            if (rs.next()) {
                modificationCount = rs.getInt(1);
            }
        }

        // Live Action Counts for Chart
        try (ResultSet rs = stmt.executeQuery("SELECT action, COUNT(*) FROM audit_logs GROUP BY action")) {
            while (rs.next()) {
                String act = rs.getString(1);
                int count = rs.getInt(2);
                if ("CREATE".equalsIgnoreCase(act)) {
                    countCreate = count;
                } else if ("READ".equalsIgnoreCase(act)) {
                    countRead = count;
                } else if ("UPDATE".equalsIgnoreCase(act)) {
                    countUpdate = count;
                } else if ("DELETE".equalsIgnoreCase(act)) {
                    countDelete = count;
                } else if ("VERIFY".equalsIgnoreCase(act)) {
                    countVerify = count;
                } else if ("LOGIN".equalsIgnoreCase(act)) {
                    countLogin = count;
                }
            }
        }

        // Cryptographic integrity validation check
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
        String lastHash = "GENESIS";
        try (ResultSet rs = stmt.executeQuery("SELECT patient_id, username, action, details, timestamp, previous_hash, current_hash FROM audit_logs ORDER BY audit_id ASC")) {
            while (rs.next()) {
                int patientIdVal = rs.getInt("patient_id");
                String patientIdStr = rs.wasNull() ? "" : String.valueOf(patientIdVal);
                String usernameVal = rs.getString("username");
                String actionVal = rs.getString("action");
                String detailsVal = rs.getString("details");
                Timestamp ts = rs.getTimestamp("timestamp");
                String prevHash = rs.getString("previous_hash");
                String currHash = rs.getString("current_hash");

                if (!prevHash.equals(lastHash)) {
                    isChainIntact = false;
                }

                String timestampStr = sdf.format(ts);
                String dataToHash = prevHash + patientIdStr + usernameVal + actionVal + timestampStr + detailsVal;
                String calculatedHash = HashUtil.calculateSHA256(dataToHash);

                if (!calculatedHash.equals(currHash)) {
                    isChainIntact = false;
                }
                lastHash = currHash;
            }
        }

    } catch (Exception e) {
        System.err.println("Auditor dashboard load error: " + e.getMessage());
        isChainIntact = false;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Auditor Dashboard - HealthGuard</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href="<%= request.getContextPath() %>/css/style.css" rel="stylesheet">
    <!-- Chart.js CDN -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        body {
            font-family: 'Inter', sans-serif;
            background-color: #f8f9fa;
        }
        .dashboard-card {
            border: none;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.03);
            transition: transform 0.2s ease;
        }
        .dashboard-card:hover {
            transform: translateY(-3px);
        }
        .chart-container {
            position: relative;
            background: #ffffff;
            border-radius: 12px;
            padding: 20px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.03);
        }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- Header Navbar -->
    <%@ include file="navbar.jsp" %>

    <div class="d-flex flex-row flex-grow-1">
        <!-- Sidebar -->
        <%@ include file="sidebar.jsp" %>

        <div class="container-fluid p-4">
            <div class="row mb-4">
                <div class="col-12 d-flex justify-content-between align-items-center">
                    <div>
                        <h2 class="fw-bold text-dark mb-1">Auditor Control Center</h2>
                        <p class="text-muted mb-0">Monitor access audits, track authentication records, and verify data hash chains.</p>
                    </div>
                    <span class="badge bg-light text-secondary border px-3 py-2 font-monospace">Role: AUDITOR</span>
                </div>
            </div>

            <!-- Metrics row -->
            <div class="row g-4 mb-4">
                <div class="col-md-6 col-lg-3">
                    <div class="card dashboard-card bg-info text-white p-3 h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="text-uppercase fw-semibold mb-1 opacity-75" style="font-size: 0.8rem;">Audit Logs Logged</h6>
                                <h2 class="fw-bold mb-0"><%= logCount %></h2>
                            </div>
                            <span class="fs-1">📋</span>
                        </div>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3">
                    <div class="card dashboard-card bg-primary text-white p-3 h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="text-uppercase fw-semibold mb-1 opacity-75" style="font-size: 0.8rem;">Login Sessions</h6>
                                <h2 class="fw-bold mb-0"><%= loginActivityCount %></h2>
                            </div>
                            <span class="fs-1">🔑</span>
                        </div>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3">
                    <div class="card dashboard-card bg-warning text-dark p-3 h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="text-uppercase fw-semibold mb-1 opacity-75" style="font-size: 0.8rem;">Modifications (CRUD)</h6>
                                <h2 class="fw-bold mb-0"><%= modificationCount %></h2>
                            </div>
                            <span class="fs-1">⚙️</span>
                        </div>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3">
                    <div class="card dashboard-card <%= isChainIntact ? "bg-success" : "bg-danger" %> text-white p-3 h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="text-uppercase fw-semibold mb-1 opacity-75" style="font-size: 0.8rem;">Ledger Authenticity</h6>
                                <h2 class="fw-bold mb-0" style="font-size: 1.25rem;"><%= isChainIntact ? "SECURE / INTACT" : "CHAIN TAMPERED!" %></h2>
                            </div>
                            <span class="fs-1"><%= isChainIntact ? "🛡️" : "🚨" %></span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Charts Row -->
            <div class="row g-4 mb-4">
                <div class="col-lg-5">
                    <div class="chart-container">
                        <h6 class="fw-bold text-dark mb-3">Audit Activity Distribution</h6>
                        <div style="height: 220px; display: flex; align-items: center; justify-content: center;">
                            <canvas id="actionsPieChart"></canvas>
                        </div>
                    </div>
                </div>
                <div class="col-lg-7">
                    <div class="chart-container">
                        <h6 class="fw-bold text-dark mb-3">Compliance Activity Metrics</h6>
                        <div style="height: 220px;">
                            <canvas id="actionsBarChart"></canvas>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Quick Action Links Row -->
            <div class="row g-4">
                <div class="col-md-6">
                    <div class="card h-100 p-4 shadow-sm border-0 bg-white">
                        <div class="d-flex align-items-start">
                            <span class="fs-2 me-3">📋</span>
                            <div>
                                <h5 class="fw-bold text-dark mb-1">View Audit Logs Ledger</h5>
                                <p class="text-muted small">Access the complete transaction ledger. Apply filters for Patient ID, Username, Actions, and dates. Export logs to CSV or print directly.</p>
                                <a href="<%= request.getContextPath() %>/audit" class="btn btn-primary btn-sm px-4 rounded-pill mt-2">Open Logs Table</a>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="card h-100 p-4 shadow-sm border-0 bg-white">
                        <div class="d-flex align-items-start">
                            <span class="fs-2 me-3">🛡️</span>
                            <div>
                                <h5 class="fw-bold text-dark mb-1">Chain Verifier Panel</h5>
                                <p class="text-muted small">Execute the cryptographic verifier. The verifier will crawl the entire ledger, recalculate SHA-256 signatures, and pinpoint database tampering.</p>
                                <a href="<%= request.getContextPath() %>/audit/verify" class="btn btn-success btn-sm px-4 rounded-pill mt-2">Run Chain Verifier</a>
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

    <!-- Chart Configuration Script -->
    <script>
        // Pie Chart
        const ctxPie = document.getElementById('actionsPieChart').getContext('2d');
        new Chart(ctxPie, {
            type: 'pie',
            data: {
                labels: ['CREATE', 'READ', 'UPDATE', 'DELETE', 'VERIFY', 'LOGIN'],
                datasets: [{
                    data: [<%= countCreate %>, <%= countRead %>, <%= countUpdate %>, <%= countDelete %>, <%= countVerify %>, <%= countLogin %>],
                    backgroundColor: ['#17a2b8', '#007bff', '#28a745', '#dc3545', '#ffc107', '#6c757d'],
                    borderWidth: 1
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        position: 'right',
                        labels: {
                            boxWidth: 12
                        }
                    }
                }
            }
        });

        // Bar Chart
        const ctxBar = document.getElementById('actionsBarChart').getContext('2d');
        new Chart(ctxBar, {
            type: 'bar',
            data: {
                labels: ['CREATE', 'READ', 'UPDATE', 'DELETE', 'VERIFY', 'LOGIN'],
                datasets: [{
                    label: 'Transaction Count',
                    data: [<%= countCreate %>, <%= countRead %>, <%= countUpdate %>, <%= countDelete %>, <%= countVerify %>, <%= countLogin %>],
                    backgroundColor: ['#17a2b8', '#007bff', '#28a745', '#dc3545', '#ffc107', '#6c757d'],
                    borderRadius: 4
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    y: {
                        beginAtZero: true,
                        ticks: {
                            precision: 0
                        }
                    }
                },
                plugins: {
                    legend: {
                        display: false
                    }
                }
            }
        });
    </script>
</body>
</html>
