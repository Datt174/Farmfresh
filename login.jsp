<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Redirect already-logged-in users
    if (session.getAttribute("user") != null) {
        response.sendRedirect("index.jsp");
        return;
    }
    String error = (String) request.getAttribute("error");
    boolean registered = "true".equals(request.getParameter("registered"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>FarmFresh – Login</title>
  <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <style>
    :root { --primary:#22c55e; --primary-dark:#16a34a; }
    * { font-family:'Poppins',sans-serif; }
    body { background:linear-gradient(135deg,#ecfdf5,#f0fdf4); min-height:100vh;
           display:flex; align-items:center; justify-content:center; }
    .login-card { border:none; border-radius:24px; background:rgba(255,255,255,.93);
                  backdrop-filter:blur(16px); box-shadow:0 25px 60px rgba(0,0,0,.12);
                  animation:fadeIn .5s ease; max-width:420px; width:100%; }
    @keyframes fadeIn { from{opacity:0;transform:translateY(20px)} to{opacity:1;transform:none} }
    .card-header-green { background:linear-gradient(135deg,var(--primary),var(--primary-dark));
                         border-radius:24px 24px 0 0; padding:28px; text-align:center; color:#fff; }
    .form-control { border-radius:12px; padding:12px 14px; border:1.5px solid #e5e7eb; transition:.25s; }
    .form-control:focus { border-color:var(--primary); box-shadow:0 0 0 .18rem rgba(34,197,94,.2); }
    .btn-primary-green { background:linear-gradient(135deg,var(--primary),var(--primary-dark));
                         border:none; border-radius:12px; padding:12px; font-weight:500;
                         width:100%; color:#fff; transition:.25s; }
    .btn-primary-green:hover { transform:translateY(-2px); box-shadow:0 10px 25px rgba(34,197,94,.35); }
    .input-group-text { background:transparent; border-left:0; cursor:pointer; border-radius:0 12px 12px 0; }
    .input-group .form-control { border-radius:12px 0 0 12px; border-right:0; }
  </style>
</head>
<body>
<div class="login-card mx-3">
  <div class="card-header-green">
    <div style="font-size:2.5rem">🌾</div>
    <h4 class="mb-0 mt-2 fw-bold">FarmFresh</h4>
    <small class="opacity-75">Welcome back! Please sign in</small>
  </div>
  <div class="p-4">

    <% if (registered) { %>
    <div class="alert alert-success py-2 text-center">✅ Registration successful! Please login.</div>
    <% } %>

    <% if (error != null) { %>
    <div class="alert alert-danger py-2 text-center"><%= error %></div>
    <% } %>

    <form action="login" method="post" id="loginForm" novalidate>
      <div class="mb-3">
        <label class="form-label fw-medium">Email Address</label>
        <input type="email" name="email" class="form-control" placeholder="you@example.com" required>
      </div>
      <div class="mb-4">
        <label class="form-label fw-medium">Password</label>
        <div class="input-group">
          <input type="password" name="password" id="password" class="form-control" placeholder="Enter password" required>
          <span class="input-group-text" onclick="togglePwd()" title="Show/hide password">👁</span>
        </div>
      </div>
      <button type="submit" class="btn-primary-green">Login</button>
    </form>

    <hr class="my-3">
    <p class="text-center text-muted mb-0">
      Don't have an account? <a href="register.jsp" class="text-success fw-medium">Register here</a>
    </p>
  </div>
</div>

<script>
  function togglePwd() {
    const p = document.getElementById('password');
    p.type = p.type === 'password' ? 'text' : 'password';
  }
</script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
