<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.farmfresh.util.DBConnection, com.farmfresh.model.User" %>
<%@ page import="java.util.*" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "orders");

    String idParam = request.getParameter("id");
    if (idParam == null) {
        response.sendRedirect(user.hasRole("admin") ? "admin_orders.jsp"
                : user.hasRole("farmer") ? "farmer_orders.jsp" : "buyer_orders.jsp");
        return;
    }
    String ordersPage = user.hasRole("admin") ? "admin_orders.jsp"
            : user.hasRole("farmer") ? "farmer_orders.jsp" : "buyer_orders.jsp";
    int orderId;
    try {
        orderId = Integer.parseInt(idParam);
    } catch (NumberFormatException e) {
        response.sendRedirect(ordersPage);
        return;
    }

    // ── Access check: admin, the buyer, or a farmer with a product in the order ──
    boolean allowed = user.hasRole("admin");
    if (!allowed) {
        String accessSql = user.hasRole("farmer")
            ? "SELECT 1 FROM order_items oi JOIN products p ON oi.product_id = p.product_id " +
              "WHERE oi.order_id = ? AND p.farmer_id = ?"
            : "SELECT 1 FROM orders WHERE order_id = ? AND buyer_id = ?";
        try (PreparedStatement aps = DBConnection.getConnection().prepareStatement(accessSql)) {
            aps.setInt(1, orderId);
            aps.setInt(2, user.getUserId());
            try (ResultSet ars = aps.executeQuery()) { allowed = ars.next(); }
        } catch (Exception e) {
            application.log("Order access check failed", e);
        }
    }
    if (!allowed) {
        response.sendRedirect(ordersPage);
        return;
    }

    // ── Load all order data ───────────────────────────────────────────────
    String orderStatus = "placed", orderDate = "—", totalAmount = "0", buyerName = "—";
    List<String[]> items    = new ArrayList<>();  // [name, qty, subtotal]
    List<String[]> timeline = new ArrayList<>();  // [status, changed_at, note]

    // Estimated delivery: 5 days from order_date if not delivered/cancelled
    String estimatedDelivery = "—";
    String daysRemaining     = "";

    try {
        Connection con = DBConnection.getConnection();

        // Order header
        PreparedStatement ps = con.prepareStatement(
            "SELECT o.order_id, o.status, o.order_date, o.total_amount, u.name " +
            "FROM orders o JOIN users u ON o.buyer_id = u.user_id WHERE o.order_id = ?");
        ps.setInt(1, orderId);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            orderStatus = rs.getString("status") != null ? rs.getString("status") : "placed";
            orderDate   = rs.getString("order_date") != null ? rs.getString("order_date") : "—";
            totalAmount = String.format("%.2f", rs.getDouble("total_amount"));
            buyerName   = rs.getString("name");

            // Estimated delivery = order_date + 5 days
            if (rs.getTimestamp("order_date") != null && !orderStatus.equals("delivered") && !orderStatus.equals("cancelled")) {
                java.sql.Timestamp placed = rs.getTimestamp("order_date");
                java.util.Calendar cal = java.util.Calendar.getInstance();
                cal.setTime(placed);
                cal.add(java.util.Calendar.DAY_OF_MONTH, 5);
                java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("EEE, dd MMM yyyy");
                estimatedDelivery = sdf.format(cal.getTime());

                // Days remaining
                long diff = cal.getTimeInMillis() - System.currentTimeMillis();
                long days = diff / (1000 * 60 * 60 * 24);
                if (days > 0) daysRemaining = days + " day" + (days == 1 ? "" : "s") + " remaining";
                else if (days == 0) daysRemaining = "Arriving today!";
                else daysRemaining = "Expected soon";
            } else if (orderStatus.equals("delivered")) {
                estimatedDelivery = "Delivered ✓";
                daysRemaining = "";
            } else if (orderStatus.equals("cancelled")) {
                estimatedDelivery = "N/A (Cancelled)";
            }
        }

        // Order items
        PreparedStatement ips = con.prepareStatement(
            "SELECT p.product_name, oi.quantity, oi.price " +
            "FROM order_items oi JOIN products p ON oi.product_id = p.product_id " +
            "WHERE oi.order_id = ?");
        ips.setInt(1, orderId);
        ResultSet irs = ips.executeQuery();
        while (irs.next()) {
            items.add(new String[]{
                irs.getString("product_name"),
                String.valueOf(irs.getInt("quantity")),
                String.format("%.2f", irs.getDouble("price") * irs.getInt("quantity"))
            });
        }

        // Timeline from order_tracking (best-effort — table may not exist yet)
        try {
            PreparedStatement tps = con.prepareStatement(
                "SELECT status, changed_at, note FROM order_tracking " +
                "WHERE order_id = ? ORDER BY changed_at ASC");
            tps.setInt(1, orderId);
            ResultSet trs = tps.executeQuery();
            while (trs.next()) {
                timeline.add(new String[]{
                    trs.getString("status"),
                    trs.getString("changed_at") != null ? trs.getString("changed_at") : "—",
                    trs.getString("note") != null ? trs.getString("note") : ""
                });
            }
        } catch (Exception ignored) { /* table doesn't exist yet — no problem */ }

        // Fallback: if no timeline entries, synthesise from order_date
        if (timeline.isEmpty() && !orderDate.equals("—")) {
            timeline.add(new String[]{"placed", orderDate, "Order placed by buyer"});
        }

    } catch (Exception e) { /* handled inline */ }

    // Step tracker config
    String[] steps  = {"placed","confirmed","shipped","delivered"};
    String[] icons  = {"bi-bag-check-fill","bi-check-circle-fill","bi-truck","bi-house-check-fill"};
    String[] labels = {"Order Placed","Confirmed","Shipped","Delivered"};
    String[] subs   = {"We received your order","Seller confirmed","On the way","Arrived!"};
    boolean cancelled = "cancelled".equals(orderStatus);
    int currentStep = -1;
    for (int i = 0; i < steps.length; i++) {
        if (steps[i].equals(orderStatus)) { currentStep = i; break; }
    }
    boolean isBuyer  = "buyer".equals(user.getRole());
    boolean isFarmer = "farmer".equals(user.getRole());

    // Status display colours
    java.util.Map<String,String> statusColor = new java.util.LinkedHashMap<>();
    statusColor.put("placed",    "#60a5fa");
    statusColor.put("confirmed", "#22c55e");
    statusColor.put("shipped",   "#fbbf24");
    statusColor.put("delivered", "#a3e635");
    statusColor.put("cancelled", "#f87171");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Track Order #<%= orderId %> – FarmFresh</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
  <link href="https://fonts.googleapis.com/css2?family=Nunito:wght@400;600;700;800&display=swap" rel="stylesheet">
  <style>
    :root { --green:#16a34a; --dark:#052e16; --bg:#f0fdf4; }
    body { background:var(--bg); font-family:'Nunito',sans-serif; display:flex; min-height:100vh; }
    .main { margin-left:230px; flex:1; padding:36px 32px; max-width:1100px; }

    /* Header */
    .page-header { display:flex; align-items:center; gap:14px; margin-bottom:28px; flex-wrap:wrap; }
    .back-btn { background:#fff; border:1.5px solid #e5e7eb; border-radius:10px; padding:8px 16px;
                font-size:.82rem; font-weight:700; color:#374151; text-decoration:none; transition:.2s; }
    .back-btn:hover { border-color:var(--green); color:var(--green); }
    .order-chip { background:var(--dark); color:#fff; padding:6px 16px; border-radius:20px;
                   font-size:.78rem; font-weight:700; letter-spacing:.04em; }

    /* ── Step Tracker ── */
    .tracker-card { background:#fff; border-radius:20px; border:1.5px solid #e5e7eb;
                     padding:40px 48px 36px; margin-bottom:22px; }
    .tracker-steps { display:flex; align-items:flex-start; justify-content:space-between;
                      position:relative; margin-bottom:8px; }
    .tracker-steps::before { content:''; position:absolute; top:27px; left:12%; right:12%;
                               height:4px; background:#e5e7eb; z-index:0; border-radius:4px; }
    .tracker-progress { position:absolute; top:27px; left:12%; height:4px;
                         background:linear-gradient(90deg,#16a34a,#22c55e);
                         border-radius:4px; z-index:1; transition:width 1.2s ease; }
    .step { display:flex; flex-direction:column; align-items:center; gap:10px; z-index:2; flex:1; }
    .step-icon { width:54px; height:54px; border-radius:50%; border:3px solid #e5e7eb; background:#fff;
                  display:flex; align-items:center; justify-content:center; font-size:1.25rem;
                  transition:.4s; position:relative; }
    .step-icon.done    { border-color:#16a34a; background:#16a34a; color:#fff;
                          box-shadow:0 0 0 6px rgba(22,163,74,.12); }
    .step-icon.active  { border-color:#16a34a; background:#fff; color:#16a34a;
                          box-shadow:0 0 0 8px rgba(22,163,74,.12); animation:pulse 2s infinite; }
    .step-icon.pending { border-color:#e5e7eb; background:#f9fafb; color:#d1d5db; }
    @keyframes pulse { 0%,100%{ box-shadow:0 0 0 8px rgba(22,163,74,.12) }
                        50%{ box-shadow:0 0 0 14px rgba(22,163,74,.05) } }
    .step-label { font-size:.75rem; font-weight:800; color:#9ca3af; text-align:center; }
    .step-label.done, .step-label.active { color:#16a34a; }
    .step-sub { font-size:.68rem; color:#9ca3af; text-align:center; line-height:1.3; }

    /* ── Cancelled banner ── */
    .cancelled-banner { background:#fef2f2; border:1.5px solid #fecaca; border-radius:16px;
                         padding:22px 28px; display:flex; align-items:center; gap:16px; margin-bottom:22px; }

    /* ── ETA Banner ── */
    .eta-banner { background:linear-gradient(135deg,#052e16,#065f46); border-radius:16px;
                   padding:22px 28px; display:flex; align-items:center; justify-content:space-between;
                   margin-bottom:22px; color:#fff; }
    .eta-left { display:flex; align-items:center; gap:14px; }
    .eta-icon { font-size:2rem; }
    .eta-label { font-size:.72rem; font-weight:700; text-transform:uppercase;
                  letter-spacing:.06em; color:rgba(255,255,255,.6); margin-bottom:4px; }
    .eta-date  { font-size:1.1rem; font-weight:800; }
    .eta-days  { background:rgba(255,255,255,.15); padding:6px 16px; border-radius:20px;
                  font-size:.82rem; font-weight:700; }

    /* ── Layout ── */
    .two-col { display:grid; grid-template-columns:1fr 1fr; gap:20px; margin-bottom:22px; }
    .card { background:#fff; border-radius:16px; border:1.5px solid #e5e7eb; padding:24px; }
    .card-title { font-size:.75rem; font-weight:800; text-transform:uppercase;
                   letter-spacing:.06em; color:#9ca3af; margin-bottom:16px;
                   display:flex; align-items:center; gap:6px; }
    .info-row { display:flex; justify-content:space-between; padding:9px 0;
                 border-bottom:1px solid #f3f4f6; font-size:.85rem; }
    .info-row:last-child { border-bottom:none; }
    .info-label { color:#6b7280; font-weight:600; }
    .info-val { font-weight:700; color:#111827; }

    /* ── Timeline ── */
    .timeline-card { background:#fff; border-radius:16px; border:1.5px solid #e5e7eb;
                      padding:24px; margin-bottom:22px; }
    .timeline { position:relative; padding-left:32px; }
    .timeline::before { content:''; position:absolute; left:9px; top:6px; bottom:6px;
                          width:2px; background:#e5e7eb; }
    .tl-item { position:relative; margin-bottom:24px; }
    .tl-item:last-child { margin-bottom:0; }
    .tl-dot { position:absolute; left:-27px; width:18px; height:18px; border-radius:50%;
               border:3px solid #fff; top:2px; box-shadow:0 0 0 3px #e5e7eb; }
    .tl-dot.active { box-shadow:0 0 0 4px rgba(22,163,74,.25); }
    .tl-status { font-size:.78rem; font-weight:800; text-transform:capitalize; margin-bottom:3px; }
    .tl-note  { font-size:.82rem; color:#374151; margin-bottom:3px; }
    .tl-time  { font-size:.72rem; color:#9ca3af; display:flex; align-items:center; gap:4px; }

    /* ── Items table ── */
    .items-card { background:#fff; border-radius:16px; border:1.5px solid #e5e7eb; overflow:hidden; }
    .items-header { padding:18px 22px; border-bottom:1px solid #f3f4f6;
                     font-size:.88rem; font-weight:800; color:#111827; }
    table thead th { background:#052e16; color:#fff; font-size:.78rem; font-weight:700;
                      padding:11px 20px; border:none; }
    table tbody td { padding:11px 20px; font-size:.85rem; border-color:#f3f4f6; }
    .total-row td { background:#f0fdf4; font-weight:800; color:#16a34a; }
  </style>
</head>
<body>
<% if (isBuyer) { %><jsp:include page="sidebar_buyer.jsp"/>
<% } else if (isFarmer) { %><jsp:include page="sidebar_farmer.jsp"/>
<% } else { %><jsp:include page="sidebar_admin.jsp"/>
<% } %>

<main class="main">

  <!-- Header -->
  <div class="page-header">
    <a href="<%= isBuyer ? "buyer_orders.jsp" : isFarmer ? "farmer_orders.jsp" : "admin_orders.jsp" %>" class="back-btn">
      <i class="bi bi-arrow-left me-1"></i> Back
    </a>
    <span class="order-chip">📦 Order #<%= orderId %></span>
    <span style="color:#6b7280;font-size:.83rem"><i class="bi bi-calendar3 me-1"></i><%= orderDate %></span>
    <span style="font-size:.83rem;font-weight:700;text-transform:capitalize;
      color:<%= statusColor.getOrDefault(orderStatus,"#6b7280") %>">
      ● <%= orderStatus %>
    </span>
  </div>

  <!-- Cancelled banner -->
  <% if (cancelled) { %>
  <div class="cancelled-banner">
    <i class="bi bi-x-circle-fill" style="font-size:2rem;color:#ef4444"></i>
    <div>
      <div style="font-size:1rem;font-weight:800;color:#991b1b">Order Cancelled</div>
      <div style="font-size:.85rem;color:#b91c1c;margin-top:3px">This order was cancelled and will not be processed.</div>
    </div>
  </div>
  <% } %>

  <!-- Step Tracker -->
  <% if (!cancelled) { %>
  <div class="tracker-card">
    <div style="font-size:.82rem;font-weight:800;text-transform:uppercase;letter-spacing:.06em;color:#9ca3af;margin-bottom:28px">
      <i class="bi bi-geo-alt-fill me-2" style="color:#16a34a"></i>Live Tracking
    </div>
    <%
      double pct = currentStep <= 0 ? 0 : (currentStep * 100.0 / (steps.length - 1));
    %>
    <div class="tracker-steps">
      <div class="tracker-progress" style="width:<%= pct %>%"></div>
      <% for (int i = 0; i < steps.length; i++) {
           String cls = i < currentStep ? "done" : i == currentStep ? "active" : "pending";
      %>
      <div class="step">
        <div class="step-icon <%= cls %>">
          <% if (i < currentStep) { %><i class="bi bi-check-lg"></i>
          <% } else { %><i class="bi <%= icons[i] %>"></i><% } %>
        </div>
        <div class="step-label <%= cls %>"><%= labels[i] %></div>
        <div class="step-sub"><%= i <= currentStep ? subs[i] : "" %></div>
      </div>
      <% } %>
    </div>
  </div>

  <!-- ETA Banner -->
  <% if (!estimatedDelivery.equals("—") && !estimatedDelivery.equals("N/A (Cancelled)")) { %>
  <div class="eta-banner">
    <div class="eta-left">
      <div class="eta-icon">🚚</div>
      <div>
        <div class="eta-label">Estimated Delivery</div>
        <div class="eta-date"><%= estimatedDelivery %></div>
      </div>
    </div>
    <% if (!daysRemaining.isEmpty()) { %>
    <div class="eta-days"><%= daysRemaining %></div>
    <% } %>
  </div>
  <% } %>
  <% } %>

  <!-- Info + Timeline -->
  <div class="two-col">

    <!-- Order Info -->
    <div class="card">
      <div class="card-title"><i class="bi bi-receipt"></i> Order Details</div>
      <div class="info-row"><span class="info-label">Order ID</span><span class="info-val">#<%= orderId %></span></div>
      <div class="info-row"><span class="info-label">Buyer</span><span class="info-val"><%= buyerName %></span></div>
      <div class="info-row"><span class="info-label">Placed On</span><span class="info-val"><%= orderDate %></span></div>
      <div class="info-row"><span class="info-label">Total</span>
        <span class="info-val" style="color:#d97706">₹<%= totalAmount %></span></div>
      <div class="info-row"><span class="info-label">Status</span>
        <span class="info-val" style="text-transform:capitalize;
          color:<%= statusColor.getOrDefault(orderStatus,"#374151") %>"><%= orderStatus %></span></div>
      <div class="info-row"><span class="info-label">Payment</span>
        <span class="info-val">Cash on Delivery</span></div>
    </div>

    <!-- Timeline -->
    <div class="card">
      <div class="card-title"><i class="bi bi-clock-history"></i> Status Timeline</div>
      <% if (timeline.isEmpty()) { %>
        <div style="text-align:center;padding:24px;color:#9ca3af;font-size:.85rem">
          No timeline data yet.<br>Run the SQL setup script to enable tracking.
        </div>
      <% } else { %>
      <div class="timeline">
        <% for (int t = timeline.size()-1; t >= 0; t--) {
             String[] ev = timeline.get(t);
             String evStatus = ev[0] != null ? ev[0].toLowerCase() : "placed";
             String dotColor = statusColor.getOrDefault(evStatus, "#9ca3af");
             boolean isLatest = (t == timeline.size()-1);
        %>
        <div class="tl-item">
          <div class="tl-dot <%= isLatest ? "active" : "" %>"
               style="background:<%= dotColor %>; box-shadow:0 0 0 <%= isLatest ? "5" : "3" %>px <%= dotColor %>33;"></div>
          <div class="tl-status" style="color:<%= dotColor %>"><%= evStatus %></div>
          <div class="tl-note"><%= ev[2] != null && !ev[2].isEmpty() ? ev[2] : "Status updated" %></div>
          <div class="tl-time"><i class="bi bi-clock"></i><%= ev[1] %></div>
        </div>
        <% } %>
      </div>
      <% } %>
    </div>
  </div>

  <!-- Items -->
  <div class="items-card">
    <div class="items-header"><i class="bi bi-basket2 me-2"></i>Ordered Items</div>
    <table class="table mb-0">
      <thead><tr><th>Product</th><th>Qty</th><th>Subtotal</th></tr></thead>
      <tbody>
      <% double gtotal=0; for (String[] it : items) { gtotal+=Double.parseDouble(it[2]); %>
        <tr>
          <td style="font-weight:700"><%= it[0] %></td>
          <td><span style="background:#dcfce7;color:#15803d;padding:3px 10px;
              border-radius:20px;font-size:.75rem;font-weight:700">× <%= it[1] %></span></td>
          <td style="font-weight:700;color:#d97706">₹<%= it[2] %></td>
        </tr>
      <% } %>
      <tr class="total-row">
        <td colspan="2">Grand Total</td>
        <td>₹<%= String.format("%.2f", gtotal) %></td>
      </tr>
      </tbody>
    </table>
  </div>

</main>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body></html>
