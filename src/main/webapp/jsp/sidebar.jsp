<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User" %>
<%
    User sidebarUser = (User) session.getAttribute("user");
    String sidebarRole = (sidebarUser != null) ? sidebarUser.getRole() : "";
%>
<div class="d-flex flex-column flex-shrink-0 p-3 text-white bg-dark border-end border-secondary sidebar-wrapper" style="width: 250px; min-height: calc(100vh - 56px);">
    <ul class="nav nav-pills flex-column mb-auto">
        
        <% if ("ADMIN".equalsIgnoreCase(sidebarRole)) { %>
            <li class="nav-item">
                <a href="<%= request.getContextPath() %>/jsp/admin-dashboard.jsp" class="nav-link text-white d-flex align-items-center py-3">
                    <span class="fs-5 me-2">📊</span> Dashboard
                </a>
            </li>
            <li>
                <a href="<%= request.getContextPath() %>/patients?action=list" class="nav-link text-white d-flex align-items-center py-3">
                    <span class="fs-5 me-2">📂</span> Patient Directory
                </a>
            </li>
            <li>
                <a href="<%= request.getContextPath() %>/patients/add" class="nav-link text-white d-flex align-items-center py-3">
                    <span class="fs-5 me-2">➕</span> Register Patient
                </a>
            </li>
        <% } %>

        <% if ("AUDITOR".equalsIgnoreCase(sidebarRole)) { %>
            <li class="nav-item">
                <a href="<%= request.getContextPath() %>/jsp/auditor-dashboard.jsp" class="nav-link text-white d-flex align-items-center py-3">
                    <span class="fs-5 me-2">📊</span> Dashboard
                </a>
            </li>
        <% } %>

        <%-- Both roles can view logs and verify if authorized --%>
        <% if ("ADMIN".equalsIgnoreCase(sidebarRole) || "AUDITOR".equalsIgnoreCase(sidebarRole)) { %>
            <hr class="border-secondary">
            <li>
                <a href="<%= request.getContextPath() %>/audit" class="nav-link text-white d-flex align-items-center py-3">
                    <span class="fs-5 me-2">📋</span> System Audit Logs
                </a>
            </li>
            <li>
                <a href="<%= request.getContextPath() %>/audit/verify" class="nav-link text-white d-flex align-items-center py-3">
                    <span class="fs-5 me-2">🔑</span> Verify Integrity
                </a>
            </li>
        <% } %>
        
    </ul>
    
    <div class="mt-auto pt-3 border-top border-secondary text-center">
        <small class="text-muted font-monospace" style="font-size: 0.7rem;">v1.0.0-PROD</small>
    </div>
</div>
