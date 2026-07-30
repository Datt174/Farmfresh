<%@page import="java.util.List"%>
<%@page import="com.farmfresh.dao.ProductDAO"%>
<%@page import="com.farmfresh.model.Product"%>
<%@page import="com.farmfresh.model.User"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    User loggedUser = (User) session.getAttribute("user");
    if (loggedUser == null) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "marketplace");

    String keyword = request.getParameter("search");
    ProductDAO dao = new ProductDAO();
    List<Product> products = (keyword != null && !keyword.isBlank())
            ? dao.searchProducts(keyword.trim())
            : dao.getAllProducts();
    boolean addedToCart = "true".equals(request.getParameter("added"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Marketplace – FarmFresh</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
  <style>
    body { background:#f0fdf4; font-family:'Nunito',sans-serif; display:flex; min-height:100vh; }
    .main { margin-left:230px; flex:1; padding:36px 32px; }
    .page-title { font-size:1.4rem; font-weight:800; margin-bottom:4px; }
    .sub { color:#6b7280; font-size:.88rem; margin-bottom:24px; }

    /* Search bar */
    .search-wrap { display:flex; gap:10px; margin-bottom:28px; }
    .search-input { flex:1; border-radius:30px; padding:11px 20px;
                    border:1.5px solid #c8e6c9; font-family:'Nunito',sans-serif;
                    font-size:.88rem; outline:none; transition:.2s; }
    .search-input:focus { border-color:#16a34a; box-shadow:0 0 0 3px rgba(22,163,74,.12); }
    .btn-search { background:#16a34a; color:#fff; border:none; border-radius:30px;
                   padding:11px 22px; font-weight:700; font-size:.88rem; cursor:pointer; transition:.2s; }
    .btn-search:hover { background:#15803d; }
    .btn-clear  { background:#fff; color:#6b7280; border:1.5px solid #e5e7eb; border-radius:30px;
                   padding:11px 18px; font-weight:700; font-size:.88rem; text-decoration:none; transition:.2s; }
    .btn-clear:hover { border-color:#dc2626; color:#dc2626; }

    /* Product cards */
    .products-grid { display:grid; grid-template-columns:repeat(auto-fill,minmax(240px,1fr)); gap:18px; }
    .product-card { background:#fff; border:1.5px solid #e5e7eb; border-radius:18px;
                    padding:20px; display:flex; flex-direction:column; gap:10px;
                    transition:all .22s; }
    .product-card:hover { transform:translateY(-4px); box-shadow:0 10px 28px rgba(0,0,0,.08); border-color:#bbf7d0; }
    .cat-tag { display:inline-block; background:#dcfce7; color:#15803d; font-size:.7rem;
                font-weight:700; padding:3px 10px; border-radius:20px; }
    .product-name { font-size:1rem; font-weight:800; color:#111827; }
    .product-desc { font-size:.78rem; color:#9ca3af; line-height:1.4; flex:1; }
    .price-row { display:flex; justify-content:space-between; align-items:center; margin-top:4px; }
    .price { font-size:1.2rem; font-weight:800; color:#16a34a; }
    .stock-ok  { font-size:.75rem; color:#6b7280; }
    .stock-low { font-size:.75rem; color:#d97706; font-weight:700; }
    .btn-addcart { background:#16a34a; color:#fff; border:none; border-radius:11px;
                    padding:11px; font-weight:700; font-size:.85rem; width:100%;
                    cursor:pointer; transition:.2s; font-family:'Nunito',sans-serif; }
    .btn-addcart:hover { background:#15803d; transform:translateY(-1px); }
    .btn-disabled { background:#e5e7eb; color:#9ca3af; border:none; border-radius:11px;
                     padding:11px; font-weight:700; font-size:.85rem; width:100%;
                     font-family:'Nunito',sans-serif; cursor:not-allowed; }
    .empty-state { text-align:center; padding:80px 20px; color:#9ca3af; grid-column:1/-1; }
    .empty-state i { font-size:3rem; display:block; margin-bottom:12px; }

    /* Toast */
    .toast-bar { background:#16a34a; color:#fff; border-radius:12px; padding:12px 20px;
                  margin-bottom:20px; display:flex; align-items:center; gap:10px; font-weight:600; font-size:.88rem; }
  </style>
</head>
<body>
<jsp:include page="sidebar_buyer.jsp"/>

<main class="main">
  <div class="page-title"><i class="bi bi-shop text-success me-2"></i>Marketplace</div>
  <div class="sub">
    <% if (keyword != null && !keyword.isBlank()) { %>
      <strong><%= products.size() %></strong> result(s) for "<%= keyword %>"
    <% } else { %>
      <strong><%= products.size() %></strong> product(s) available
    <% } %>
  </div>

  <% if (addedToCart) { %>
  <div class="toast-bar"><i class="bi bi-check-circle-fill"></i> Item added to your cart!</div>
  <% } %>

  <!-- Search -->
  <form method="get" action="marketplace.jsp" class="search-wrap">
    <input type="text" name="search" class="search-input"
           placeholder="Search products or categories…"
           value="<%= keyword != null ? keyword : "" %>">
    <button type="submit" class="btn-search"><i class="bi bi-search"></i></button>
    <% if (keyword != null && !keyword.isBlank()) { %>
    <a href="marketplace.jsp" class="btn-clear">✕ Clear</a>
    <% } %>
  </form>

  <!-- Products Grid -->
  <div class="products-grid">
    <% if (products.isEmpty()) { %>
      <div class="empty-state">
        <i class="bi bi-search"></i>
        No products found. <a href="marketplace.jsp" style="color:#16a34a;font-weight:700">Browse all →</a>
      </div>
    <% } else { for (Product p : products) { %>
      <div class="product-card">
        <span class="cat-tag"><%= p.getCategory() %></span>
        <div class="product-name"><%= p.getProductName() %></div>
        <div class="product-desc">
          <%= p.getDescription() != null && !p.getDescription().isBlank() ? p.getDescription() : "Fresh from the farm." %>
        </div>
        <div class="price-row">
          <span class="price">₹<%= String.format("%.2f", p.getPrice()) %></span>
          <% if (!p.isInStock()) { %>
            <span style="background:#fee2e2;color:#b91c1c;font-size:.72rem;font-weight:700;padding:3px 10px;border-radius:20px">Out of Stock</span>
          <% } else if (p.getStock() <= 5) { %>
            <span class="stock-low"><i class="bi bi-exclamation-circle"></i> Only <%= p.getStock() %> left</span>
          <% } else { %>
            <span class="stock-ok">Stock(Kg): <%= p.getStock() %></span>
          <% } %>
        </div>
        <% if (p.isInStock()) { %>
          <button class="btn-addcart" onclick="location.href='addToCart?id=<%= p.getProductId() %>'">
            <i class="bi bi-cart-plus me-1"></i> Add to Cart
          </button>
        <% } else { %>
          <button class="btn-disabled" disabled>Out of Stock</button>
        <% } %>
      </div>
    <% } } %>
  </div>
</main>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
