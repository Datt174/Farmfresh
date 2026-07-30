<%-- 
    Document   : index.jsp
    Created on : 18 Feb 2026, 1:07:53 am
    Author     : gotha
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>FarmFresh Marketplace</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css" rel="stylesheet">
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <!-- Custom CSS -->
    <style>
        /* Custom Styles for FarmFresh Marketplace */

        :root {
            --primary-color: #198754;
            --primary-dark: #146c43;
            --text-dark: #212529;
            --text-light: #6c757d;
            --bg-light: #f8f9fa;
        }

        body {
            font-family: 'Inter', sans-serif;
            color: var(--text-dark);
            -webkit-font-smoothing: antialiased;
        }

        /* Typography & Utilities */
        h1, h2, h3, h4, h5, h6 {
            font-weight: 700;
        }

        .tracking-wider {
            letter-spacing: 0.15em;
        }

        /* Navigation Overlay Navbar */
        .navbar {
            padding-top: 1.2rem;
            padding-bottom: 1.2rem;
            transition: all 0.3s ease;
        }

        .navbar-nav .nav-link {
            font-weight: 500;
            color: var(--text-dark) !important;
            padding: 0.5rem 1.2rem !important;
            position: relative;
            transition: color 0.3s ease;
        }

        .navbar-nav .nav-link:hover,
        .navbar-nav .nav-link.active {
            color: var(--primary-color) !important;
        }

        .navbar-nav .nav-link::after {
            content: '';
            position: absolute;
            width: 0;
            height: 2px;
            bottom: 0;
            left: 1.2rem;
            background-color: var(--primary-color);
            transition: width 0.3s ease;
        }

        .navbar-nav .nav-link:hover::after,
        .navbar-nav .nav-link.active::after {
            width: calc(100% - 2.4rem);
        }

        /* Hero Section */
        .hero-section {
            position: relative;
            background-image: url('https://images.unsplash.com/photo-1542838132-92c53300491e?ixlib=rb-4.0.3&auto=format&fit=crop&w=1920&q=80');
            background-size: cover;
            background-position: center;
            background-attachment: fixed; /* Parallax effect */
            height: 90vh;
            min-height: 600px;
        }

        .hero-overlay {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(135deg, rgba(15, 32, 39, 0.7), rgba(32, 58, 67, 0.6), rgba(44, 83, 100, 0.7));
            z-index: 1;
        }

        /* Animations */
        .animate-fade-up {
            opacity: 0;
            transform: translateY(30px);
            animation: fadeUp 0.8s cubic-bezier(0.1, 0, 0.1, 1) forwards;
        }

        .delay-1 { animation-delay: 0.2s; }
        .delay-2 { animation-delay: 0.4s; }

        @keyframes fadeUp {
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .hover-scale {
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }

        .hover-scale:hover {
            transform: translateY(-3px);
            box-shadow: 0 1rem 3rem rgba(0,0,0,.175)!important;
        }

        /* Feature Cards */
        .feature-card {
            transition: transform 0.3s ease, box-shadow 0.3s ease;
            border-radius: 16px;
            border: 1px solid rgba(0,0,0,0.05) !important;
        }

        .feature-card:hover {
            transform: translateY(-10px);
            box-shadow: 0 20px 40px rgba(0,0,0,0.08) !important;
        }

        .feature-icon {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2.2rem;
            transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        }

        .feature-card:hover .feature-icon {
            background-color: var(--primary-color) !important;
            color: white !important;
            transform: scale(1.1) rotate(5deg);
        }

        /* Product Cards */
        .product-card {
            border-radius: 16px;
            overflow: hidden;
            transition: transform 0.3s ease, box-shadow 0.3s ease;
            border: 1px solid rgba(0,0,0,0.05) !important;
        }

        .product-card:hover {
            transform: translateY(-8px);
            box-shadow: 0 15px 35px rgba(0,0,0,0.1) !important;
        }

        .product-image-wrapper {
            height: 220px;
        }

        .product-image-wrapper img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.6s cubic-bezier(0.1, 0, 0.1, 1);
        }

        .product-card:hover .product-image-wrapper img {
            transform: scale(1.1);
        }

        .badge {
            font-weight: 600;
            letter-spacing: 0.05em;
            backdrop-filter: blur(4px);
        }

        /* How It Works */
        .step-circle {
            width: 90px;
            height: 90px;
            border-radius: 50%;
            transition: all 0.4s ease;
        }

        /* CTA Section */
        .cta-section {
            position: relative;
            background-image: url('https://images.unsplash.com/photo-1500937386664-56d1dfef3854?ixlib=rb-4.0.3&auto=format&fit=crop&w=1920&q=80');
            background-size: cover;
            background-position: center;
            background-attachment: fixed;
        }

        .cta-overlay {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(25, 135, 84, 0.88); /* Success green with opacity */
            z-index: 1;
        }

        /* Footer Links */
        .footer-links a {
            color: rgba(255,255,255,0.6);
            text-decoration: none;
            transition: all 0.3s ease;
            display: inline-block;
        }

        .footer-links a:hover {
            color: white;
            transform: translateX(8px);
        }

        .social-icons .btn {
            width: 45px;
            height: 45px;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s ease;
        }

        .social-icons .btn:hover {
            background-color: var(--primary-color);
            border-color: var(--primary-color);
            transform: translateY(-4px);
            box-shadow: 0 10px 20px rgba(0,0,0,0.2);
        }

        /* Responsive fixes */
        @media (max-width: 991.98px) {
            .navbar-nav .nav-link::after {
                left: 0;
            }
            .navbar-nav .nav-link:hover::after,
            .navbar-nav .nav-link.active::after {
                width: 100%;
            }
            .navbar-collapse {
                padding: 1rem 0;
            }
        }
    </style>
