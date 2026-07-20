<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isErrorPage="true" %>
<%@ page import="java.io.PrintWriter" %>
<%@ page import="java.io.StringWriter" %>
<%
    Integer statusCode = (Integer) request.getAttribute("javax.servlet.error.status_code");
    String requestUri = (String) request.getAttribute("javax.servlet.error.request_uri");
    Throwable exceptionObj = (Throwable) request.getAttribute("javax.servlet.error.exception");
    
    if (exceptionObj == null) {
        exceptionObj = exception; // fallback to JSP implicit exception object
    }
    
    String message = "";
    String stackTrace = "";
    
    if (exceptionObj != null) {
        StringWriter sw = new StringWriter();
        PrintWriter pw = new PrintWriter(sw);
        exceptionObj.printStackTrace(pw);
        stackTrace = sw.toString();
        message = exceptionObj.getClass().getName() + ": " + exceptionObj.getMessage();
    }
    
    if (statusCode != null) {
        if (statusCode == 404) {
            message = "The requested resource [" + (requestUri != null ? requestUri : "") + "] was not found on the server.";
        } else if (statusCode == 500 && message.isEmpty()) {
            message = "Internal server error occurred while executing the transaction.";
        }
    }
    
    if (message.isEmpty()) {
        message = "An unexpected error occurred while processing your request.";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>System Error - HealthGuard</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Inter', sans-serif;
            background-color: #f8f9fa;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0;
        }
        .error-card {
            border: none;
            border-radius: 16px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.05);
            background: #ffffff;
            width: 100%;
            max-width: 500px;
            padding: 3rem;
            text-align: center;
        }
        .error-icon {
            font-size: 4rem;
            color: #dc3545;
            margin-bottom: 1.5rem;
        }
    </style>
</head>
<body>

<div class="error-card">
    <div class="error-icon">⚠️</div>
    <h3 class="fw-bold text-dark mb-3">Operation Error</h3>
    <p class="text-muted mb-4">
        <%= message %>
    </p>
    <% if (stackTrace != null && !stackTrace.isEmpty()) { %>
        <pre class="text-start bg-light p-3 border rounded small" style="max-height: 250px; overflow: auto; font-family: monospace; font-size: 0.75rem;"><%= stackTrace %></pre>
    <% } %>
    <div class="d-grid gap-2">
        <a href="javascript:history.back()" class="btn btn-primary py-2 rounded-pill">Go Back</a>
        <a href="<%= request.getContextPath() %>/login" class="btn btn-outline-secondary py-2 rounded-pill">Sign In</a>
    </div>
</div>

<!-- Bootstrap Bundle with Popper -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
