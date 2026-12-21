<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.farmfresh.model.User" %>
<%
    User _u = (User) session.getAttribute("user");
    String _activePage = request.getAttribute("activePage") != null ? (String)request.getAttribute("activePage") : "";
%>
<style>
  :root { --bg-s:#17171f; --border-as:rgba(255,255,255,.07); --accent-a:#f97316; }
  .sidebar {
    width:240px; background:#17171f; position:fixed;
    inset:0 auto 0 0; display:flex; flex-direction:column; z-index:200;
    font-family:'DM Sans',sans-serif;
  }
  .sidebar-logo { padding:24px 20px 20px; border-bottom:1px solid var(--border-as); }
  .logo-badge { width:40px; height:40px; background:var(--accent-a); border-radius:10px;
                 display:flex; align-items:center; justify-content:center; font-size:1.2rem; margin-bottom:10px; }
  .sidebar-logo h2 { font-size:1rem; font-weight:700; color:#f1f0ee; }
  .sidebar-logo span { font-size:.75rem; color:#8a8a9a; }
  .sidebar-nav { padding:16px 12px; flex:1; }
  .nav-label-a { font-size:.65rem; font-weight:600; color:#8a8a9a; text-transform:uppercase;
                  letter-spacing:.1em; padding:8px 8px 4px; }
  .nav-link-a {
    display:flex; align-items:center; gap:10px; padding:10px 12px; border-radius:10px;
    color:#8a8a9a; text-decoration:none; font-size:.875rem; font-weight:500;
    transition:all .2s; margin-bottom:2px;
  }
  .nav-link-a i { font-size:1rem; width:20px; text-align:center; }
  .nav-link-a:hover { background:#1f1f2e; color:#f1f0ee; }
  .nav-link-a.active { background:#1f1f2e; color:var(--accent-a); }
  .sidebar-footer-a { padding:16px 12px; border-top:1px solid var(--border-as); }
  .user-pill-a { display:flex; align-items:center; gap:10px; padding:10px 12px;
                  background:#1f1f2e; border-radius:10px; margin-bottom:8px; }
  .avatar-a { width:32px; height:32px; border-radius:8px; background:var(--accent-a);
               display:flex; align-items:center; justify-content:center;
               font-weight:700; color:#fff; font-size:.85rem; flex-shrink:0; }
  .admin-name { font-size:.8rem; font-weight:600; color:#f1f0ee; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .admin-role { font-size:.68rem; color:var(--accent-a); }
  .logout-a { display:flex; align-items:center; gap:8px; padding:9px 12px; border-radius:10px;
               color:#ef4444; text-decoration:none; font-size:.875rem; font-weight:500; transition:.2s; }
  .logout-a:hover { background:rgba(239,68,68,.1); }
</style>
<link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">

<aside class="sidebar">
  <div class="sidebar-logo">
    <div class="logo-badge">⚙</div>
    <h2>FarmFresh</h2>
    <span>Admin Panel</span>
  </div>
  <nav class="sidebar-nav">
    <div class="nav-label-a">Main</div>
    <a href="admin_dashboard.jsp"  class="nav-link-a <%= "dashboard".equals(_activePage) ? "active" : "" %>"><i class="bi bi-grid-1x2"></i> Dashboard</a>
    <div class="nav-label-a" style="margin-top:8px">Manage</div>
    <a href="admin_users.jsp"    class="nav-link-a <%= "users".equals(_activePage) ? "active" : "" %>"><i class="bi bi-people"></i> Users</a>
    <a href="admin_products.jsp" class="nav-link-a <%= "products".equals(_activePage) ? "active" : "" %>"><i class="bi bi-box-seam"></i> Products</a>
    <a href="admin_orders.jsp"   class="nav-link-a <%= "orders".equals(_activePage) ? "active" : "" %>"><i class="bi bi-bag-check"></i> Orders</a>
    <div class="nav-label-a" style="margin-top:8px">Insights</div>
    <a href="admin_analytics.jsp" class="nav-link-a <%= "analytics".equals(_activePage) ? "active" : "" %>"><i class="bi bi-bar-chart-line"></i> Analytics</a>
  </nav>
  <div class="sidebar-footer-a">
    <div class="user-pill-a">
      <div class="avatar-a"><%= _u != null ? _u.getName().charAt(0) : "A" %></div>
      <div>
        <div class="admin-name"><%= _u != null ? _u.getName() : "Admin" %></div>
        <div class="admin-role">Administrator</div>
      </div>
    </div>
    <form method="post" action="logout" style="margin:0">
      <button type="submit" class="logout-a" style="border:0;width:100%;background:none;text-align:left"><i class="bi bi-box-arrow-left"></i> Sign Out</button>
    </form>
  </div>
</aside>