</head>
<body>

    <!-- 1. Modern Navigation Bar -->
    <nav class="navbar navbar-expand-lg navbar-light bg-white sticky-top shadow-sm">
        <div class="container">
            <a class="navbar-brand fw-bold text-success fs-4" href="#">
                🌾 FarmFresh
            </a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav" aria-controls="navbarNav" aria-expanded="false" aria-label="Toggle navigation">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav ms-auto mb-2 mb-lg-0">
                    <li class="nav-item">
                        <a class="nav-link active" aria-current="page" href="#">Home</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="#marketplace">Marketplace</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="#about">About</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="#contact">Contact</a>
                    </li>
                </ul>
                <div class="d-flex ms-lg-4 mt-3 mt-lg-0 gap-2">
                    <a href="login.jsp" class="btn btn-outline-success px-4 fw-medium">Login</a>

                    <a href="register.jsp" class="btn btn-success px-4 fw-medium shadow-sm">Register</a>
                </div>
            </div>
        </div>
    </nav>

    <!-- 2. Hero Section -->
    <section class="hero-section text-center text-white d-flex align-items-center">
        <div class="container position-relative z-2">
            <h1 class="display-3 fw-bold mb-4 animate-fade-up">Fresh Produce Direct From Farmers</h1>
            <p class="lead mb-5 mx-auto animate-fade-up delay-1" style="max-width: 650px;">
                Connecting local farmers directly with buyers. Enjoy farm-to-table freshness while supporting your local agricultural community.
            </p>
            <div class="d-flex flex-column flex-sm-row justify-content-center gap-3 animate-fade-up delay-2">
                <a href="marketplace.jsp" class="btn btn-success btn-lg px-5 py-3 fw-semibold shadow-sm">
