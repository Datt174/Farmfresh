<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.farmfresh.util.DBConnection, com.farmfresh.model.User" %>
<%
    User adminUser = (User) session.getAttribute("user");
    if (adminUser == null || !adminUser.hasRole("admin")) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "products");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Manage Products – Admin</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <style>
    body { background:#0f0f13; color:#f1f0ee; font-family:'DM Sans',sans-serif; display:flex; min-height:100vh; }
    .main { margin-left:240px; flex:1; padding:36px 32px; }
    .page-title { font-size:1.4rem; font-weight:700; margin-bottom:6px; }
    .sub { color:#8a8a9a; font-size:.88rem; margin-bottom:28px; }
    .table-card { background:#17171f; border-radius:16px; border:1px solid rgba(255,255,255,.07); overflow:hidden; }
    table thead th { background:#1f1f2e; color:#8a8a9a; font-weight:600; font-size:.78rem;
                     text-transform:uppercase; letter-spacing:.06em; padding:14px 16px; border:none; }
    table tbody td { padding:13px 16px; vertical-align:middle; font-size:.88rem;
                     border-color:rgba(255,255,255,.05); color:#f1f0ee; }
    table tbody tr:hover { background:#1f1f2e; }
    .cat-badge { background:rgba(34,197,94,.15); color:#22c55e; font-size:.72rem;
                  font-weight:700; padding:4px 10px; border-radius:20px; }
    .price-val { color:#f97316; font-weight:700; }
    .stock-ok  { background:rgba(34,197,94,.15); color:#22c55e; }
    .stock-low { background:rgba(245,158,11,.15); color:#fbbf24; }
    .stock-out { background:rgba(239,68,68,.15); color:#ef4444; }
    .stock-pill { font-size:.72rem; font-weight:700; padding:4px 10px; border-radius:20px; }
    .btn-del { background:rgba(239,68,68,.15); color:#ef4444; border:none; border-radius:8px;
                padding:6px 12px; font-size:.78rem; font-weight:700; cursor:pointer; transition:.2s; }
    .btn-del:hover { background:#ef4444; color:#fff; }
    .id-text { color:#8a8a9a; font-family:'DM Mono',monospace; font-size:.8rem; }
    .empty-state { text-align:center; padding:60px 20px; color:#8a8a9a; }
  </style>
</head>
<body>
<jsp:include page="sidebar_admin.jsp"/>
<main class="main">
  <div class="page-title">🥦 Manage Products</div>
  <div class="sub">All products listed on the marketplace</div>

  <div class="table-card">
    <table class="table mb-0">
      <thead><tr><th>ID</th><th>Product</th><th>Category</th><th>Price</th><th>Stock</th><th>Farmer ID</th><th>Action</th></tr></thead>
      <tbody>
      <%
        try {
          Connection con = DBConnection.getConnection();
          ResultSet rs = con.prepareStatement("SELECT * FROM products ORDER BY product_name").executeQuery();
          boolean any = false;
          while (rs.next()) { any = true;
            int stock = rs.getInt("stock");
            String sc = stock == 0 ? "stock-out" : stock <= 5 ? "stock-low" : "stock-ok";
      %>
        <tr>
          <td class="id-text">#<%= rs.getInt("product_id") %></td>
          <td style="font-weight:600"><%= rs.getString("product_name") %></td>
          <td><span class="cat-badge"><%= rs.getString("category") %></span></td>
          <td class="price-val">₹<%= String.format("%.2f", rs.getDouble("price")) %></td>
          <td><span class="stock-pill <%= sc %>"><%= stock %></span></td>
          <td style="color:#8a8a9a">#<%= rs.getInt("farmer_id") %></td>
          <td>
            <form method="post" action="deleteProduct" style="display:inline"
                  onsubmit="return confirm('Delete this product?')">
              <input type="hidden" name="id" value="<%= rs.getInt("product_id") %>">
              <button type="submit" class="btn-del">
                <i class="bi bi-trash"></i> Delete
              </button>
            </form>
          </td>
        </tr>
      <% } if (!any) { %><tr><td colspan="7"><div class="empty-state">No products found.</div></td></tr><% } }
         catch (Exception e) { out.println("<tr><td colspan='7' class='text-danger p-3'>Error: " + e.getMessage() + "</td></tr>"); } %>
      </tbody>
    </table>
  </div>
</main>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body></html>
