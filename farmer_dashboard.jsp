<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.farmfresh.model.User, java.sql.*, com.farmfresh.util.DBConnection" %>
<%
    User farmerUser = (User) session.getAttribute("user");
    if (farmerUser == null || !farmerUser.hasRole("farmer")) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "dashboard");

    int totalProducts = 0, totalOrders = 0, lowStock = 0;
    double totalEarnings = 0;
    String topProduct = "—";
    try {
        Connection con = DBConnection.getConnection();
        PreparedStatement ps; ResultSet rs;

        ps = con.prepareStatement("SELECT COUNT(*) FROM products WHERE farmer_id=?");
        ps.setInt(1, farmerUser.getUserId()); rs = ps.executeQuery();
        if (rs.next()) totalProducts = rs.getInt(1);

        ps = con.prepareStatement("SELECT COUNT(*) FROM products WHERE farmer_id=? AND stock <= 5");
        ps.setInt(1, farmerUser.getUserId()); rs = ps.executeQuery();
        if (rs.next()) lowStock = rs.getInt(1);

        ps = con.prepareStatement(
            "SELECT COUNT(*) FROM orders o JOIN order_items oi ON oi.order_id=o.order_id JOIN products p ON oi.product_id=p.product_id WHERE p.farmer_id=?");
        ps.setInt(1, farmerUser.getUserId()); rs = ps.executeQuery();
        if (rs.next()) totalOrders = rs.getInt(1);

        ps = con.prepareStatement(
            "SELECT COALESCE(SUM(o.total_amount),0) FROM orders o JOIN order_items oi ON oi.order_id=o.order_id JOIN products p ON oi.product_id=p.product_id WHERE p.farmer_id=? AND COALESCE(o.status,'') <> 'cancelled'");
        ps.setInt(1, farmerUser.getUserId()); rs = ps.executeQuery();
        if (rs.next()) totalEarnings = rs.getDouble(1);

        ps = con.prepareStatement(
            "SELECT p.product_name, COUNT(*) AS cnt FROM orders o " +
            "JOIN products p ON o.product_id=p.product_id " +
            "WHERE p.farmer_id=? GROUP BY p.product_name ORDER BY cnt DESC LIMIT 1");
        ps.setInt(1, farmerUser.getUserId()); rs = ps.executeQuery();
        if (rs.next()) topProduct = rs.getString("product_name");
    } catch (Exception e) { /* Farmer dashboard data unavailable. */ }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Farmer Dashboard – FarmFresh</title>
  <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
  <style>
    :root {
      --bg:#fafaf7; --surface:#ffffff; --border:#e8e8e4;
      --green-dark:#14532d; --green:#16a34a; --green-mid:#22c55e; --green-pale:#f0fdf4;
      --amber:#d97706; --amber-pale:#fffbeb;
      --sky:#0284c7; --sky-pale:#f0f9ff;
      --red:#dc2626; --red-pale:#fef2f2;
      --text:#1c1c1c; --muted:#737373;
    }
    * { box-sizing:border-box; margin:0; padding:0; }
    body { font-family:'Outfit',sans-serif; background:var(--bg); color:var(--text); display:flex; min-height:100vh; }
    .main { margin-left:220px; flex:1; padding:36px 32px; }

    .header { margin-bottom:32px; }
    .header h1 { font-size:1.65rem; font-weight:800; }
    .header h1 .hi { color:var(--green); }
    .header p { color:var(--muted); font-size:.88rem; margin-top:4px; }

    .alert-banner { display:flex; align-items:center; gap:10px; padding:12px 18px;
                     background:var(--amber-pale); border:1.5px solid #fcd34d; border-radius:12px;
                     margin-bottom:24px; font-size:.85rem; color:#92400e; font-weight:600; }

    .kpi-grid { display:grid; grid-template-columns:repeat(4,1fr); gap:14px; margin-bottom:28px; }
    .kpi { background:var(--surface); border:1.5px solid var(--border); border-radius:16px; padding:20px; transition:transform .2s,box-shadow .2s; }
    .kpi:hover { transform:translateY(-3px); box-shadow:0 6px 20px rgba(0,0,0,.06); }
    .kpi-top { display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:14px; }
    .kpi-icon { width:40px; height:40px; border-radius:11px; display:flex; align-items:center; justify-content:center; font-size:1.1rem; }
    .kpi-val { font-size:1.8rem; font-weight:800; line-height:1; }
    .kpi-lbl { font-size:.76rem; color:var(--muted); margin-top:4px; font-weight:600; }

    .section-label { font-size:.7rem; font-weight:700; text-transform:uppercase; letter-spacing:.1em; color:var(--muted); margin-bottom:14px; }
    .cards-grid { display:grid; grid-template-columns:repeat(3,1fr); gap:16px; margin-bottom:28px; }
    .card { background:var(--surface); border:1.5px solid var(--border); border-radius:18px;
             padding:22px; text-decoration:none; color:var(--text); display:flex; flex-direction:column; gap:10px;
             transition:all .22s; position:relative; overflow:hidden; }
    .card:hover { color:var(--text); transform:translateY(-4px); }
    .card-stripe { position:absolute; left:0; top:0; bottom:0; width:4px; border-radius:18px 0 0 18px; }
    .card-emoji { font-size:2rem; }
    .card h3 { font-size:1rem; font-weight:800; padding-left:10px; }
    .card p  { font-size:.8rem; color:var(--muted); line-height:1.5; padding-left:10px; }
    .card-btn { margin-top:6px; margin-left:10px; display:inline-flex; align-items:center; gap:6px;
                 font-size:.8rem; font-weight:700; padding:7px 14px; border-radius:9px; text-decoration:none; transition:.2s; width:fit-content; }

    .c-add:hover { border-color:rgba(22,163,74,.4); box-shadow:0 8px 20px rgba(22,163,74,.1); }
    .c-add .card-stripe { background:var(--green); }
    .c-add .card-btn { background:var(--green-pale); color:var(--green); }
    .c-add .card-btn:hover { background:var(--green); color:#fff; }

    .c-products:hover { border-color:rgba(2,132,199,.4); box-shadow:0 8px 20px rgba(2,132,199,.1); }
    .c-products .card-stripe { background:var(--sky); }
    .c-products .card-btn { background:var(--sky-pale); color:var(--sky); }
    .c-products .card-btn:hover { background:var(--sky); color:#fff; }

    .c-orders:hover { border-color:rgba(217,119,6,.4); box-shadow:0 8px 20px rgba(217,119,6,.1); }
    .c-orders .card-stripe { background:var(--amber); }
    .c-orders .card-btn { background:var(--amber-pale); color:var(--amber); }
    .c-orders .card-btn:hover { background:var(--amber); color:#fff; }

    .panels { display:grid; grid-template-columns:1fr 1fr; gap:16px; }
    .panel { background:var(--surface); border:1.5px solid var(--border); border-radius:16px; padding:22px; }
    .panel-title { font-size:.7rem; font-weight:700; text-transform:uppercase; letter-spacing:.09em; color:var(--muted); margin-bottom:16px; }
    .panel-row { display:flex; justify-content:space-between; align-items:center; padding:10px 0; border-bottom:1px solid var(--border); }
    .panel-row:last-child { border:none; }
    .panel-row .pk { font-size:.84rem; color:var(--muted); }
    .panel-row .pv { font-weight:700; font-size:.9rem; }
  </style>
</head>
<body>
<jsp:include page="sidebar_farmer.jsp"/>

<main class="main">
  <div class="header">
    <h1>Hello, <span class="hi"><%= farmerUser.getName().split(" ")[0] %></span> 👨‍🌾</h1>
    <p>Here's how your farm is performing on the marketplace.</p>
  </div>

  <% if (lowStock > 0) { %>
  <div class="alert-banner">
    <i class="bi bi-exclamation-triangle-fill" style="font-size:1.1rem"></i>
    <strong><%= lowStock %> product(s)</strong> are running low on stock — consider restocking soon.
    <a href="my_products.jsp" style="margin-left:auto;color:inherit;font-weight:800">Manage →</a>
  </div>
  <% } %>

  <div class="kpi-grid">
    <div class="kpi">
      <div class="kpi-top">
        <div class="kpi-icon" style="background:var(--green-pale)"><i class="bi bi-box-seam" style="color:var(--green)"></i></div>
        <i class="bi bi-arrow-up-right" style="color:var(--green);font-size:.85rem"></i>
      </div>
      <div class="kpi-val" style="color:var(--green)"><%= totalProducts %></div>
      <div class="kpi-lbl">Products Listed</div>
    </div>
    <div class="kpi">
      <div class="kpi-top">
        <div class="kpi-icon" style="background:var(--sky-pale)"><i class="bi bi-bag-check" style="color:var(--sky)"></i></div>
        <i class="bi bi-arrow-up-right" style="color:var(--sky);font-size:.85rem"></i>
      </div>
      <div class="kpi-val" style="color:var(--sky)"><%= totalOrders %></div>
      <div class="kpi-lbl">Orders Received</div>
    </div>
    <div class="kpi">
      <div class="kpi-top">
        <div class="kpi-icon" style="background:var(--amber-pale)"><i class="bi bi-currency-rupee" style="color:var(--amber)"></i></div>
        <i class="bi bi-arrow-up-right" style="color:var(--amber);font-size:.85rem"></i>
      </div>
      <div class="kpi-val" style="color:var(--amber);font-size:1.5rem">₹<%= String.format("%,.0f", totalEarnings) %></div>
      <div class="kpi-lbl">Total Earnings</div>
    </div>
    <div class="kpi">
      <div class="kpi-top">
        <div class="kpi-icon" style="background:var(--red-pale)"><i class="bi bi-exclamation-circle" style="color:var(--red)"></i></div>
      </div>
      <div class="kpi-val" style="color:<%= lowStock > 0 ? "var(--red)" : "var(--green)" %>"><%= lowStock %></div>
      <div class="kpi-lbl">Low Stock Alerts</div>
    </div>
  </div>

  <div class="section-label">Quick Actions</div>
  <div class="cards-grid">
    <a href="add_product.jsp" class="card c-add">
      <div class="card-stripe"></div><div class="card-emoji">🌱</div>
      <h3>Add New Product</h3><p>List a new crop or farm product on the marketplace.</p>
      <span class="card-btn">Add Product <i class="bi bi-arrow-right"></i></span>
    </a>
    <a href="my_products.jsp" class="card c-products">
      <div class="card-stripe"></div><div class="card-emoji">🥦</div>
      <h3>Manage Products</h3><p>Edit prices, update stock, or remove listings.</p>
      <span class="card-btn">View Products <i class="bi bi-arrow-right"></i></span>
    </a>
    <a href="farmer_orders.jsp" class="card c-orders">
      <div class="card-stripe"></div><div class="card-emoji">📦</div>
      <h3>View Orders</h3><p>See all incoming buyer orders for your products.</p>
      <span class="card-btn">View Orders <i class="bi bi-arrow-right"></i></span>
    </a>
  </div>

  <div class="panels">
    <div class="panel">
      <div class="panel-title">Farm Account</div>
      <div class="panel-row"><span class="pk">Name</span><span class="pv"><%= farmerUser.getName() %></span></div>
      <div class="panel-row"><span class="pk">Email</span><span class="pv" style="font-size:.8rem"><%= farmerUser.getEmail() %></span></div>
      <div class="panel-row"><span class="pk">Phone</span><span class="pv"><%= farmerUser.getPhone() != null && !farmerUser.getPhone().isBlank() ? farmerUser.getPhone() : "—" %></span></div>
      <div class="panel-row"><span class="pk">Role</span><span class="pv" style="color:var(--green)">Farmer</span></div>
    </div>
    <div class="panel">
      <div class="panel-title">Performance Snapshot</div>
      <div class="panel-row"><span class="pk">Products Listed</span><span class="pv" style="color:var(--green)"><%= totalProducts %></span></div>
      <div class="panel-row"><span class="pk">Orders Received</span><span class="pv" style="color:var(--sky)"><%= totalOrders %></span></div>
      <div class="panel-row"><span class="pk">Total Earnings</span><span class="pv" style="color:var(--amber)">₹<%= String.format("%,.2f", totalEarnings) %></span></div>
      <div class="panel-row"><span class="pk">Best Seller</span><span class="pv" style="font-size:.83rem"><%= topProduct %></span></div>
    </div>
  </div>
</main>
</body>
</html>