Explore Marketplace
</a>
                <a href="#join" class="btn btn-light btn-lg px-5 py-3 fw-semibold text-success shadow-sm">Join as Farmer</a>
            </div>
        </div>
        <div class="hero-overlay"></div>
    </section>

    <!-- 3. Features Section -->
    <section class="py-5 bg-light" id="about">
        <div class="container py-5">
            <div class="row g-4 text-center">
                <div class="col-md-4">
                    <div class="card h-100 border-0 shadow-sm feature-card p-4">
                        <div class="card-body">
                            <div class="feature-icon bg-success bg-opacity-10 text-success mb-4 mx-auto">
                                <i class="bi bi-person-lines-fill"></i>
                            </div>
                            <h4 class="card-title fw-bold mb-3">Direct Farmer Sales</h4>
                            <p class="card-text text-muted">Buy directly from the people who grow your food. No middlemen, just honest prices and direct support for rural communities.</p>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card h-100 border-0 shadow-sm feature-card p-4">
                        <div class="card-body">
                            <div class="feature-icon bg-success bg-opacity-10 text-success mb-4 mx-auto">
                                <i class="bi bi-flower1"></i>
                            </div>
                            <h4 class="card-title fw-bold mb-3">Fresh & Organic</h4>
                            <p class="card-text text-muted">Access farm-fresh, organically grown produce harvested at peak ripeness and delivered directly to your doorstep.</p>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card h-100 border-0 shadow-sm feature-card p-4">
                        <div class="card-body">
                            <div class="feature-icon bg-success bg-opacity-10 text-success mb-4 mx-auto">
                                <i class="bi bi-shield-check"></i>
                            </div>
                            <h4 class="card-title fw-bold mb-3">Secure Online Ordering</h4>
                            <p class="card-text text-muted">Shop with confidence using our secure payment gateways and robust buyer protection guarantees on every order.</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- 4. Popular Products Preview -->
    <section class="py-5" id="marketplace">
        <div class="container py-5">
            <div class="text-center mb-5">
                <span class="text-success fw-bold text-uppercase tracking-wider">Fresh Arrivals</span>
                <h2 class="display-5 fw-bold mt-2">Popular Products</h2>
            </div>
            <div class="row g-4">
                <!-- Product 1 -->
                <div class="col-md-6 col-lg-3">
                    <div class="card product-card h-100 border-0 shadow-sm">
                        <div class="position-relative overflow-hidden product-image-wrapper">
                            <img src="https://images.unsplash.com/photo-1592924357228-91a4daadcfea?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=80" class="card-img-top" alt="Organic Tomatoes" loading="lazy">
                            <span class="badge bg-success position-absolute top-0 end-0 m-3 shadow-sm rounded-pill px-3 py-2">Organic</span>
                        </div>
                        <div class="card-body text-center p-4">
                            <h5 class="card-title fw-bold mb-1">Organic Tomatoes</h5>
                            <p class="text-muted small mb-2"><i class="bi bi-geo-alt-fill text-success opacity-75"></i> Green Valley Farm</p>
                            <div class="fs-5 fw-bold text-success mb-3"> ₹50 <span class="fs-6 text-muted fw-normal">/ lb</span></div>
                            <a href="marketplace.jsp" class="btn btn-outline-success w-100 fw-medium">
View Marketplace
</a>
                        </div>
                    </div>
                </div>
                <!-- Product 2 -->
                <div class="col-md-6 col-lg-3">
                    <div class="card product-card h-100 border-0 shadow-sm">
                        <div class="position-relative overflow-hidden product-image-wrapper">
                            <img src="https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=80" class="card-img-top" alt="Fresh Broccoli" loading="lazy">
                        </div>
                        <div class="card-body text-center p-4">
                            <h5 class="card-title fw-bold mb-1">Crispy Carrot</h5>
                            <p class="text-muted small mb-2"><i class="bi bi-geo-alt-fill text-success opacity-75"></i> Sunrise Organics</p>
                            <div class="fs-5 fw-bold text-success mb-3"> ₹40 <span class="fs-6 text-muted fw-normal">/ head</span></div>
                            <a href="marketplace.jsp" class="btn btn-outline-success w-100 fw-medium">
View Marketplace
</a>
                        </div>
                    </div>
                </div>
                <!-- Product 3 -->
                <div class="col-md-6 col-lg-3">
                    <div class="card product-card h-100 border-0 shadow-sm">
                        <div class="position-relative overflow-hidden product-image-wrapper">
                            <img src="https://images.unsplash.com/photo-1550828520-4cb496926fc9?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=80" class="card-img-top" alt="Crisp Carrots" loading="lazy">
                            <span class="badge bg-success position-absolute top-0 end-0 m-3 shadow-sm rounded-pill px-3 py-2">Organic</span>
                        </div>
                        <div class="card-body text-center p-4">
                            <h5 class="card-title fw-bold mb-1">Pineapple</h5>
                            <p class="text-muted small mb-2"><i class="bi bi-geo-alt-fill text-success opacity-75"></i> Root Wellness Farm</p>
                            <div class="fs-5 fw-bold text-success mb-3"> ₹35 <span class="fs-6 text-muted fw-normal">/ bunch</span></div>
                            <a href="marketplace.jsp" class="btn btn-outline-success w-100 fw-medium">
View Marketplace
</a>
                        </div>
                    </div>
                </div>
                <!-- Product 4 -->
                <div class="col-md-6 col-lg-3">
                    <div class="card product-card h-100 border-0 shadow-sm">
                        <div class="position-relative overflow-hidden product-image-wrapper">
                            <img src="https://img.lb.wbmdstatic.com/vim/live/webmd/consumer_assets/site_images/articles/health_tools/healing_foods_slideshow/1800ss_getty_rf_apples.jpg?resize=750px:*&output-quality=75" class="card-img-top" alt="Honeycrisp Apples" loading="lazy">
                        </div>
                        <div class="card-body text-center p-4">
                            <h5 class="card-title fw-bold mb-1">Honeycrisp Apples</h5>
                            <p class="text-muted small mb-2"><i class="bi bi-geo-alt-fill text-success opacity-75"></i> Orchard Heights</p>
                            <div class="fs-5 fw-bold text-success mb-3"> ₹60 <span class="fs-6 text-muted fw-normal">/ lb</span></div>
                            <a href="marketplace.jsp" class="btn btn-outline-success w-100 fw-medium">
