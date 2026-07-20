<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>HealthGuard - Cryptographic Medical Audit System</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Inter', sans-serif;
            background-color: #f8f9fa;
        }
        .hero-section {
            background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
            color: #ffffff;
            padding: 100px 0;
            position: relative;
            overflow: hidden;
        }
        .hero-section::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 0;
            width: 100%;
            height: 100px;
            background: linear-gradient(to top right, #f8f9fa 49%, transparent 50%);
        }
        .hero-title {
            font-size: 3.5rem;
            font-weight: 800;
            letter-spacing: -1px;
            line-height: 1.2;
        }
        .hero-subtitle {
            font-size: 1.25rem;
            font-weight: 300;
            opacity: 0.9;
        }
        .btn-hero-primary {
            background-color: #0d6efd;
            border-color: #0d6efd;
            font-weight: 600;
            padding: 12px 36px;
            border-radius: 50px;
            transition: all 0.3s ease;
        }
        .btn-hero-primary:hover {
            background-color: #0b5ed7;
            transform: translateY(-2px);
        }
        .btn-hero-secondary {
            background-color: transparent;
            border: 2px solid #ffffff;
            color: #ffffff;
            font-weight: 600;
            padding: 12px 36px;
            border-radius: 50px;
            transition: all 0.3s ease;
        }
        .btn-hero-secondary:hover {
            background-color: #ffffff;
            color: #1e3c72;
            transform: translateY(-2px);
        }
        .feature-card {
            border: none;
            border-radius: 16px;
            padding: 30px;
            background: #ffffff;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.04);
            transition: all 0.3s ease;
            height: 100%;
        }
        .feature-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 40px rgba(0, 0, 0, 0.08);
        }
        .feature-icon {
            font-size: 2.5rem;
            margin-bottom: 20px;
            display: inline-block;
        }
        .nav-link {
            font-weight: 500;
        }
    </style>
