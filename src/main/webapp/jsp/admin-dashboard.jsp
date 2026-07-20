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
    if (!"ADMIN".equalsIgnoreCase(loggedUser.getRole())) {
        response.sendRedirect(request.getContextPath() + "/jsp/error.jsp?message=Access Denied. Admin privilege required.");
        return;
    }

    int patientCount = 0;
    int logCount = 0;
    int todayLogsCount = 0;
    boolean isChainIntact = true;

    // Chart Data Counters
    int maleCount = 0;
    int femaleCount = 0;
    int otherCount = 0;

    int countCreate = 0;
    int countRead = 0;
    int countUpdate = 0;
    int countDelete = 0;
    int countVerify = 0;
    int countLogin = 0;

    // Connect to database to load metrics and verification state
    try (Connection conn = DBConnection.getConnection();
         Statement stmt = conn.createStatement()) {
        
        // 1. Core Metrics
        try (ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM patients")) {
            if (rs.next()) {
                patientCount = rs.getInt(1);
            }
        }
        
        try (ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM audit_logs")) {
            if (rs.next()) {
                logCount = rs.getInt(1);
            }
        }

        try (ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM audit_logs WHERE DATE(timestamp) = CURRENT_DATE()")) {
            if (rs.next()) {
                todayLogsCount = rs.getInt(1);
            }
        }

        // 2. Gender distribution data for Chart
        try (ResultSet rs = stmt.executeQuery("SELECT gender, COUNT(*) FROM patients GROUP BY gender")) {
            while (rs.next()) {
                String g = rs.getString(1);
                int count = rs.getInt(2);
                if ("Male".equalsIgnoreCase(g)) {
                    maleCount = count;
                } else if ("Female".equalsIgnoreCase(g)) {
                    femaleCount = count;
                } else {
                    otherCount += count;
                }
            }
        }

        // 3. Action distribution data for Chart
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

        // 4. Live Crytographic Chain Verification Check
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
        System.err.println("Admin Dashboard load error: " + e.getMessage());
        isChainIntact = false;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - HealthGuard</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Google Fonts & Icon Styles -->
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

    <!-- Navbar -->
    <%@ include file="navbar.jsp" %>

    <div class="d-flex flex-row flex-grow-1">
        <!-- Sidebar -->
        <%@ include file="sidebar.jsp" %>

        <div class="container-fluid p-4">
            <div class="row mb-4">
                <div class="col-12 d-flex justify-content-between align-items-center">
                    <div>
                        <h2 class="fw-bold text-dark mb-1">Welcome back, Admin!</h2>
                        <p class="text-muted mb-0">Manage patient records and audit cryptographic data chain security.</p>
                    </div>
                    <span class="badge bg-light text-secondary border px-3 py-2 font-monospace">Role: ADMIN</span>
                </div>
            </div>

            <!-- Dashboard Alert messages -->
            <%
                String successMessage = (String) session.getAttribute("successMessage");
                String errorMessage = (String) session.getAttribute("errorMessage");
                if (successMessage != null) {
            %>
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <%= successMessage %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <%
                    session.removeAttribute("successMessage");
                }
                if (errorMessage != null) {
            %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <%= errorMessage %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <%
                    session.removeAttribute("errorMessage");
                }
            %>

            <!-- Core Metrics Row -->
            <div class="row g-4 mb-4">
                <div class="col-md-6 col-lg-3">
                    <div class="card dashboard-card bg-primary text-white p-3 h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="text-uppercase fw-semibold mb-1 opacity-75" style="font-size: 0.8rem;">Total Patients</h6>
                                <h2 class="fw-bold mb-0"><%= patientCount %></h2>
                            </div>
                            <span class="fs-1">👥</span>
                        </div>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3">
                    <div class="card dashboard-card bg-info text-white p-3 h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="text-uppercase fw-semibold mb-1 opacity-75" style="font-size: 0.8rem;">Total Logs</h6>
                                <h2 class="fw-bold mb-0"><%= logCount %></h2>
                            </div>
                            <span class="fs-1">📋</span>
                        </div>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3">
                    <div class="card dashboard-card bg-warning text-dark p-3 h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="text-uppercase fw-semibold mb-1 opacity-75" style="font-size: 0.8rem;">Today's Activity</h6>
                                <h2 class="fw-bold mb-0"><%= todayLogsCount %></h2>
                            </div>
                            <span class="fs-1">⚡</span>
                        </div>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3">
                    <div class="card dashboard-card <%= isChainIntact ? "bg-success" : "bg-danger" %> text-white p-3 h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="text-uppercase fw-semibold mb-1 opacity-75" style="font-size: 0.8rem;">Audit Chain Status</h6>
                                <h2 class="fw-bold mb-0" style="font-size: 1.25rem;"><%= isChainIntact ? "SECURE" : "BREACH DETECTED" %></h2>
                            </div>
                            <span class="fs-1"><%= isChainIntact ? "🛡️" : "🚨" %></span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Charts Row -->
            <div class="row g-4 mb-4">
                <div class="col-lg-4">
                    <div class="chart-container">
                        <h6 class="fw-bold text-dark mb-3">Patient Gender Ratios</h6>
                        <div style="height: 220px; display: flex; align-items: center; justify-content: center;">
                            <canvas id="genderChart"></canvas>
                        </div>
                    </div>
                </div>
                <div class="col-lg-8">
                    <div class="chart-container">
                        <h6 class="fw-bold text-dark mb-3">System Actions Breakdown</h6>
                        <div style="height: 220px;">
                            <canvas id="actionsChart"></canvas>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Actions Row -->
            <div class="row g-4">
                <div class="col-md-6 col-lg-3">
                    <div class="card h-100 p-3 shadow-sm border-0 bg-white">
                        <div class="card-body text-center">
                            <span class="fs-2 mb-2 d-block">📂</span>
                            <h5 class="card-title fw-bold">Patient Directory</h5>
                            <p class="card-text text-muted small">View, modify, and manage patient medical details.</p>
                            <a href="<%= request.getContextPath() %>/patients?action=list" class="btn btn-outline-primary btn-sm px-4 rounded-pill">Open Directory</a>
                        </div>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3">
                    <div class="card h-100 p-3 shadow-sm border-0 bg-white">
                        <div class="card-body text-center">
                            <span class="fs-2 mb-2 d-block">➕</span>
                            <h5 class="card-title fw-bold">Add Patient</h5>
                            <p class="card-text text-muted small">Register a new patient and record health parameters.</p>
                            <a href="<%= request.getContextPath() %>/patients/add" class="btn btn-outline-primary btn-sm px-4 rounded-pill">Add Record</a>
                        </div>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3">
                    <div class="card h-100 p-3 shadow-sm border-0 bg-white">
                        <div class="card-body text-center">
                            <span class="fs-2 mb-2 d-block">📋</span>
                            <h5 class="card-title fw-bold">Audit History</h5>
                            <p class="card-text text-muted small">Review all transactions and query system security logs.</p>
                            <a href="<%= request.getContextPath() %>/audit" class="btn btn-outline-primary btn-sm px-4 rounded-pill">Inspect Logs</a>
                        </div>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3">
                    <div class="card h-100 p-3 shadow-sm border-0 bg-white">
                        <div class="card-body text-center">
                            <span class="fs-2 mb-2 d-block">🛡️</span>
                            <h5 class="card-title fw-bold">Verify Integrity</h5>
                            <p class="card-text text-muted small">Verify hash chaining integrity to detect tampered logs.</p>
                            <a href="<%= request.getContextPath() %>/audit/verify" class="btn btn-outline-primary btn-sm px-4 rounded-pill">Verify Chain</a>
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
        // Gender Distribution Chart
        const ctxGender = document.getElementById('genderChart').getContext('2d');
        new Chart(ctxGender, {
            type: 'doughnut',
            data: {
                labels: ['Male', 'Female', 'Other'],
                datasets: [{
                    data: [<%= maleCount %>, <%= femaleCount %>, <%= otherCount %>],
                    backgroundColor: ['#0d6efd', '#fd3550', '#ffc107'],
                    borderWidth: 1
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        position: 'bottom'
                    }
                }
            }
        });

        // System Action Chart
        const ctxActions = document.getElementById('actionsChart').getContext('2d');
        new Chart(ctxActions, {
            type: 'bar',
            data: {
                labels: ['CREATE', 'READ', 'UPDATE', 'DELETE', 'VERIFY', 'LOGIN'],
                datasets: [{
                    label: 'Count of Transactions',
                    data: [<%= countCreate %>, <%= countRead %>, <%= countUpdate %>, <%= countDelete %>, <%= countVerify %>, <%= countLogin %>],
                    backgroundColor: '#0d6efd',
                    borderRadius: 6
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
