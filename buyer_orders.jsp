<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.farmfresh.util.DBConnection, com.farmfresh.model.User" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !user.hasRole("buyer")) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "orders");
    boolean ordered = "true".equals(request.getParameter("ordered"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <title>My Orders – FarmFresh</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
  <link href="https://fonts.googleapis.com/css2?family=Nunito:wght@400;600;700;800&display=swap" rel="stylesheet">
  <style>
    body { background:#f0fdf4; font-family:'Nunito',sans-serif; display:flex; min-height:100vh; }
    .main { margin-left:230px; flex:1; padding:36px 32px; }
    .page-title { font-size:1.4rem; font-weight:800; margin-bottom:6px; }
    .sub { color:#6b7280; font-size:.88rem; margin-bottom:28px; }
    .table-card { background:#fff; border-radius:16px; border:1.5px solid #e5e7eb; overflow:hidden; }
    table thead th { background:#052e16; color:#fff; font-weight:700; font-size:.82rem; padding:14px 16px; border:none; }
    table tbody td { padding:14px 16px; vertical-align:middle; font-size:.88rem; border-color:#f3f4f6; }
    table tbody tr:hover { background:#f9fafb; }
    .product-name { font-weight:700; color:#111827; font-size:.82rem; }
    .total-val { color:#d97706; font-weight:700; }
    .status-badge { font-size:.72rem; font-weight:700; padding:5px 12px; border-radius:20px; }
    .status-placed    { background:#dbeafe; color:#1d4ed8; }
    .status-confirmed { background:#dcfce7; color:#15803d; }
    .status-shipped   { background:#fef3c7; color:#92400e; }
    .status-delivered { background:#f0fdf4; color:#166534; border:1px solid #bbf7d0; }
    .status-cancelled { background:#fee2e2; color:#991b1b; }
    .btn-track { background:#f0fdf4; color:#16a34a; border:1.5px solid #bbf7d0;
                  border-radius:8px; padding:6px 14px; font-size:.75rem; font-weight:700;
                  text-decoration:none; transition:.2s; white-space:nowrap; }
    .btn-track:hover { background:#16a34a; color:#fff; }
    .date-text { color:#9ca3af; font-size:.8rem; }
    .empty-state { text-align:center; padding:60px 20px; color:#9ca3af; }
    .empty-state i { font-size:3rem; display:block; margin-bottom:12px; }
    .alert-success-bar { background:#dcfce7; border:1.5px solid #bbf7d0; border-radius:12px;
                          padding:12px 18px; margin-bottom:20px; color:#15803d; font-weight:700; font-size:.88rem; }
  </style>
</head>
<body>
<jsp:include page="sidebar_buyer.jsp"/>
<main class="main">
  <div class="page-title">🧾 My Orders</div>
  <div class="sub">All orders you've placed on FarmFresh</div>

  <% if (ordered) { %>
  <div class="alert-success-bar">
    <i class="bi bi-check-circle-fill me-2"></i>Order placed successfully! Track it below.
  </div>
  <% } %>

  <div class="table-card">
    <table class="table mb-0">
      <thead><tr>
        <th>Order ID</th><th>Products</th><th>Total</th><th>Status</th><th>Date</th><th>Track</th>
      </tr></thead>
      <tbody>
      <%
        boolean hasOrders = false;
        try {
          Connection con = DBConnection.getConnection();
          PreparedStatement ps = con.prepareStatement(
            "SELECT o.order_id, o.total_amount, o.status, o.order_date " +
            "FROM orders o WHERE o.buyer_id = ? ORDER BY o.order_id DESC");
          ps.setInt(1, user.getUserId());
          ResultSet rs = ps.executeQuery();
          PreparedStatement ips = con.prepareStatement(
            "SELECT p.product_name, oi.quantity FROM order_items oi " +
            "JOIN products p ON oi.product_id = p.product_id WHERE oi.order_id = ?");
          while (rs.next()) {
            hasOrders = true;
            int oid = rs.getInt("order_id");
            String status = rs.getString("status");
            String sc = "status-" + (status != null ? status.toLowerCase() : "placed");
            ips.setInt(1, oid); ResultSet ir = ips.executeQuery();
            StringBuilder sb = new StringBuilder();
            while (ir.next()) { if (sb.length()>0) sb.append(", ");
              sb.append(ir.getString("product_name")).append(" ×").append(ir.getInt("quantity")); }
            if (sb.length()==0) sb.append("—");
      %>
        <tr>
          <td style="color:#9ca3af;font-weight:700">#<%= oid %></td>
          <td class="product-name"><%= sb %></td>
          <td class="total-val">₹<%= String.format("%.2f",rs.getDouble("total_amount")) %></td>
          <td><span class="status-badge <%= sc %>"><%= status != null ? status : "placed" %></span></td>
          <td class="date-text"><%= rs.getString("order_date") != null ? rs.getString("order_date") : "—" %></td>
          <td><a href="track_order.jsp?id=<%= oid %>" class="btn-track"><i class="bi bi-geo-alt me-1"></i>Track</a></td>
        </tr>
      <% } } catch (Exception e) { out.println("<tr><td colspan='6' class='text-danger p-3'>Error: "+e.getMessage()+"</td></tr>"); } %>
      <% if (!hasOrders) { %>
        <tr><td colspan="6"><div class="empty-state"><i class="bi bi-bag-x"></i>
          No orders yet. <a href="marketplace.jsp" style="color:#16a34a;font-weight:700">Browse marketplace →</a></div></td></tr>
      <% } %>
      </tbody>
    </table>
  </div>
</main>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body></html>