</head>
<body>

    <!-- Header Navbar -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-dark px-4 py-3 shadow-sm">
        <div class="container">
            <a class="navbar-brand d-flex align-items-center" href="#">
                <span class="fs-4 fw-bold text-primary">🏥 HealthGuard</span>
                <span class="ms-2 badge bg-success text-xxs font-monospace" style="font-size:0.65rem;">HIPAA SECURE</span>
            </a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarContent">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarContent">
                <ul class="navbar-nav mx-auto mb-2 mb-lg-0">
                    <li class="nav-item"><a class="nav-link active" href="#">Home</a></li>
                    <li class="nav-item"><a class="nav-link text-light-50" href="#features">Features</a></li>
                    <li class="nav-item"><a class="nav-link text-light-50" href="#about">About</a></li>
                    <li class="nav-item"><a class="nav-link text-light-50" href="#contact">Contact</a></li>
                </ul>
                <div class="d-flex">
                    <a href="<%= request.getContextPath() %>/login" class="btn btn-primary px-4 rounded-pill">Portal Login</a>
                </div>
            </div>
        </div>
    </nav>

    <!-- Hero Section -->
    <header class="hero-section">
        <div class="container">
            <div class="row align-items-center py-5">
                <div class="col-lg-8 col-12 text-start">
                    <span class="badge bg-light text-primary font-monospace mb-3 px-3 py-2 rounded-pill" style="font-size: 0.85rem;">🔒 CRYPTOGRAPHIC DATA INTEGRITY</span>
                    <h1 class="hero-title mb-3">Tamper-Evident Healthcare Audit System</h1>
                    <p class="hero-subtitle mb-5">
                        Securing sensitive Patient Health Records (PHI) and clinical access logs using blockchain-inspired SHA-256 hash chaining. Fully HIPAA compliant and tamper-detectable.
                    </p>
                    <div class="d-flex gap-3">
                        <a href="<%= request.getContextPath() %>/login" class="btn btn-hero-primary shadow">Access Portal</a>
                        <a href="#features" class="btn btn-hero-secondary">Learn More</a>
                    </div>
                </div>
                <div class="col-lg-4 d-none d-lg-block text-center" style="font-size: 10rem;">
                    🛡️
                </div>
            </div>
        </div>
    </header>

    <!-- Features Section -->
    <section id="features" class="py-5 bg-light-subtle">
        <div class="container py-5">
            <div class="text-center mb-5">
                <span class="text-primary font-monospace fw-semibold text-uppercase">Core Standards</span>
                <h2 class="fw-bold text-dark mt-1">Advanced Compliance Architecture</h2>
                <p class="text-muted mx-auto" style="max-width: 600px;">Developed under strict guidelines to prevent record deletion, detect modifications, and audit user search histories.</p>
            </div>
            
            <div class="row g-4">
                
                <div class="col-md-6 col-lg-4">
                    <div class="card feature-card">
                        <span class="feature-icon">👤</span>
                        <h5 class="fw-bold">Patient Management</h5>
                        <p class="text-muted small">Complete CRUD operations to manage demographic records, diagnostics, doctor allocations, and contacts within a secure framework.</p>
                    </div>
                </div>
                
                <div class="col-md-6 col-lg-4">
                    <div class="card feature-card">
                        <span class="feature-icon">📋</span>
                        <h5 class="fw-bold">Secure Audit Logs</h5>
                        <p class="text-muted small">Automatic tracking of all data mutations and reads. Logs are write-once, append-only, and blocked from update/delete operations.</p>
                    </div>
                </div>
                
                <div class="col-md-6 col-lg-4">
                    <div class="card feature-card">
                        <span class="feature-icon">🔗</span>
                        <h5 class="fw-bold">SHA-256 Hash Chain</h5>
                        <p class="text-muted small">Logs are linked chronologically. Each entry contains a cryptographic hash of its payload and the preceding entry's hash.</p>
                    </div>
                </div>

                <div class="col-md-6 col-lg-4">
                    <div class="card feature-card">
                        <span class="feature-icon">🛡️</span>
                        <h5 class="fw-bold">Tamper Detection</h5>
                        <p class="text-muted small">The verifier recalculates the hash chain starting from the genesis block. Re-ordered, modified, or deleted logs break the chain instantly.</p>
                    </div>
                </div>
                
                <div class="col-md-6 col-lg-4">
                    <div class="card feature-card">
                        <span class="feature-icon">📊</span>
                        <h5 class="fw-bold">Auditor Dashboard</h5>
                        <p class="text-muted small">A dedicated dashboard to query transactions, filter logs by username/date, print audit documents, and export to CSV files.</p>
                    </div>
                </div>

                <div class="col-md-6 col-lg-4">
                    <div class="card feature-card">
                        <span class="feature-icon">📜</span>
                        <h5 class="fw-bold">HIPAA Compliance</h5>
                        <p class="text-muted small">Aligns directly with federal standards for electronic health security by logging every record read, view, or search query.</p>
                    </div>
                </div>

            </div>
        </div>
    </section>

    <!-- Info Section / About -->
    <section id="about" class="py-5 bg-white border-top border-bottom border-light">
        <div class="container py-5">
            <div class="row align-items-center">
                <div class="col-lg-6 col-12 text-center" style="font-size: 8rem;">
                    🏥
                </div>
                <div class="col-lg-6 col-12 mt-4 mt-lg-0">
                    <h3 class="fw-bold text-dark mb-3">Enterprise Grade Clinical Data Integrity</h3>
                    <p class="text-muted">
                        HealthGuard provides hospitals and healthcare clinics with a bulletproof ledger for managing patient charts. By combining traditional SQL architecture with cryptographic hash verification, the system creates a secure path of accountability. Any direct database override by internal or external actors is detected and pointed out instantly.
                    </p>
                </div>
            </div>
        </div>
    </section>

    <!-- Contact Section -->
    <section id="contact" class="py-5 bg-light">
        <div class="container py-5">
            <div class="row justify-content-center text-center">
                <div class="col-lg-8 col-12">
                    <h3 class="fw-bold text-dark mb-3">Authorized Inquiries</h3>
                    <p class="text-muted">
                        For system integrations, backup retention settings, and cryptographic support, contact your IT operations department.
                    </p>
                    <a href="mailto:support@healthguard.example.com" class="btn btn-outline-primary px-4 py-2 mt-3 rounded-pill">Contact Support</a>
                </div>
            </div>
        </div>
    </section>

    <!-- Footer -->
    <footer class="bg-dark text-white text-center py-4 border-top border-secondary">
        <div class="container">
            <p class="mb-0 text-muted" style="font-size: 0.85rem;">
                &copy; 2026 HealthGuard Inc. All rights reserved. 
                | <span class="text-primary font-monospace">HIPAA SECURE AUDIT CHAIN</span>
            </p>
        </div>
    </footer>

    <!-- Bootstrap Bundle with Popper -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
