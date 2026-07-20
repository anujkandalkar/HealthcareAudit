<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User" %>
<%
    // Fetch active session credentials
    User navUser = (User) session.getAttribute("user");
    String activeUsername = (navUser != null) ? navUser.getUsername() : "Guest";
    String activeRole = (navUser != null) ? navUser.getRole() : "UNKNOWN";
%>
<nav class="navbar navbar-expand-lg navbar-dark bg-dark px-4 py-2 shadow-sm border-bottom border-secondary">
    <div class="container-fluid">
        <a class="navbar-brand d-flex align-items-center" href="<%= request.getContextPath() %>/jsp/<%= "ADMIN".equalsIgnoreCase(activeRole) ? "admin-dashboard.jsp" : "auditor-dashboard.jsp" %>">
            <span class="fs-4 fw-bold text-primary">🏥 HealthGuard</span>
            <span class="ms-2 badge bg-success text-xxs font-monospace">HIPAA SECURE</span>
        </a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarText">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse justify-content-end" id="navbarText">
            <div class="d-flex align-items-center">
                <span class="navbar-text me-3 text-light-50">
                    Active Session: <strong class="text-info font-monospace"><%= activeUsername %></strong> 
                    <span class="badge bg-outline-info text-uppercase font-sans-serif" style="font-size: 0.75rem;"><%= activeRole %></span>
                </span>
                <a href="<%= request.getContextPath() %>/logout" class="btn btn-danger btn-sm px-3 rounded-pill">Sign Out</a>
            </div>
        </div>
    </div>
</nav>
