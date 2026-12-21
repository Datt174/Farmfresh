<%@page import="com.farmfresh.model.User"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    User navUser = (User) session.getAttribute("user");
    String role  = (navUser != null) ? navUser.getRole() : "";
%>
<nav class="navbar navbar-expand-lg navbar-dark bg-success shadow-sm">
  <div class="container">
    <a class="navbar-brand fw-bold fs-5" href="index.jsp">🌾 FarmFresh</a>
    <button class="navbar-toggler" type="button"
            data-bs-toggle="collapse" data-bs-target="#mainNav">
      <span class="navbar-toggler-icon"></span>
    </button>
    <div class="collapse navbar-collapse" id="mainNav">
      <ul class="navbar-nav ms-auto mb-2 mb-lg-0 align-items-lg-center gap-1">

        <% if ("farmer".equals(role)) { %>
        <li class="nav-item"><a class="nav-link" href="farmer_dashboard.jsp">Dashboard</a></li>
        <li class="nav-item"><a class="nav-link" href="add_product.jsp">Add Product</a></li>
        <li class="nav-item"><a class="nav-link" href="my_products.jsp">My Products</a></li>
        <li class="nav-item"><a class="nav-link" href="farmer_orders.jsp">Orders</a></li>

        <% } else if ("buyer".equals(role)) { %>
        <li class="nav-item"><a class="nav-link" href="buyer_dashboard.jsp">Dashboard</a></li>
        <li class="nav-item"><a class="nav-link" href="marketplace.jsp">Marketplace</a></li>
        <li class="nav-item"><a class="nav-link" href="cart.jsp"><i class="bi bi-cart3"></i> Cart</a></li>
        <li class="nav-item"><a class="nav-link" href="buyer_orders.jsp">My Orders</a></li>

        <% } else if ("admin".equals(role)) { %>
        <li class="nav-item"><a class="nav-link" href="admin_dashboard.jsp">Dashboard</a></li>
        <li class="nav-item"><a class="nav-link" href="admin_products.jsp">Products</a></li>
        <li class="nav-item"><a class="nav-link" href="admin_users.jsp">Users</a></li>
        <li class="nav-item"><a class="nav-link" href="admin_orders.jsp">Orders</a></li>
        <% } %>

      </ul>
      <% if (navUser != null) { %>
      <div class="d-flex align-items-center ms-lg-3 gap-2 mt-2 mt-lg-0">
        <span class="text-white-50 small">👤 <%= navUser.getName() %></span>
        <form method="post" action="logout" class="d-inline">
          <button type="submit" class="btn btn-light btn-sm text-danger fw-medium">Logout</button>
        </form>
      </div>
      <% } %>
    </div>
  </div>
</nav>
