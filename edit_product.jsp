<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.farmfresh.dao.ProductDAO, com.farmfresh.model.Product, com.farmfresh.model.User" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !user.hasRole("farmer")) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "my_products");
    int id = Integer.parseInt(request.getParameter("id"));
    ProductDAO dao = new ProductDAO();
    Product p = dao.getProductById(id);
    if (p == null || p.getFarmerId() != user.getUserId()) { response.sendRedirect("my_products.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Edit Product – FarmFresh</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <style>
    body { background:#fafaf7; font-family:'Outfit',sans-serif; display:flex; min-height:100vh; }
    .main { margin-left:220px; flex:1; padding:36px 32px; display:flex; justify-content:center; }
    .form-card { background:#fff; border-radius:20px; border:1.5px solid #e8e8e4;
                  padding:36px 40px; width:100%; max-width:600px; height:fit-content; }
    .form-title { font-size:1.3rem; font-weight:800; margin-bottom:4px; }
    .form-sub { color:#737373; font-size:.85rem; margin-bottom:28px; }
    .form-label { font-weight:700; font-size:.83rem; color:#374151; margin-bottom:6px; }
    .form-control, .form-select {
      border-radius:10px; padding:11px 14px; border:1.5px solid #e5e7eb; font-size:.88rem;
      font-family:'Outfit',sans-serif; transition:.2s;
    }
    .form-control:focus, .form-select:focus { border-color:#16a34a; box-shadow:0 0 0 3px rgba(22,163,74,.12); outline:none; }
    .btn-update { background:#0284c7; color:#fff; border:none; border-radius:12px;
                   padding:13px; font-size:.95rem; font-weight:700; width:100%;
                   font-family:'Outfit',sans-serif; transition:.2s; cursor:pointer; }
    .btn-update:hover { background:#0369a1; transform:translateY(-1px); }
    .input-prefix { background:#f9faf8; border:1.5px solid #e5e7eb; border-right:none;
                     border-radius:10px 0 0 10px; padding:11px 14px; font-weight:700; color:#6b7280; font-size:.88rem; }
    .input-prefix + .form-control { border-radius:0 10px 10px 0; border-left:none; }
    .back-link { display:inline-flex; align-items:center; gap:6px; color:#6b7280;
                  text-decoration:none; font-size:.83rem; font-weight:600; margin-bottom:20px; }
    .back-link:hover { color:#16a34a; }
  </style>
</head>
<body>
<jsp:include page="sidebar_farmer.jsp"/>
<main class="main">
  <div class="form-card">
    <a href="my_products.jsp" class="back-link"><i class="bi bi-arrow-left"></i> Back to My Products</a>
    <div class="form-title">✏️ Edit Product</div>
    <div class="form-sub">Update the details for <strong><%= p.getProductName() %></strong></div>

    <form action="updateProduct" method="post">
      <input type="hidden" name="id" value="<%= p.getProductId() %>">
      <div class="mb-3">
        <label class="form-label">Product Name</label>
        <input type="text" name="name" class="form-control" value="<%= p.getProductName() %>" required>
      </div>
      <div class="mb-3">
        <label class="form-label">Category</label>
        <select name="category" class="form-select" required>
          <% String[] cats = {"Vegetables","Fruits","Dairy & Eggs","Meat & Poultry","Grains & Seeds","Other Fresh Produce"};
             for (String cat : cats) { %>
          <option value="<%= cat %>" <%= cat.equals(p.getCategory()) ? "selected" : "" %>><%= cat %></option>
          <% } %>
        </select>
      </div>
      <div class="row g-3 mb-3">
        <div class="col-6">
          <label class="form-label">Price (₹)</label>
          <div class="d-flex">
            <span class="input-prefix">₹</span>
            <input type="number" name="price" step="0.01" min="0.01" class="form-control" value="<%= p.getPrice() %>" required>
          </div>
        </div>
        <div class="col-6">
          <label class="form-label">Stock Quantity</label>
          <input type="number" name="stock" min="0" class="form-control" value="<%= p.getStock() %>" required>
        </div>
      </div>
      <div class="mb-4">
        <label class="form-label">Description</label>
        <textarea name="description" class="form-control" rows="3"><%= p.getDescription() != null ? p.getDescription() : "" %></textarea>
      </div>
      <button type="submit" class="btn-update"><i class="bi bi-check-circle me-2"></i>Update Product</button>
    </form>
  </div>
</main>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body></html>
