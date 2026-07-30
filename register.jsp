<%-- 
    Document   : register
    Created on : 28 Feb 2026, 2:37:12 pm
    Author     : gotha
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>FarmFresh Registration</title>

  <!-- Google Font -->
  <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">

  <!-- Bootstrap -->
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">

  <style>
    :root {
      --primary: #22c55e;
      --primary-dark: #16a34a;
      --bg-soft: #f4fbf6;
      --text-dark: #1f2937;
      --card-bg: rgba(255,255,255,0.9);
    }

    body.dark {
      --bg-soft: #0f172a;
      --text-dark: #e5e7eb;
      --card-bg: rgba(30,41,59,0.9);
      background: linear-gradient(135deg, #020617, #020617);
    }

    * { font-family: 'Poppins', sans-serif; }

    body {
      background: linear-gradient(135deg, #ecfdf5, #f0fdf4);
      min-height: 100vh;
      display: flex;
      align-items: center;
      justify-content: center;
      transition: background 0.4s ease;
    }

    .register-wrapper { width: 100%; max-width: 430px; }

    .register-card {
      border: none;
      border-radius: 24px;
      overflow: hidden;
      background: var(--card-bg);
      backdrop-filter: blur(16px);
      box-shadow: 0 25px 60px rgba(0,0,0,0.12);
      animation: fadeIn 0.6s ease;
    }

    @keyframes fadeIn {
      from { opacity: 0; transform: translateY(25px); }
      to { opacity: 1; transform: translateY(0); }
    }

    .register-header {
      background: linear-gradient(135deg, var(--primary), var(--primary-dark));
      padding: 28px;
      text-align: center;
      color: white;
      position: relative;
    }

    .logo-badge {
      width: 60px;
      height: 60px;
      border-radius: 18px;
      background: rgba(255,255,255,0.25);
      display: flex;
      align-items: center;
      justify-content: center;
      margin: 0 auto 10px;
      font-size: 28px;
      backdrop-filter: blur(6px);
    }

    .form-label { font-weight: 500; color: var(--text-dark); }

    .form-control, .form-select {
      border-radius: 14px;
      padding: 13px 14px;
      border: 1px solid #e5e7eb;
      transition: all 0.25s ease;
    }

    .form-control:focus, .form-select:focus {
      border-color: var(--primary);
      box-shadow: 0 0 0 0.18rem rgba(34,197,94,0.25);
    }

    .input-group-text {
      background: transparent;
      border-radius: 0 14px 14px 0;
      cursor: pointer;
    }

    .btn-register {
      background: linear-gradient(135deg, var(--primary), var(--primary-dark));
      border: none;
      border-radius: 14px;
      padding: 13px;
      font-weight: 500;
      letter-spacing: 0.4px;
      transition: all 0.25s ease;
    }

    .btn-register:hover {
      transform: translateY(-2px);
      box-shadow: 0 14px 30px rgba(34,197,94,0.35);
    }

    .strength-bar {
      height: 6px;
      border-radius: 10px;
      background: #e5e7eb;
      overflow: hidden;
      margin-top: 6px;
    }

    .strength-fill {
      height: 100%;
      width: 0%;
      background: red;
      transition: all 0.3s ease;
    }

    .dark-toggle {
      position: absolute;
      top: 15px;
      right: 15px;
      font-size: 14px;
      cursor: pointer;
      background: rgba(255,255,255,0.25);
      padding: 6px 10px;
      border-radius: 20px;
      backdrop-filter: blur(6px);
    }

    .login-link a {
      text-decoration: none;
      font-weight: 500;
      color: var(--primary-dark);
    }

    .login-link a:hover { text-decoration: underline; }

    .error-text {
      color: #ef4444;
      font-size: 13px;
      display: none;
    }
  </style>
</head>

<body>
  <div class="register-wrapper">
    <div class="card register-card">

      <div class="register-header">
        <div class="dark-toggle" onclick="toggleDark()">🌙</div>
        <div class="logo-badge">🌱</div>
        <h4>FarmFresh Registration</h4>
        <small>Create your account to continue</small>
      </div>

      <div class="card-body p-4">
        <form id="regForm" action="register" method="post" novalidate>

          <div class="mb-3">
            <label class="form-label">Full Name</label>
            <input type="text" name="name" id="name" class="form-control" placeholder="Enter your full name" required>
            <div class="error-text" id="nameError">Please enter your name</div>
          </div>

          <div class="mb-3">
            <label class="form-label">Email</label>
            <input type="email" name="email" id="email" class="form-control" placeholder="Enter your email" required>
            <div class="error-text" id="emailError">Enter valid email</div>
          </div>

          <div class="mb-3">
            <label class="form-label">Password</label>
            <div class="input-group">
              <input type="password" name="password" id="password" class="form-control" placeholder="Create strong password" required>
              <span class="input-group-text" onclick="togglePassword()">👁️</span>
            </div>
            <div class="strength-bar"><div class="strength-fill" id="strengthFill"></div></div>
          </div>

          <div class="mb-3">
            <label class="form-label">Phone</label>
            <input type="text" name="phone" class="form-control" placeholder="Optional">
          </div>

          <div class="mb-4">
            <label class="form-label">Register As</label>
            <select name="role" class="form-select">
              <option value="buyer">Buyer</option>
              <option value="farmer">Farmer</option>
            </select>
          </div>

          <div class="d-grid">
            <button class="btn btn-register text-white">Register</button>
          </div>
        </form>

        <div class="text-center mt-4 login-link">
          <span class="text-muted">Already have an account?</span><br>
          <a href="login.jsp">Login here</a>
        </div>
      </div>
    </div>
  </div>

  <script>
    // Dark mode
    function toggleDark() {
      document.body.classList.toggle('dark');
    }

    // Show/hide password
    function togglePassword() {
      const pwd = document.getElementById('password');
      pwd.type = pwd.type === 'password' ? 'text' : 'password';
    }

    // Password strength
    document.getElementById('password').addEventListener('input', function() {
      const val = this.value;
      const bar = document.getElementById('strengthFill');
      let strength = 0;

      if (val.length > 5) strength += 25;
      if (val.match(/[A-Z]/)) strength += 25;
      if (val.match(/[0-9]/)) strength += 25;
      if (val.match(/[^A-Za-z0-9]/)) strength += 25;

      bar.style.width = strength + '%';
      if (strength <= 25) bar.style.background = '#ef4444';
      else if (strength <= 50) bar.style.background = '#f59e0b';
      else if (strength <= 75) bar.style.background = '#3b82f6';
      else bar.style.background = '#22c55e';
    });

    // Form validation
    document.getElementById('regForm').addEventListener('submit', function(e) {
      let valid = true;
      const name = document.getElementById('name');
      const email = document.getElementById('email');

      if (name.value.trim() === '') {
        document.getElementById('nameError').style.display = 'block';
        valid = false;
      } else document.getElementById('nameError').style.display = 'none';

      const emailPattern = /^[^ ]+@[^ ]+\.[a-z]{2,3}$/;
      if (!email.value.match(emailPattern)) {
        document.getElementById('emailError').style.display = 'block';
        valid = false;
      } else document.getElementById('emailError').style.display = 'none';

      if (!valid) e.preventDefault();
    });
  </script>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
