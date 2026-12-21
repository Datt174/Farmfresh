<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.farmfresh.model.User, java.sql.*, com.farmfresh.util.DBConnection" %>
<%
    User buyerUser = (User) session.getAttribute("user");
    if (buyerUser == null || !buyerUser.hasRole("buyer")) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "dashboard");

    int cartCount = 0, orderCount = 0;
    double totalSpent = 0;
    String lastProduct = "—";
    try {
        Connection con = DBConnection.getConnection();
        PreparedStatement ps;  ResultSet rs;

        ps = con.prepareStatement("SELECT COUNT(*) FROM cart_items ci JOIN cart c ON ci.cart_id=c.cart_id WHERE c.buyer_id=?");
        ps.setInt(1, buyerUser.getUserId()); rs = ps.executeQuery();
        if (rs.next()) cartCount = rs.getInt(1);

        ps = con.prepareStatement("SELECT COUNT(*) FROM orders WHERE buyer_id=?");
        ps.setInt(1, buyerUser.getUserId()); rs = ps.executeQuery();
        if (rs.next()) orderCount = rs.getInt(1);

        ps = con.prepareStatement("SELECT COALESCE(SUM(total_amount),0) FROM orders WHERE buyer_id=? AND COALESCE(status,'') <> 'cancelled'");
        ps.setInt(1, buyerUser.getUserId()); rs = ps.executeQuery();
        if (rs.next()) totalSpent = rs.getDouble(1);

        ps = con.prepareStatement(
            "SELECT p.product_name FROM orders o JOIN order_items oi ON oi.order_id=o.order_id JOIN products p ON oi.product_id=p.product_id " +
            "WHERE o.buyer_id=? ORDER BY o.order_id DESC LIMIT 1");
        ps.setInt(1, buyerUser.getUserId()); rs = ps.executeQuery();
        if (rs.next()) lastProduct = rs.getString(1);
    } catch (Exception e) { /* Buyer dashboard data unavailable. */ }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Buyer Dashboard – FarmFresh</title>
  <link href="https://fonts.googleapis.com/css2?family=Nunito:wght@300;400;600;700;800&display=swap" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
  <style>
    :root {
      --bg:#f0fdf4; --surface:#ffffff; --border:#e5e7eb;
      --primary:#16a34a; --primary-light:#22c55e; --primary-pale:#dcfce7;
      --accent:#0ea5e9; --accent-pale:#e0f2fe;
      --warn:#f59e0b; --warn-pale:#fef3c7;
      --text:#111827; --muted:#6b7280;
    }
    * { box-sizing:border-box; margin:0; padding:0; }
    body { font-family:'Nunito',sans-serif; background:var(--bg); color:var(--text); display:flex; min-height:100vh; }
    .main { margin-left:230px; flex:1; padding:36px 32px; }

    .page-header { margin-bottom:32px; }
    .greeting { font-size:1.6rem; font-weight:800; }
    .greeting span { color:var(--primary); }
    .sub { color:var(--muted); font-size:.9rem; margin-top:4px; }

    .stats-row { display:grid; grid-template-columns:repeat(3,1fr); gap:16px; margin-bottom:32px; }
    .stat-pill { background:var(--surface); border:1.5px solid var(--border); border-radius:18px;
                  padding:20px 22px; display:flex; align-items:center; gap:16px; transition:transform .2s,box-shadow .2s; }
    .stat-pill:hover { transform:translateY(-3px); box-shadow:0 8px 24px rgba(0,0,0,.07); }
    .stat-icon { width:48px; height:48px; border-radius:14px; display:flex; align-items:center; justify-content:center; font-size:1.3rem; flex-shrink:0; }
    .stat-info .num { font-size:1.6rem; font-weight:800; line-height:1; }
    .stat-info .lbl { font-size:.78rem; color:var(--muted); margin-top:2px; font-weight:600; }

    .section-label { font-size:.7rem; font-weight:700; text-transform:uppercase; letter-spacing:.1em; color:var(--muted); margin-bottom:14px; }
    .actions-grid { display:grid; grid-template-columns:repeat(3,1fr); gap:16px; margin-bottom:32px; }
    .action-card { background:var(--surface); border:1.5px solid var(--border); border-radius:20px;
                    padding:24px; text-decoration:none; color:var(--text); display:flex; flex-direction:column; gap:10px;
                    transition:all .25s; overflow:hidden; position:relative; }
    .action-card:hover { transform:translateY(-5px); color:var(--text); }
    .action-card .top-accent { position:absolute; top:0; left:0; right:0; height:4px; border-radius:20px 20px 0 0; }
    .action-card .ac-icon { font-size:2.2rem; }
    .action-card h3 { font-size:1.05rem; font-weight:800; margin-top:4px; }
    .action-card p  { font-size:.82rem; color:var(--muted); line-height:1.5; }
    .action-card .cta { margin-top:8px; display:inline-flex; align-items:center; gap:6px;
                         font-size:.82rem; font-weight:700; padding:8px 16px; border-radius:10px;
                         text-decoration:none; transition:.2s; }

    .ac-market:hover { border-color:rgba(22,163,74,.4); box-shadow:0 8px 24px rgba(22,163,74,.1); }
    .ac-market .top-accent { background:var(--primary); }
    .ac-market .cta { background:var(--primary-pale); color:var(--primary); }
    .ac-market .cta:hover { background:var(--primary); color:#fff; }

    .ac-cart:hover { border-color:rgba(245,158,11,.4); box-shadow:0 8px 24px rgba(245,158,11,.1); }
    .ac-cart .top-accent { background:var(--warn); }
    .ac-cart .cta { background:var(--warn-pale); color:#92400e; }
    .ac-cart .cta:hover { background:var(--warn); color:#fff; }

    .ac-orders:hover { border-color:rgba(14,165,233,.4); box-shadow:0 8px 24px rgba(14,165,233,.1); }
    .ac-orders .top-accent { background:var(--accent); }
    .ac-orders .cta { background:var(--accent-pale); color:#0369a1; }
    .ac-orders .cta:hover { background:var(--accent); color:#fff; }

    .info-row { display:grid; grid-template-columns:1fr 1fr; gap:16px; }
    .info-card { background:var(--surface); border:1.5px solid var(--border); border-radius:18px; padding:22px; }
    .info-card h4 { font-size:.75rem; font-weight:700; text-transform:uppercase; letter-spacing:.08em; color:var(--muted); margin-bottom:16px; }
    .info-row-item { display:flex; justify-content:space-between; align-items:center; padding:10px 0; border-bottom:1px solid var(--border); }
    .info-row-item:last-child { border:none; }
    .info-row-item .k { font-size:.85rem; color:var(--muted); }
    .info-row-item .v { font-weight:700; font-size:.9rem; }
  </style>
</head>
<body>
<jsp:include page="sidebar_buyer.jsp"/>

<main class="main">
  <div class="page-header">
    <div class="greeting">Welcome back, <span><%= buyerUser.getName().split(" ")[0] %></span>! 🛍️</div>
    <div class="sub">Here's a snapshot of your shopping activity.</div>
  </div>

  <div class="stats-row">
    <div class="stat-pill">
      <div class="stat-icon" style="background:var(--primary-pale)">🛒</div>
      <div class="stat-info"><div class="num" style="color:var(--primary)"><%= cartCount %></div><div class="lbl">Items in Cart</div></div>
    </div>
    <div class="stat-pill">
      <div class="stat-icon" style="background:var(--accent-pale)">📦</div>
      <div class="stat-info"><div class="num" style="color:var(--accent)"><%= orderCount %></div><div class="lbl">Orders Placed</div></div>
    </div>
    <div class="stat-pill">
      <div class="stat-icon" style="background:var(--warn-pale)">💰</div>
      <div class="stat-info"><div class="num" style="color:var(--warn)">₹<%= String.format("%,.0f", totalSpent) %></div><div class="lbl">Total Spent</div></div>
    </div>
  </div>

  <div class="section-label">Quick Actions</div>
  <div class="actions-grid">
    <a href="marketplace.jsp" class="action-card ac-market">
      <div class="top-accent"></div>
      <div class="ac-icon">🥬</div>
      <h3>Browse Marketplace</h3>
      <p>Discover fresh produce listed directly by local farmers.</p>
      <span class="cta">Shop Now <i class="bi bi-arrow-right"></i></span>
    </a>
    <a href="cart.jsp" class="action-card ac-cart">
      <div class="top-accent"></div>
      <div class="ac-icon">🛒</div>
      <h3>View Cart</h3>
      <p>You have <strong><%= cartCount %></strong> item(s) waiting to be checked out.</p>
      <span class="cta">Open Cart <i class="bi bi-arrow-right"></i></span>
    </a>
    <a href="buyer_orders.jsp" class="action-card ac-orders">
      <div class="top-accent"></div>
      <div class="ac-icon">📬</div>
      <h3>My Orders</h3>
      <p>Track and review all your past and current orders.</p>
      <span class="cta">View Orders <i class="bi bi-arrow-right"></i></span>
    </a>
  </div>

  <div class="info-row">
    <div class="info-card">
      <h4>Account Summary</h4>
      <div class="info-row-item"><span class="k">Name</span><span class="v"><%= buyerUser.getName() %></span></div>
      <div class="info-row-item"><span class="k">Email</span><span class="v" style="font-size:.8rem"><%= buyerUser.getEmail() %></span></div>
      <div class="info-row-item"><span class="k">Role</span><span class="v" style="color:var(--primary)">Buyer</span></div>
      <div class="info-row-item"><span class="k">Phone</span><span class="v"><%= buyerUser.getPhone() != null && !buyerUser.getPhone().isBlank() ? buyerUser.getPhone() : "—" %></span></div>
    </div>
    <div class="info-card">
      <h4>Shopping Summary</h4>
      <div class="info-row-item"><span class="k">Cart Items</span><span class="v" style="color:var(--primary)"><%= cartCount %></span></div>
      <div class="info-row-item"><span class="k">Total Orders</span><span class="v" style="color:var(--accent)"><%= orderCount %></span></div>
      <div class="info-row-item"><span class="k">Total Spent</span><span class="v" style="color:var(--warn)">₹<%= String.format("%,.2f", totalSpent) %></span></div>
      <div class="info-row-item"><span class="k">Last Ordered</span><span class="v" style="font-size:.82rem"><%= lastProduct %></span></div>
    </div>
  </div>
</main>
</body>
</html>
