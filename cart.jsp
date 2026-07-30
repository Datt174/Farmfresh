<%@page import="java.sql.*"%>
<%@page import="com.farmfresh.util.DBConnection"%>
<%@page import="com.farmfresh.model.User"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    User cartUser = (User) session.getAttribute("user");
    if (cartUser == null) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "cart");
    boolean ordered    = "true".equals(request.getParameter("ordered"));
    boolean emptyError = "empty".equals(request.getParameter("error"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Cart – FarmFresh</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
  <style>
    body { background:#f0fdf4; font-family:'Nunito',sans-serif; display:flex; min-height:100vh; }
    .main { margin-left:230px; flex:1; padding:36px 32px; }
    .page-title { font-size:1.4rem; font-weight:800; margin-bottom:6px; }
    .sub { color:#6b7280; font-size:.88rem; margin-bottom:28px; }
    .table-card { background:#fff; border-radius:16px; border:1.5px solid #e5e7eb; overflow:hidden; }
    table thead th { background:#052e16; color:#fff; font-weight:700; font-size:.82rem; padding:14px 18px; border:none; }
    table tbody td { padding:14px 18px; vertical-align:middle; font-size:.88rem; border-color:#f3f4f6; }
    table tbody tr:hover { background:#f9fafb; }
    .product-name { font-weight:700; color:#111827; }
    .total-val { color:#d97706; font-weight:800; }
    .qty-pill { background:#dcfce7; color:#15803d; font-weight:700; font-size:.75rem; padding:4px 10px; border-radius:20px; }
    .btn-remove { background:#fee2e2; color:#dc2626; border:none; border-radius:8px;
                   padding:6px 12px; font-size:.78rem; font-weight:700; cursor:pointer; transition:.2s; }
    .btn-remove:hover { background:#dc2626; color:#fff; }
    .grand-row td { background:#f9fafb; font-size:1rem; padding:16px 18px; }
    .btn-order { background:#16a34a; color:#fff; border:none; border-radius:12px;
                  padding:13px 32px; font-size:.95rem; font-weight:800; cursor:pointer;
                  font-family:'Nunito',sans-serif; transition:.2s; text-decoration:none;
                  display:inline-flex; align-items:center; gap:8px; }
    .btn-order:hover { background:#15803d; color:#fff; transform:translateY(-2px); box-shadow:0 8px 20px rgba(22,163,74,.25); }
    .btn-continue { background:#fff; color:#374151; border:1.5px solid #e5e7eb; border-radius:12px;
                     padding:12px 24px; font-size:.88rem; font-weight:700; text-decoration:none;
                     display:inline-flex; align-items:center; gap:8px; transition:.2s; }
    .btn-continue:hover { border-color:#16a34a; color:#16a34a; }
    .alert-success-bar { background:#dcfce7; border:1.5px solid #bbf7d0; border-radius:12px;
                          padding:12px 18px; margin-bottom:20px; color:#15803d; font-weight:700; font-size:.88rem; }
    .alert-warn-bar { background:#fef3c7; border:1.5px solid #fcd34d; border-radius:12px;
                       padding:12px 18px; margin-bottom:20px; color:#92400e; font-weight:700; font-size:.88rem; }
    .empty-state { text-align:center; padding:70px 20px; color:#9ca3af; }
    .empty-state i { font-size:3rem; display:block; margin-bottom:12px; }
  </style>
</head>
<body>
<jsp:include page="sidebar_buyer.jsp"/>
<main class="main">
  <div class="page-title">🛒 Your Cart</div>
  <div class="sub">Review your items before placing an order</div>

  <% if (ordered) { %>
  <div class="alert-success-bar">
    <i class="bi bi-check-circle-fill me-2"></i>Order placed successfully!
    <a href="buyer_orders.jsp" style="color:#15803d">View your orders →</a>
  </div>
  <% } %>
  <% if (emptyError) { %>
  <div class="alert-warn-bar">
    <i class="bi bi-exclamation-triangle me-2"></i>Your cart is empty.
    <a href="marketplace.jsp" style="color:#92400e">Browse products →</a>
  </div>
  <% } %>

  <%
    /*
      Schema:
        cart       : cart_id, buyer_id, created_at, product_id, quantity, total_price
        cart_items : cart_item_id, cart_id, product_id, quantity
      
      We join cart → cart_items → products to get all line items for this buyer.
    */
    Connection con = DBConnection.getConnection();

    // Get the buyer's active cart_id first
    PreparedStatement cartStmt = con.prepareStatement(
      "SELECT cart_id FROM cart WHERE buyer_id = ? ORDER BY cart_id DESC LIMIT 1");
    cartStmt.setInt(1, cartUser.getUserId());
    ResultSet cartRs = cartStmt.executeQuery();

    int cartId = -1;
    if (cartRs.next()) cartId = cartRs.getInt("cart_id");

    double grandTotal = 0;
    boolean hasItems  = false;
    ResultSet rs = null;

    if (cartId > 0) {
      PreparedStatement ps = con.prepareStatement(
        "SELECT ci.cart_item_id, p.product_name, p.price, ci.quantity, p.product_id " +
        "FROM cart_items ci " +
        "JOIN products p ON ci.product_id = p.product_id " +
        "WHERE ci.cart_id = ? " +
        "ORDER BY p.product_name");
      ps.setInt(1, cartId);
      rs = ps.executeQuery();
    }
  %>

  <div class="table-card">
    <table class="table mb-0">
      <thead><tr>
        <th>Product</th><th>Unit Price</th><th>Qty</th><th>Subtotal</th><th>Remove</th>
      </tr></thead>
      <tbody>
      <%
        if (rs != null) {
          while (rs.next()) {
            hasItems = true;
            double price    = rs.getDouble("price");
            int    qty      = rs.getInt("quantity");
            double subtotal = price * qty;
            grandTotal     += subtotal;
      %>
        <tr>
          <td class="product-name"><%= rs.getString("product_name") %></td>
          <td style="color:#6b7280">₹<%= String.format("%.2f", price) %></td>
          <td><span class="qty-pill"><%= qty %></span></td>
          <td class="total-val">₹<%= String.format("%.2f", subtotal) %></td>
          <td>
            <button class="btn-remove"
              onclick="if(confirm('Remove this item?')) location.href='removeFromCart?id=<%= rs.getInt("cart_item_id") %>'">
              <i class="bi bi-trash"></i>
            </button>
          </td>
        </tr>
      <%  }
        } %>

      <% if (!hasItems) { %>
        <tr><td colspan="5">
          <div class="empty-state">
            <i class="bi bi-cart-x"></i>
            Your cart is empty. <a href="marketplace.jsp" style="color:#16a34a;font-weight:700">Start shopping →</a>
          </div>
        </td></tr>
      <% } else { %>
        <tr class="grand-row">
          <td colspan="3" style="font-weight:800;color:#111827">Grand Total</td>
          <td style="font-weight:800;font-size:1.1rem;color:#16a34a">₹<%= String.format("%.2f", grandTotal) %></td>
          <td></td>
        </tr>
      <% } %>
      </tbody>
    </table>
  </div>

  <% if (hasItems) { %>
  <div class="d-flex justify-content-between align-items-center mt-4">
    <a href="marketplace.jsp" class="btn-continue">
      <i class="bi bi-arrow-left"></i> Continue Shopping
    </a>
    <a href="placeOrder" class="btn-order"
       onclick="return confirm('Place order for ₹<%= String.format("%.2f", grandTotal) %>?')">
      <i class="bi bi-bag-check"></i> Place Order
    </a>
  </div>
  <% } %>
</main>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
