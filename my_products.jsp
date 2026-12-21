<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List, com.farmfresh.dao.ProductDAO, com.farmfresh.model.Product, com.farmfresh.model.User" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !user.hasRole("farmer")) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "my_products");
    ProductDAO dao = new ProductDAO();
    List<Product> list = dao.getProductsByFarmer(user.getUserId());
    boolean deleted = "true".equals(request.getParameter("deleted"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <title>My Products – FarmFresh</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <style>
    body { background:#fafaf7; font-family:'Outfit',sans-serif; display:flex; min-height:100vh; }
    .main { margin-left:220px; flex:1; padding:36px 32px; }
    .page-title { font-size:1.4rem; font-weight:800; margin-bottom:6px; }
    .sub { color:#737373; font-size:.88rem; margin-bottom:28px; }
    .table-card { background:#fff; border-radius:16px; border:1.5px solid #e8e8e4; overflow:hidden; }
    table thead th { background:#052e16; color:#fff; font-weight:600; font-size:.82rem;
                     padding:14px 16px; border:none; }
    table tbody td { padding:13px 16px; vertical-align:middle; font-size:.88rem; border-color:#f0f0ec; }
    table tbody tr:hover { background:#f9faf8; }
    .badge-cat { background:#dcfce7; color:#15803d; font-size:.72rem; font-weight:700;
                  padding:4px 10px; border-radius:20px; }
    .price-val { color:#16a34a; font-weight:700; }
    .stock-badge { font-size:.75rem; font-weight:700; padding:4px 10px; border-radius:20px; }
    .stock-ok  { background:#dcfce7; color:#15803d; }
    .stock-low { background:#fef3c7; color:#92400e; }
    .stock-out { background:#fee2e2; color:#b91c1c; }
    .btn-edit { background:#e0f2fe; color:#0284c7; border:none; border-radius:8px;
                padding:6px 12px; font-size:.78rem; font-weight:700; transition:.2s; }
    .btn-edit:hover { background:#0284c7; color:#fff; }
    .btn-del  { background:#fee2e2; color:#dc2626; border:none; border-radius:8px;
                padding:6px 12px; font-size:.78rem; font-weight:700; transition:.2s; }
    .btn-del:hover { background:#dc2626; color:#fff; }
    .btn-add { background:#16a34a; color:#fff; border:none; border-radius:10px;
               padding:10px 20px; font-size:.88rem; font-weight:700; text-decoration:none; transition:.2s; }
    .btn-add:hover { background:#15803d; color:#fff; transform:translateY(-1px); }
    .empty-state { text-align:center; padding:60px 20px; color:#a3a3a3; }
    .empty-state i { font-size:3rem; display:block; margin-bottom:12px; }
  </style>
</head>
<body>
<jsp:include page="sidebar_farmer.jsp"/>
<main class="main">
  <div class="d-flex justify-content-between align-items-start mb-1">
    <div>
      <div class="page-title">My Products</div>
      <div class="sub"><%= list.size() %> product(s) listed on the marketplace</div>
    </div>
    <a href="add_product.jsp" class="btn-add"><i class="bi bi-plus-circle me-1"></i> Add Product</a>
  </div>

  <% if (deleted) { %>
  <div class="alert alert-success alert-dismissible fade show mb-3" role="alert">
    <i class="bi bi-check-circle me-2"></i>Product deleted successfully.
    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
  </div>
  <% } %>

  <div class="table-card">
    <table class="table mb-0">
      <thead><tr>
        <th>#</th><th>Product Name</th><th>Category</th><th>Price(₹/Kg)</th><th>Stock(Kg)</th><th>Actions</th>
      </tr></thead>
      <tbody>
      <% if (list.isEmpty()) { %>
        <tr><td colspan="6">
          <div class="empty-state">
            <i class="bi bi-box-seam"></i>
            No products yet. <a href="add_product.jsp" style="color:#16a34a;font-weight:700">Add your first product →</a>
          </div>
        </td></tr>
      <% } else { for (Product p : list) {
           String stockClass = p.getStock() == 0 ? "stock-out" : p.getStock() <= 5 ? "stock-low" : "stock-ok"; %>
        <tr>
          <td style="color:#a3a3a3"><%= p.getProductId() %></td>
          <td style="font-weight:600"><i class="bi bi-basket text-success me-1"></i><%= p.getProductName() %></td>
          <td><span class="badge-cat"><%= p.getCategory() %></span></td>
          <td class="price-val">₹<%= String.format("%.2f", p.getPrice()) %></td>
          <td><span class="stock-badge <%= stockClass %>"><%= p.getStock() %> units</span></td>
          <td class="d-flex gap-2">
            <a href="edit_product.jsp?id=<%= p.getProductId() %>" class="btn-edit"><i class="bi bi-pencil-square"></i> Edit</a>
            <form method="post" action="deleteProduct" style="display:inline"
                  onsubmit="return confirm('Delete <%= p.getProductName().replace("'", "\\'") %>?')">
              <input type="hidden" name="id" value="<%= p.getProductId() %>">
              <button type="submit" class="btn-del"><i class="bi bi-trash"></i> Delete</button>
            </form>
          </td>
        </tr>
      <% } } %>
      </tbody>
    </table>
  </div>
</main>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body></html>