View Marketplace
</a>
                        </div>
                    </div>
                </div>
            </div>
            <div class="text-center mt-5">
                <button class="btn btn-success btn-lg px-5 py-3 rounded-pill shadow-sm fw-bold">Browse All Products <i class="bi bi-arrow-right ms-2"></i></button>
            </div>
        </div>
    </section>

    <!-- 5. How It Works Section -->
    <section class="py-5 bg-light">
        <div class="container py-5">
            <div class="text-center mb-5">
                <span class="text-success fw-bold text-uppercase tracking-wider">Simple Process</span>
                <h2 class="display-5 fw-bold mt-2">How It Works</h2>
            </div>
            <div class="row justify-content-center position-relative g-4">
                <!-- Connecting line for desktop -->
                <div class="col-12 d-none d-lg-block position-absolute" style="top: 25%; z-index: 1;">
                    <div style="height: 2px; width: 60%; background-color: #198754; margin: 0 auto; opacity: 0.3;"></div>
                </div>
                
                <div class="col-md-8 col-lg-4 text-center position-relative z-2">
                    <div class="step-circle bg-white text-success shadow mx-auto mb-4 d-flex align-items-center justify-content-center border border-success border-2">
                        <span class="fs-3 fw-bold">1</span>
                    </div>
                    <h4 class="fw-bold mb-3">Farmers List Products</h4>
                    <p class="text-muted px-lg-4">Farmers create profiles and upload their fresh harvest inventory with pricing and details easily.</p>
                </div>
                
                <div class="col-md-8 col-lg-4 text-center position-relative z-2">
                    <div class="step-circle bg-success text-white shadow-lg mx-auto mb-4 d-flex align-items-center justify-content-center" style="transform: scale(1.1);">
                        <span class="fs-3 fw-bold">2</span>
                    </div>
                    <h4 class="fw-bold mb-3">Buyers Browse Marketplace</h4>
                    <p class="text-muted px-lg-4">Consumers search for local, seasonal produce and discover amazing new farms in their area.</p>
                </div>
                
                <div class="col-md-8 col-lg-4 text-center position-relative z-2">
                    <div class="step-circle bg-white text-success shadow mx-auto mb-4 d-flex align-items-center justify-content-center border border-success border-2">
                        <span class="fs-3 fw-bold">3</span>
                    </div>
                    <h4 class="fw-bold mb-3">Orders Delivered</h4>
                    <p class="text-muted px-lg-4">Secure orders are placed and freshly harvested goods are delivered directly to the buyer's door.</p>
                </div>
            </div>
        </div>
    </section>

    <!-- 6. Call To Action Section -->
    <section class="cta-section text-white text-center py-5" id="join">
        <div class="container py-5 my-3 position-relative z-2">
            <div class="row justify-content-center">
                <div class="col-lg-8">
                    <h2 class="display-5 fw-bold mb-4">Are you a farmer looking to expand your reach?</h2>
                    <p class="lead mb-5 text-white-50">Join our growing community of local producers. Set up your digital farm stand in minutes and start selling directly to consumers in your area.</p>
                    <button class="btn btn-light btn-lg px-5 py-3 fw-bold text-success rounded-pill shadow-lg hover-scale">Register Your Farm Today</button>
                </div>
            </div>
        </div>
        <div class="cta-overlay"></div>
    </section>

    <!-- 7. Footer -->
    <footer class="bg-dark text-white pt-5 pb-4" id="contact">
        <div class="container pt-4">
            <div class="row gy-4">
                <div class="col-lg-4 pe-lg-5">
                    <a class="navbar-brand fw-bold text-success fs-3 mb-3 d-block" href="#">
                        🌾 FarmFresh
                    </a>
                    <p class="text-white-50 mb-4">Empowering local agriculture by bridging the gap between field and table. Eat fresh, support local communities, and live healthier.</p>
                    <div class="d-flex gap-3 social-icons">
                        <a href="#" class="btn btn-outline-light rounded-circle"><i class="bi bi-facebook"></i></a>
                        <a href="#" class="btn btn-outline-light rounded-circle"><i class="bi bi-twitter"></i></a>
                        <a href="#" class="btn btn-outline-light rounded-circle"><i class="bi bi-instagram"></i></a>
                        <a href="#" class="btn btn-outline-light rounded-circle"><i class="bi bi-linkedin"></i></a>
                    </div>
                </div>
                <div class="col-lg-2 col-md-4">
                    <h5 class="text-white mb-4 fw-bold">Quick Links</h5>
                    <ul class="list-unstyled footer-links">
                        <li class="mb-3"><a href="#"><i class="bi bi-chevron-right small text-success"></i> Home</a></li>
                        <li class="mb-3"><a href="#marketplace"><i class="bi bi-chevron-right small text-success"></i> Marketplace</a></li>
                        <li class="mb-3"><a href="#about"><i class="bi bi-chevron-right small text-success"></i> About Us</a></li>
                        <li class="mb-3"><a href="#"><i class="bi bi-chevron-right small text-success"></i> Blog</a></li>
                    </ul>
                </div>
                <div class="col-lg-2 col-md-4">
                    <h5 class="text-white mb-4 fw-bold">Support</h5>
                    <ul class="list-unstyled footer-links">
                        <li class="mb-3"><a href="#"><i class="bi bi-chevron-right small text-success"></i> FAQ</a></li>
                        <li class="mb-3"><a href="#"><i class="bi bi-chevron-right small text-success"></i> Shipping</a></li>
                        <li class="mb-3"><a href="#"><i class="bi bi-chevron-right small text-success"></i> Returns</a></li>
                        <li class="mb-3"><a href="#"><i class="bi bi-chevron-right small text-success"></i> Contact</a></li>
                    </ul>
                </div>
                <div class="col-lg-4 col-md-4">
                    <h5 class="text-white mb-4 fw-bold">Contact Us</h5>
                    <ul class="list-unstyled text-white-50">
                        <li class="mb-3 d-flex align-items-start gap-3">
                            <i class="bi bi-geo-alt mt-1 text-success fs-5"></i>
                            <span>DDU university Nadiad</span>
                        </li>
                        <li class="mb-3 d-flex align-items-center gap-3">
                            <i class="bi bi-envelope text-success fs-5"></i>
                            <span>farmfresh@gmail.com</span>
                        </li>
                        <li class="mb-3 d-flex align-items-center gap-3">
                            <i class="bi bi-telephone text-success fs-5"></i>
                            <span>+91 9725617969</span>
                        </li>
                    </ul>
                </div>
            </div>
            <hr class="mt-5 mb-4 border-secondary opacity-25">
            <div class="d-flex flex-column flex-md-row justify-content-between align-items-center text-white-50 small">
                <div class="mb-2 mb-md-0">
                    &copy; <span id="currentYear"></span> FarmFresh Marketplace. All rights reserved.
                </div>
                <div>
                    <a href="#" class="text-white-50 text-decoration-none me-3">Privacy Policy</a>
                    <a href="#" class="text-white-50 text-decoration-none">Terms of Service</a>
                </div>
            </div>
        </div>
    </footer>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    
    <!-- Custom JS -->
    <script>
        // Simple interaction scripts for FarmFresh Marketplace

        document.addEventListener('DOMContentLoaded', () => {
            // Set current year in footer dynamically
            const yearSpan = document.getElementById('currentYear');
            if (yearSpan) {
                yearSpan.textContent = new Date().getFullYear();
            }

            // Dynamic Navbar styling on scroll
            const navbar = document.querySelector('.navbar');
            window.addEventListener('scroll', () => {
                if (window.scrollY > 50) {
                    navbar.classList.add('shadow');
                    navbar.classList.remove('shadow-sm');
                    navbar.style.paddingTop = '0.5rem';
                    navbar.style.paddingBottom = '0.5rem';
                } else {
                    navbar.classList.remove('shadow');
                    navbar.classList.add('shadow-sm');
                    navbar.style.paddingTop = '1.2rem';
                    navbar.style.paddingBottom = '1.2rem';
                }
            });

            // Smooth scrolling for anchor links
            document.querySelectorAll('a[href^="#"]').forEach(anchor => {
                anchor.addEventListener('click', function(e) {
                    const targetId = this.getAttribute('href');
                    if (targetId === '#') return;
                    
                    const targetElement = document.querySelector(targetId);
                    if (targetElement) {
                        e.preventDefault();
                        targetElement.scrollIntoView({
                            behavior: 'smooth',
                            block: 'start'
                        });
                        
                        // If mobile menu is open, close it after clicking
                        const navbarToggler = document.querySelector('.navbar-toggler');
                        const navbarCollapse = document.querySelector('.navbar-collapse');
                        if (navbarCollapse.classList.contains('show')) {
                            navbarToggler.click();
                        }
                    }
                });
            });
        });
    </script>
</body>
</html>

