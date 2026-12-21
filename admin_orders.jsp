<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.farmfresh.util.DBConnection, com.farmfresh.model.User" %>
<%
    User adminUser = (User) session.getAttribute("user");
    if (adminUser == null || !adminUser.hasRole("admin")) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "orders");
    boolean updated   = "true".equals(request.getParameter("updated"));
    boolean cancelled = "true".equals(request.getParameter("cancelled"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Manage Orders – Admin</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
  <style>
    body { background:#0f0f13; color:#f1f0ee; font-family:'DM Sans',sans-serif; display:flex; min-height:100vh; }
    .main { margin-left:240px; flex:1; padding:36px 32px; }
    .page-title { font-size:1.4rem; font-weight:700; margin-bottom:6px; }
    .sub { color:#8a8a9a; font-size:.88rem; margin-bottom:28px; }
    .table-card { background:#17171f; border-radius:16px; border:1px solid rgba(255,255,255,.07); overflow:hidden; }
    table thead th { background:#1f1f2e; color:#8a8a9a; font-weight:600; font-size:.75rem;
                     text-transform:uppercase; letter-spacing:.06em; padding:14px 16px; border:none; }
    table tbody td { padding:13px 16px; vertical-align:middle; font-size:.85rem;
                     border-color:rgba(255,255,255,.05); }
    table tbody tr:hover { background:#1f1f2e; }
    .total-val { color:#f97316; font-weight:700; }
    .product-name { font-size:.8rem; color:#c4c4d0; }
    .id-text { color:#8a8a9a; font-family:'DM Mono',monospace; font-size:.8rem; }
    .date-text { color:#8a8a9a; font-size:.78rem; }
    .status-badge { font-size:.7rem; font-weight:700; padding:4px 10px; border-radius:20px; }
    .status-placed    { background:rgba(59,130,246,.15); color:#60a5fa; }
    .status-confirmed { background:rgba(34,197,94,.15); color:#22c55e; }
    .status-shipped   { background:rgba(245,158,11,.15); color:#fbbf24; }
    .status-delivered { background:rgba(255,255,255,.08); color:#9ca3af; }
    .status-cancelled { background:rgba(239,68,68,.12); color:#f87171; }
    /* Status dropdown */
    .status-select { background:#1f1f2e; color:#f1f0ee; border:1px solid rgba(255,255,255,.12);
                      border-radius:8px; padding:5px 10px; font-size:.78rem; cursor:pointer;
                      font-family:'DM Sans',sans-serif; outline:none; }
    .status-select:hover { border-color:rgba(255,255,255,.25); }
    .btn-update { background:rgba(99,102,241,.2); color:#818cf8; border:none;
                   border-radius:8px; padding:6px 12px; font-size:.75rem; font-weight:700;
                   cursor:pointer; transition:.2s; }
    .btn-update:hover { background:#6366f1; color:#fff; }
    .btn-cancel { background:rgba(239,68,68,.15); color:#ef4444; border:none;
                   border-radius:8px; padding:6px 10px; font-size:.75rem; font-weight:700;
                   cursor:pointer; transition:.2s; }
    .btn-cancel:hover { background:#ef4444; color:#fff; }
    .btn-track { background:rgba(34,197,94,.1); color:#22c55e; border:none; border-radius:8px;
                  padding:6px 10px; font-size:.75rem; font-weight:700; text-decoration:none;
                  transition:.2s; }
    .btn-track:hover { background:#22c55e; color:#fff; }
    .action-cell { display:flex; gap:6px; align-items:center; flex-wrap:wrap; }
    .alert-dark { background:rgba(34,197,94,.1); border:1px solid rgba(34,197,94,.3);
                   color:#22c55e; border-radius:10px; padding:12px 16px; margin-bottom:20px; font-size:.88rem; }
    .empty-state { text-align:center; padding:60px 20px; color:#8a8a9a; }
  </style>
</head>
<body>
<jsp:include page="sidebar_admin.jsp"/>
<main class="main">
  <div class="page-title">📦 Manage Orders</div>
  <div class="sub">Update order status and track all marketplace orders</div>

  <% if (updated || cancelled) { %>
  <div class="alert-dark"><i class="bi bi-check-circle me-2"></i>
    <%= updated ? "Order status updated successfully." : "Order cancelled successfully." %>
  </div>
  <% } %>

  <div class="table-card">
    <table class="table mb-0">
      <thead><tr>
        <th>Order ID</th><th>Buyer</th><th>Products</th><th>Total</th>
        <th>Status</th><th>Date</th><th>Actions</th>
      </tr></thead>
      <tbody>
      <%
        try {
          Connection con = DBConnection.getConnection();
          ResultSet rs = con.prepareStatement(
            "SELECT o.order_id, o.buyer_id, u.name AS buyer_name, o.total_amount, o.status, o.order_date " +
            "FROM orders o JOIN users u ON o.buyer_id = u.user_id ORDER BY o.order_id DESC"
          ).executeQuery();
          PreparedStatement ips = con.prepareStatement(
            "SELECT p.product_name, oi.quantity FROM order_items oi " +
            "JOIN products p ON oi.product_id = p.product_id WHERE oi.order_id = ?");
          boolean any = false;
          while (rs.next()) {
            any = true;
            int oid = rs.getInt("order_id");
            String status = rs.getString("status");
            String sc = "status-"+(status!=null?status.toLowerCase():"placed");
            ips.setInt(1, oid); ResultSet ir = ips.executeQuery();
            StringBuilder sb = new StringBuilder();
            while (ir.next()) { if (sb.length()>0) sb.append(", ");
              sb.append(ir.getString("product_name")).append(" ×").append(ir.getInt("quantity")); }
            if (sb.length()==0) sb.append("—");
            String curStatus = status != null ? status.toLowerCase() : "placed";
      %>
        <tr>
          <td class="id-text">#<%= oid %></td>
          <td style="font-weight:600;font-size:.83rem"><%= rs.getString("buyer_name") %></td>
          <td class="product-name"><%= sb %></td>
          <td class="total-val">₹<%= String.format("%.2f",rs.getDouble("total_amount")) %></td>
          <td><span class="status-badge <%= sc %>"><%= curStatus %></span></td>
          <td class="date-text"><%= rs.getString("order_date")!=null?rs.getString("order_date"):"—" %></td>
          <td>
            <div class="action-cell">
              <form method="get" action="updateOrder" style="display:flex;gap:4px;align-items:center">
                <input type="hidden" name="id" value="<%= oid %>">
                <select name="status" class="status-select">
                  <option value="placed"    <%= "placed".equals(curStatus)?"selected":"" %>>Placed</option>
                  <option value="confirmed" <%= "confirmed".equals(curStatus)?"selected":"" %>>Confirmed</option>
                  <option value="shipped"   <%= "shipped".equals(curStatus)?"selected":"" %>>Shipped</option>
                  <option value="delivered" <%= "delivered".equals(curStatus)?"selected":"" %>>Delivered</option>
                  <option value="cancelled" <%= "cancelled".equals(curStatus)?"selected":"" %>>Cancelled</option>
                </select>
                <button type="submit" class="btn-update"><i class="bi bi-check2"></i></button>
              </form>
              <a href="track_order.jsp?id=<%= oid %>" class="btn-track"><i class="bi bi-geo-alt"></i></a>
              <button class="btn-cancel"
                onclick="if(confirm('Cancel order #<%= oid %>?')) location.href='cancelOrder?id=<%= oid %>'">
                <i class="bi bi-x-circle"></i>
              </button>
            </div>
          </td>
        </tr>
      <% } if (!any) { %>
        <tr><td colspan="7"><div class="empty-state">No orders found.</div></td></tr>
      <% } } catch (Exception e) {
          out.println("<tr><td colspan='7' class='text-danger p-3'>Error: "+e.getMessage()+"</td></tr>");
         } %>
      </tbody>
    </table>
  </div>
</main>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body></html>
