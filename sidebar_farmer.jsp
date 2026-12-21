<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.farmfresh.model.User" %>
<%
    User _u = (User) session.getAttribute("user");
    String _activePage = request.getAttribute("activePage") != null ? (String)request.getAttribute("activePage") : "";
%>
<style>
  :root {
    --sidebar-bg:#052e16; --green:#16a34a; --green-mid:#22c55e;
    --muted-link:rgba(255,255,255,.55); --border-side:rgba(255,255,255,.07);
  }
  .sidebar {
    width:220px; background:var(--sidebar-bg); position:fixed;
    inset:0 auto 0 0; display:flex; flex-direction:column; z-index:200;
    font-family:'Outfit',sans-serif;
  }
  .sidebar-top { padding:24px 18px 18px; border-bottom:1px solid var(--border-side); }
  .brand { display:flex; align-items:center; gap:10px; text-decoration:none; }
  .brand-icon { width:38px; height:38px; background:var(--green); border-radius:10px;
                 display:flex; align-items:center; justify-content:center; font-size:1.2rem; flex-shrink:0; }
  .brand-name { font-size:1rem; font-weight:800; color:#fff; }
  .brand-sub  { font-size:.65rem; color:rgba(255,255,255,.35); text-transform:uppercase; letter-spacing:.07em; }
  .nav { padding:18px 10px; flex:1; }
  .nav-group-label { font-size:.62rem; font-weight:700; text-transform:uppercase;
                      letter-spacing:.1em; color:rgba(255,255,255,.3); padding:6px 10px 4px; margin-top:8px; }
  .nav-item {
    display:flex; align-items:center; gap:10px; padding:10px 12px; border-radius:10px;
    color:var(--muted-link); text-decoration:none; font-size:.87rem; font-weight:600;
    margin-bottom:2px; transition:all .18s;
  }
  .nav-item i { width:18px; font-size:.9rem; text-align:center; }
  .nav-item:hover { color:#fff; background:rgba(255,255,255,.07); }
  .nav-item.active { color:#fff; background:var(--green); }
  .sidebar-bottom { padding:14px 10px; border-top:1px solid var(--border-side); }
  .farmer-chip { display:flex; align-items:center; gap:10px; padding:10px 12px;
                  background:rgba(255,255,255,.07); border-radius:10px; margin-bottom:8px; }
  .chip-avatar { width:32px; height:32px; border-radius:8px; background:var(--green-mid);
                  display:flex; align-items:center; justify-content:center;
                  font-weight:800; color:#fff; font-size:.85rem; flex-shrink:0; }
  .chip-name { font-size:.8rem; font-weight:700; color:#fff; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .chip-role { font-size:.66rem; color:var(--green-mid); }
  .signout { display:flex; align-items:center; gap:8px; padding:8px 12px; border-radius:10px;
              color:rgba(255,255,255,.4); text-decoration:none; font-size:.83rem; font-weight:600; transition:.2s; }
  .signout:hover { background:rgba(239,68,68,.12); color:#fca5a5; }
</style>
<link href="https://fonts.googleapis.com/css2?family=Outfit:wght@400;600;700;800&display=swap" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">

<aside class="sidebar">
  <div class="sidebar-top">
    <a href="farmer_dashboard.jsp" class="brand">
      <div class="brand-icon">🌾</div>
      <div><div class="brand-name">FarmFresh</div><div class="brand-sub">Farmer Portal</div></div>
    </a>
  </div>
  <nav class="nav">
    <div class="nav-group-label">Overview</div>
    <a href="farmer_dashboard.jsp" class="nav-item <%= "dashboard".equals(_activePage) ? "active" : "" %>"><i class="bi bi-grid-1x2"></i> Dashboard</a>
    <div class="nav-group-label">Products</div>
    <a href="add_product.jsp"  class="nav-item <%= "add_product".equals(_activePage) ? "active" : "" %>"><i class="bi bi-plus-circle"></i> Add Product</a>
    <a href="my_products.jsp"  class="nav-item <%= "my_products".equals(_activePage) ? "active" : "" %>"><i class="bi bi-box-seam"></i> My Products</a>
    <div class="nav-group-label">Sales</div>
    <a href="farmer_orders.jsp" class="nav-item <%= "orders".equals(_activePage) ? "active" : "" %>"><i class="bi bi-bag-check"></i> Orders</a>
  </nav>
  <div class="sidebar-bottom">
    <div class="farmer-chip">
      <div class="chip-avatar"><%= _u != null ? _u.getName().charAt(0) : "F" %></div>
      <div>
        <div class="chip-name"><%= _u != null ? _u.getName() : "" %></div>
        <div class="chip-role">Farmer</div>
      </div>
    </div>
    <form method="post" action="logout" style="margin:0">
      <button type="submit" class="signout" style="border:0;width:100%;background:none;text-align:left"><i class="bi bi-box-arrow-left"></i> Sign Out</button>
    </form>
  </div>
</aside>
