<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.farmfresh.model.User, java.sql.*, com.farmfresh.util.DBConnection" %>
<%
    User _u = (User) session.getAttribute("user");
    String _activePage = request.getAttribute("activePage") != null ? (String)request.getAttribute("activePage") : "";
    int _cartCount = 0;
    if (_u != null) {
        try {
            PreparedStatement _ps = DBConnection.getConnection().prepareStatement("SELECT COUNT(*) FROM cart_items ci JOIN cart c ON ci.cart_id=c.cart_id WHERE c.buyer_id=?");
            _ps.setInt(1, _u.getUserId());
            ResultSet _rs = _ps.executeQuery();
            if (_rs.next()) _cartCount = _rs.getInt(1);
        } catch (Exception _e) {}
    }
%>
<style>
  :root { --sb:#052e16; --green:#16a34a; --green-mid:#22c55e; --border-s:rgba(255,255,255,.07); }
  .sidebar {
    width:230px; background:var(--sb); position:fixed;
    inset:0 auto 0 0; display:flex; flex-direction:column; z-index:200;
    font-family:'Nunito',sans-serif;
  }
  .sidebar-logo { padding:28px 20px 20px; border-bottom:1px solid var(--border-s); }
  .logo-row { display:flex; align-items:center; gap:10px; text-decoration:none; }
  .logo-icon { font-size:1.8rem; }
  .logo-text h2 { font-size:1.1rem; font-weight:800; color:#fff; }
  .logo-text span { font-size:.7rem; color:rgba(255,255,255,.4); text-transform:uppercase; letter-spacing:.08em; }
  .sidebar-nav { padding:20px 12px; flex:1; }
  .nav-section { font-size:.65rem; font-weight:700; text-transform:uppercase;
                  letter-spacing:.1em; color:rgba(255,255,255,.3); padding:0 10px 6px; margin-top:12px; }
  .nav-link2 {
    display:flex; align-items:center; gap:10px; padding:10px 14px; border-radius:12px;
    color:rgba(255,255,255,.55); text-decoration:none; font-size:.88rem; font-weight:600;
    transition:all .2s; margin-bottom:2px;
  }
  .nav-link2 i { width:18px; text-align:center; font-size:.95rem; }
  .nav-link2:hover { background:rgba(255,255,255,.07); color:#fff; }
  .nav-link2.active { background:var(--green); color:#fff; }
  .cart-badge { margin-left:auto; background:var(--green-mid); color:#fff; font-size:.65rem;
                font-weight:800; padding:2px 7px; border-radius:20px; }
  .sidebar-footer { padding:16px 12px; border-top:1px solid var(--border-s); }
  .user-pill { display:flex; align-items:center; gap:10px; padding:10px 12px;
               background:rgba(255,255,255,.07); border-radius:12px; margin-bottom:8px; }
  .avatar { width:34px; height:34px; border-radius:9px; background:var(--green-mid);
             display:flex; align-items:center; justify-content:center;
             font-weight:800; color:#fff; font-size:.9rem; flex-shrink:0; }
  .user-name { font-size:.8rem; font-weight:700; color:#fff; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
  .user-role-b { font-size:.68rem; color:var(--green-mid); }
  .logout-link2 { display:flex; align-items:center; gap:8px; color:rgba(255,255,255,.45);
                  text-decoration:none; font-size:.83rem; font-weight:600;
                  padding:8px 12px; border-radius:10px; transition:.2s; }
  .logout-link2:hover { background:rgba(239,68,68,.07); color:#ef4444; }
</style>
<link href="https://fonts.googleapis.com/css2?family=Nunito:wght@400;600;700;800&display=swap" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">

<aside class="sidebar">
  <div class="sidebar-logo">
    <a href="buyer_dashboard.jsp" class="logo-row">
      <div class="logo-icon">🌾</div>
      <div class="logo-text"><h2>FarmFresh</h2><span>Buyer Portal</span></div>
    </a>
  </div>
  <nav class="sidebar-nav">
    <div class="nav-section">Menu</div>
    <a href="buyer_dashboard.jsp"  class="nav-link2 <%= "dashboard".equals(_activePage) ? "active" : "" %>"><i class="bi bi-grid-1x2"></i> Dashboard</a>
    <a href="marketplace.jsp"      class="nav-link2 <%= "marketplace".equals(_activePage) ? "active" : "" %>"><i class="bi bi-shop"></i> Marketplace</a>
    <a href="cart.jsp"             class="nav-link2 <%= "cart".equals(_activePage) ? "active" : "" %>">
      <i class="bi bi-cart3"></i> My Cart
      <% if (_cartCount > 0) { %><span class="cart-badge"><%= _cartCount %></span><% } %>
    </a>
    <a href="buyer_orders.jsp"     class="nav-link2 <%= "orders".equals(_activePage) ? "active" : "" %>"><i class="bi bi-bag-check"></i> My Orders</a>
  </nav>
  <div class="sidebar-footer">
    <div class="user-pill">
      <div class="avatar"><%= _u != null ? _u.getName().charAt(0) : "B" %></div>
      <div>
        <div class="user-name"><%= _u != null ? _u.getName() : "" %></div>
        <div class="user-role-b">Buyer</div>
      </div>
    </div>
    <form method="post" action="logout" style="margin:0">
      <button type="submit" class="logout-link2" style="border:0;width:100%;background:none;text-align:left"><i class="bi bi-box-arrow-left"></i> Sign Out</button>
    </form>
  </div>
</aside>
