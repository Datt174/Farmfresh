<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.farmfresh.model.User, java.sql.*, com.farmfresh.util.DBConnection" %>
<%
    User adminUser = (User) session.getAttribute("user");
    if (adminUser == null || !adminUser.hasRole("admin")) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "dashboard");

    int totalUsers = 0, totalProducts = 0, totalFarmers = 0, totalBuyers = 0, totalOrders = 0;
    double totalRevenue = 0;
    try {
        Connection con = DBConnection.getConnection();
        PreparedStatement ps; ResultSet rs;

        ps = con.prepareStatement("SELECT COUNT(*) FROM users"); rs = ps.executeQuery();
        if (rs.next()) totalUsers = rs.getInt(1);

        ps = con.prepareStatement("SELECT COUNT(*) FROM users WHERE role='farmer'"); rs = ps.executeQuery();
        if (rs.next()) totalFarmers = rs.getInt(1);

        ps = con.prepareStatement("SELECT COUNT(*) FROM users WHERE role='buyer'"); rs = ps.executeQuery();
        if (rs.next()) totalBuyers = rs.getInt(1);

        ps = con.prepareStatement("SELECT COUNT(*) FROM products"); rs = ps.executeQuery();
        if (rs.next()) totalProducts = rs.getInt(1);

        ps = con.prepareStatement("SELECT COUNT(*) FROM orders"); rs = ps.executeQuery();
        if (rs.next()) totalOrders = rs.getInt(1);

        ps = con.prepareStatement("SELECT COALESCE(SUM(total_amount),0) FROM orders WHERE COALESCE(status,'') <> 'cancelled'"); rs = ps.executeQuery();
        if (rs.next()) totalRevenue = rs.getDouble(1);
    } catch (Exception e) { /* Dashboard metrics unavailable. */ }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Admin Dashboard – FarmFresh</title>
  <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=DM+Mono&display=swap" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
  <style>
    :root {
      --bg:#0f0f13; --s1:#17171f; --s2:#1f1f2e; --border:rgba(255,255,255,.07);
      --blue:#3b82f6; --blue-pale:rgba(59,130,246,.12);
      --green:#22c55e; --green-pale:rgba(34,197,94,.12);
      --purple:#a855f7; --purple-pale:rgba(168,85,247,.12);
      --orange:#f97316; --text:#f1f0ee; --muted:#8a8a9a;
    }
    * { box-sizing:border-box; margin:0; padding:0; }
    body { font-family:'DM Sans',sans-serif; background:var(--bg); color:var(--text); display:flex; min-height:100vh; }
    .main { margin-left:240px; flex:1; padding:36px 32px; }

    .header { margin-bottom:32px; }
    .header h1 { font-size:1.6rem; font-weight:700; }
    .header p  { color:var(--muted); font-size:.88rem; margin-top:4px; }

    .stats-grid { display:grid; grid-template-columns:repeat(3,1fr); gap:14px; margin-bottom:30px; }
    .stat { background:var(--s1); border:1px solid var(--border); border-radius:16px; padding:20px 22px;
             transition:transform .2s,border-color .2s; cursor:default; }
    .stat:hover { transform:translateY(-3px); border-color:rgba(255,255,255,.14); }
    .stat-top { display:flex; justify-content:space-between; align-items:center; margin-bottom:14px; }
    .stat-icon { width:38px; height:38px; border-radius:10px; display:flex; align-items:center; justify-content:center; font-size:1rem; }
    .stat-num { font-size:1.8rem; font-weight:700; line-height:1; font-family:'DM Mono',monospace; }
    .stat-lbl { font-size:.75rem; color:var(--muted); margin-top:4px; font-weight:500; }

    .section-title { font-size:.68rem; font-weight:600; text-transform:uppercase; letter-spacing:.1em; color:var(--muted); margin-bottom:14px; }
    .actions-row { display:grid; grid-template-columns:repeat(3,1fr); gap:14px; margin-bottom:30px; }
    .action-card { background:var(--s1); border:1px solid var(--border); border-radius:16px; padding:22px;
                    text-decoration:none; color:var(--text); display:flex; flex-direction:column; gap:8px;
                    transition:all .22s; }
    .action-card:hover { color:var(--text); transform:translateY(-4px); border-color:rgba(255,255,255,.14); }
    .action-icon { font-size:1.8rem; }
    .action-card h3 { font-size:.95rem; font-weight:700; margin-top:4px; }
    .action-card p  { font-size:.78rem; color:var(--muted); line-height:1.5; flex:1; }
    .action-cta { display:inline-flex; align-items:center; gap:6px; font-size:.78rem; font-weight:700;
                   padding:7px 14px; border-radius:9px; text-decoration:none; transition:.2s; width:fit-content; margin-top:4px; }

    .ac-blue:hover  { box-shadow:0 0 0 1px rgba(59,130,246,.3),0 8px 20px rgba(59,130,246,.12); }
    .ac-blue  .action-cta { background:var(--blue-pale); color:var(--blue); }
    .ac-blue  .action-cta:hover { background:var(--blue); color:#fff; }

    .ac-green:hover { box-shadow:0 0 0 1px rgba(34,197,94,.3),0 8px 20px rgba(34,197,94,.12); }
    .ac-green .action-cta { background:var(--green-pale); color:var(--green); }
    .ac-green .action-cta:hover { background:var(--green); color:#fff; }

    .ac-purple:hover { box-shadow:0 0 0 1px rgba(168,85,247,.3),0 8px 20px rgba(168,85,247,.12); }
    .ac-purple .action-cta { background:var(--purple-pale); color:var(--purple); }
    .ac-purple .action-cta:hover { background:var(--purple); color:#fff; }

    .panels { display:grid; grid-template-columns:1fr 1fr; gap:14px; }
    .panel { background:var(--s1); border:1px solid var(--border); border-radius:16px; padding:22px; }
    .panel-title { font-size:.68rem; font-weight:600; text-transform:uppercase; letter-spacing:.08em; color:var(--muted); margin-bottom:16px; }
    .panel-row { display:flex; justify-content:space-between; align-items:center; padding:10px 0; border-bottom:1px solid var(--border); }
    .panel-row:last-child { border:none; }
    .panel-row .pk { font-size:.84rem; color:var(--muted); }
    .panel-row .pv { font-weight:700; font-family:'DM Mono',monospace; font-size:.9rem; }
  </style>
</head>
<body>
<jsp:include page="sidebar_admin.jsp"/>

<main class="main">
  <div class="header">
    <h1>Admin Dashboard ⚙️</h1>
    <p>Platform-wide overview and management controls.</p>
  </div>

  <div class="stats-grid">
    <div class="stat">
      <div class="stat-top">
        <div class="stat-icon" style="background:var(--blue-pale)"><i class="bi bi-people" style="color:var(--blue)"></i></div>
        <i class="bi bi-arrow-up-right" style="color:var(--blue);font-size:.8rem"></i>
      </div>
      <div class="stat-num" style="color:var(--blue)"><%= totalUsers %></div>
      <div class="stat-lbl">Total Users</div>
    </div>
    <div class="stat">
      <div class="stat-top">
        <div class="stat-icon" style="background:var(--green-pale)"><i class="bi bi-box-seam" style="color:var(--green)"></i></div>
        <i class="bi bi-arrow-up-right" style="color:var(--green);font-size:.8rem"></i>
      </div>
      <div class="stat-num" style="color:var(--green)"><%= totalProducts %></div>
      <div class="stat-lbl">Listed Products</div>
    </div>
    <div class="stat">
      <div class="stat-top">
        <div class="stat-icon" style="background:var(--purple-pale)"><i class="bi bi-currency-rupee" style="color:var(--purple)"></i></div>
        <i class="bi bi-arrow-up-right" style="color:var(--purple);font-size:.8rem"></i>
      </div>
      <div class="stat-num" style="color:var(--purple);font-size:1.5rem">₹<%= String.format("%,.0f", totalRevenue) %></div>
      <div class="stat-lbl">Total Revenue</div>
    </div>
  </div>

  <div class="section-title">Manage Platform</div>
  <div class="actions-row">
    <a href="admin_users.jsp" class="action-card ac-blue">
      <div class="action-icon">👥</div>
      <h3>Manage Users</h3>
      <p>View all registered farmers and buyers. Remove accounts if needed.</p>
      <span class="action-cta">View Users <i class="bi bi-arrow-right"></i></span>
    </a>
    <a href="admin_products.jsp" class="action-card ac-green">
      <div class="action-icon">🥦</div>
      <h3>Manage Products</h3>
      <p>Browse all product listings and remove inappropriate entries.</p>
      <span class="action-cta">View Products <i class="bi bi-arrow-right"></i></span>
    </a>
    <a href="admin_orders.jsp" class="action-card ac-purple">
      <div class="action-icon">📦</div>
      <h3>Manage Orders</h3>
      <p>View all placed orders across the platform and cancel if required.</p>
      <span class="action-cta">View Orders <i class="bi bi-arrow-right"></i></span>
    </a>
  </div>

  <div class="panels">
    <div class="panel">
      <div class="panel-title">User Breakdown</div>
      <div class="panel-row"><span class="pk">Total Users</span><span class="pv" style="color:var(--blue)"><%= totalUsers %></span></div>
      <div class="panel-row"><span class="pk">Farmers</span><span class="pv" style="color:var(--green)"><%= totalFarmers %></span></div>
      <div class="panel-row"><span class="pk">Buyers</span><span class="pv" style="color:#60a5fa"><%= totalBuyers %></span></div>
    </div>
    <div class="panel">
      <div class="panel-title">Platform Summary</div>
      <div class="panel-row"><span class="pk">Products Listed</span><span class="pv" style="color:var(--green)"><%= totalProducts %></span></div>
      <div class="panel-row"><span class="pk">Total Orders</span><span class="pv" style="color:var(--purple)"><%= totalOrders %></span></div>
      <div class="panel-row"><span class="pk">Total Revenue</span><span class="pv" style="color:var(--orange)">₹<%= String.format("%,.2f", totalRevenue) %></span></div>
    </div>
  </div>
</main>
</body>
</html>
