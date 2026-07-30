<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.farmfresh.util.DBConnection, com.farmfresh.model.User" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !user.hasRole("farmer")) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "orders");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Orders – FarmFresh Farmer</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
  <style>
    body { background:#fafaf7; font-family:'Outfit',sans-serif; display:flex; min-height:100vh; }
    .main { margin-left:220px; flex:1; padding:36px 32px; }
    .page-title { font-size:1.4rem; font-weight:800; margin-bottom:6px; }
    .sub { color:#737373; font-size:.88rem; margin-bottom:28px; }
    .table-card { background:#fff; border-radius:16px; border:1.5px solid #e8e8e4; overflow:hidden; }
    table thead th { background:#052e16; color:#fff; font-weight:600; font-size:.82rem; padding:14px 16px; border:none; }
    table tbody td { padding:13px 16px; vertical-align:middle; font-size:.88rem; border-color:#f0f0ec; }
    table tbody tr:hover { background:#f9faf8; }
    .total-val { color:#d97706; font-weight:700; }
    .product-name { font-weight:600; }
    .qty-badge { background:#f0fdf4; color:#16a34a; font-weight:700; font-size:.75rem; padding:4px 10px; border-radius:20px; }
    .status-badge { font-size:.72rem; font-weight:700; padding:4px 10px; border-radius:20px; }
    .status-placed    { background:#dbeafe; color:#1d4ed8; }
    .status-confirmed { background:#dcfce7; color:#15803d; }
    .status-shipped   { background:#fef3c7; color:#92400e; }
    .status-delivered { background:#f3f4f6; color:#374151; }
    .date-text { color:#a3a3a3; font-size:.8rem; }
    .empty-state { text-align:center; padding:60px 20px; color:#a3a3a3; }
    .empty-state i { font-size:3rem; display:block; margin-bottom:12px; }
  </style>
</head>
<body>
<jsp:include page="sidebar_farmer.jsp"/>
<main class="main">
  <div class="page-title">📦 Incoming Orders</div>
  <div class="sub">Orders placed by buyers for your products</div>

  <div class="table-card">
    <table class="table mb-0">
      <thead><tr>
        <th>Order ID</th><th>Product</th><th>Qty</th><th>Item Total</th><th>Status</th><th>Date</th>
      </tr></thead>
      <tbody>
      <%
        /*
          Schema:
            orders      : order_id, buyer_id, total_amount, status, order_date
            order_items : order_item_id, order_id, product_id, quantity, price
            products    : product_id, farmer_id, ...
        */
        boolean hasOrders = false;
        try {
          Connection con = DBConnection.getConnection();
          PreparedStatement ps = con.prepareStatement(
            "SELECT o.order_id, p.product_name, oi.quantity, oi.price, " +
            "o.status, o.order_date " +
            "FROM order_items oi " +
            "JOIN orders o ON oi.order_id = o.order_id " +
            "JOIN products p ON oi.product_id = p.product_id " +
            "WHERE p.farmer_id = ? " +
            "ORDER BY o.order_id DESC");
          ps.setInt(1, user.getUserId());
          ResultSet rs = ps.executeQuery();

          while (rs.next()) {
            hasOrders = true;
            String status = rs.getString("status");
            String statusClass = "status-" + (status != null ? status.toLowerCase() : "placed");
            double itemTotal = rs.getDouble("price") * rs.getInt("quantity");
      %>
        <tr>
          <td style="color:#a3a3a3">#<%= rs.getInt("order_id") %></td>
          <td class="product-name"><%= rs.getString("product_name") %></td>
          <td><span class="qty-badge"><%= rs.getInt("quantity") %> units</span></td>
          <td class="total-val">₹<%= String.format("%.2f", itemTotal) %></td>
          <td><span class="status-badge <%= statusClass %>"><%= status != null ? status : "placed" %></span></td>
          <td class="date-text"><%= rs.getString("order_date") != null ? rs.getString("order_date") : "—" %></td>
        </tr>
      <% } } catch (Exception e) {
          out.println("<tr><td colspan='6' class='text-danger p-3'>Error: " + e.getMessage() + "</td></tr>");
         } %>
      <% if (!hasOrders) { %>
        <tr><td colspan="6">
          <div class="empty-state"><i class="bi bi-inbox"></i>No orders received yet.</div>
        </td></tr>
      <% } %>
      </tbody>
    </table>
  </div>
</main>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body></html>
