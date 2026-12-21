<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.farmfresh.util.DBConnection, com.farmfresh.model.User" %>
<%@ page import="java.util.*" %>
<%
    User adminUser = (User) session.getAttribute("user");
    if (adminUser == null || !adminUser.hasRole("admin")) { response.sendRedirect("login.jsp"); return; }
    request.setAttribute("activePage", "analytics");

    // ── KPIs ─────────────────────────────────────────────────────────────
    double totalRevenue=0, monthRevenue=0, todayRevenue=0;
    int totalOrders=0, totalUsers=0, totalProducts=0, totalFarmers=0, totalBuyers=0;
    int placedC=0, confirmedC=0, shippedC=0, deliveredC=0, cancelledC=0;

    // ── Chart data ────────────────────────────────────────────────────────
    List<String> dayLabels    = new ArrayList<>();   // last 14 days
    List<Double> dayRevenues  = new ArrayList<>();
    List<String> monthLabels  = new ArrayList<>();   // last 6 months
    List<Double> monthRevs    = new ArrayList<>();

    // ── Leaderboards ─────────────────────────────────────────────────────
    List<String[]> topProducts = new ArrayList<>();   // [name, qty, revenue]
    List<String[]> topBuyers   = new ArrayList<>();   // [name, orders, spent]
    List<String[]> topFarmers  = new ArrayList<>();   // [name, products, earned]

    // ── Recent orders ─────────────────────────────────────────────────────
    List<String[]> recentOrders = new ArrayList<>();  // [id, buyer, total, status, date]

    try {
        Connection con = DBConnection.getConnection();
        ResultSet r;

        // KPIs
        r = con.prepareStatement("SELECT COALESCE(SUM(total_amount),0) FROM orders WHERE COALESCE(status,'') <> 'cancelled'").executeQuery();
        if (r.next()) totalRevenue = r.getDouble(1);

        r = con.prepareStatement("SELECT COALESCE(SUM(total_amount),0) FROM orders WHERE COALESCE(status,'') <> 'cancelled' AND MONTH(order_date)=MONTH(NOW()) AND YEAR(order_date)=YEAR(NOW())").executeQuery();
        if (r.next()) monthRevenue = r.getDouble(1);

        r = con.prepareStatement("SELECT COALESCE(SUM(total_amount),0) FROM orders WHERE COALESCE(status,'') <> 'cancelled' AND DATE(order_date)=CURDATE()").executeQuery();
        if (r.next()) todayRevenue = r.getDouble(1);

        r = con.prepareStatement("SELECT COUNT(*) FROM orders").executeQuery();
        if (r.next()) totalOrders = r.getInt(1);

        r = con.prepareStatement("SELECT COUNT(*) FROM users").executeQuery();
        if (r.next()) totalUsers = r.getInt(1);

        r = con.prepareStatement("SELECT COUNT(*) FROM users WHERE role='farmer'").executeQuery();
        if (r.next()) totalFarmers = r.getInt(1);

        r = con.prepareStatement("SELECT COUNT(*) FROM users WHERE role='buyer'").executeQuery();
        if (r.next()) totalBuyers = r.getInt(1);

        r = con.prepareStatement("SELECT COUNT(*) FROM products").executeQuery();
        if (r.next()) totalProducts = r.getInt(1);

        // Status breakdown
        r = con.prepareStatement("SELECT status, COUNT(*) FROM orders GROUP BY status").executeQuery();
        while (r.next()) {
            String s = r.getString(1) != null ? r.getString(1).toLowerCase() : "placed";
            int c = r.getInt(2);
            switch(s){ case "placed":placedC=c;break; case "confirmed":confirmedC=c;break;
                        case "shipped":shippedC=c;break; case "delivered":deliveredC=c;break;
                        case "cancelled":cancelledC=c;break; }
        }

        // Daily revenue — last 14 days
        r = con.prepareStatement(
            "SELECT DATE(order_date) AS d, COALESCE(SUM(total_amount),0) AS rev " +
            "FROM orders WHERE COALESCE(status,'') <> 'cancelled' AND order_date >= DATE_SUB(CURDATE(), INTERVAL 13 DAY) " +
            "GROUP BY DATE(order_date) ORDER BY d").executeQuery();
        while (r.next()) { dayLabels.add(r.getString("d")); dayRevenues.add(r.getDouble("rev")); }

        // Monthly revenue — last 6 months
        r = con.prepareStatement(
            "SELECT DATE_FORMAT(order_date,'%b %Y') AS mo, YEAR(order_date) AS yr, " +
            "MONTH(order_date) AS mn, COALESCE(SUM(total_amount),0) AS rev " +
            "FROM orders WHERE COALESCE(status,'') <> 'cancelled' AND order_date >= DATE_SUB(NOW(), INTERVAL 6 MONTH) " +
            "GROUP BY yr,mn ORDER BY yr,mn").executeQuery();
        while (r.next()) { monthLabels.add(r.getString("mo")); monthRevs.add(r.getDouble("rev")); }

        // Top 5 products
        r = con.prepareStatement(
            "SELECT p.product_name, SUM(oi.quantity) AS qty, SUM(oi.quantity*oi.price) AS rev " +
            "FROM order_items oi JOIN products p ON oi.product_id=p.product_id " +
            "JOIN orders o ON o.order_id=oi.order_id WHERE COALESCE(o.status,'') <> 'cancelled' " +
            "GROUP BY p.product_id ORDER BY qty DESC LIMIT 5").executeQuery();
        while (r.next()) topProducts.add(new String[]{
            r.getString("product_name"), String.valueOf(r.getInt("qty")),
            String.format("%.0f", r.getDouble("rev")) });

        // Top 5 buyers
        r = con.prepareStatement(
            "SELECT u.name, COUNT(o.order_id) AS cnt, COALESCE(SUM(o.total_amount),0) AS spent " +
            "FROM orders o JOIN users u ON o.buyer_id=u.user_id " +
            "WHERE COALESCE(o.status,'') <> 'cancelled' " +
            "GROUP BY o.buyer_id ORDER BY spent DESC LIMIT 5").executeQuery();
        while (r.next()) topBuyers.add(new String[]{
            r.getString("name"), String.valueOf(r.getInt("cnt")),
            String.format("%.0f", r.getDouble("spent")) });

        // Top 5 farmers
        r = con.prepareStatement(
            "SELECT u.name, COUNT(DISTINCT p.product_id) AS prods, " +
            "COALESCE(SUM(oi.quantity*oi.price),0) AS earned " +
            "FROM products p JOIN users u ON p.farmer_id=u.user_id " +
            "LEFT JOIN order_items oi ON oi.product_id=p.product_id " +
            "AND oi.order_id IN (SELECT order_id FROM orders WHERE COALESCE(status,'') <> 'cancelled') " +
            "GROUP BY p.farmer_id ORDER BY earned DESC LIMIT 5").executeQuery();
        while (r.next()) topFarmers.add(new String[]{
            r.getString("name"), String.valueOf(r.getInt("prods")),
            String.format("%.0f", r.getDouble("earned")) });

        // Recent 6 orders
        r = con.prepareStatement(
            "SELECT o.order_id, u.name, o.total_amount, o.status, o.order_date " +
            "FROM orders o JOIN users u ON o.buyer_id=u.user_id " +
            "ORDER BY o.order_id DESC LIMIT 6").executeQuery();
        while (r.next()) recentOrders.add(new String[]{
            String.valueOf(r.getInt("order_id")), r.getString("name"),
            String.format("%.2f", r.getDouble("total_amount")),
            r.getString("status") != null ? r.getString("status") : "placed",
            r.getString("order_date") != null ? r.getString("order_date").substring(0,10) : "—" });

    } catch (Exception ex) { /* non-fatal */ }

    // Build JSON
    StringBuilder dlJson=new StringBuilder("["), drJson=new StringBuilder("[");
    for (int i=0;i<dayLabels.size();i++) {
        if(i>0){dlJson.append(",");drJson.append(",");}
        dlJson.append("\"").append(dayLabels.get(i)).append("\"");
        drJson.append(dayRevenues.get(i).intValue());
    }
    dlJson.append("]"); drJson.append("]");

    StringBuilder mlJson=new StringBuilder("["), mrJson=new StringBuilder("[");
    for (int i=0;i<monthLabels.size();i++) {
        if(i>0){mlJson.append(",");mrJson.append(",");}
        mlJson.append("\"").append(monthLabels.get(i)).append("\"");
        mrJson.append(monthRevs.get(i).intValue());
    }
    mlJson.append("]"); mrJson.append("]");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Analytics – FarmFresh Admin</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
  <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
  <style>
    :root { --bg:#0f0f13; --sur:#17171f; --sur2:#1f1f2e;
            --bord:rgba(255,255,255,.07); --tx:#f1f0ee; --mu:#8a8a9a; }
    * { box-sizing:border-box; }
    body { background:var(--bg); color:var(--tx); font-family:'DM Sans',sans-serif;
           display:flex; min-height:100vh; }
    .main { margin-left:240px; flex:1; padding:32px 28px; overflow-x:hidden; }
    .page-title { font-size:1.35rem; font-weight:700; margin-bottom:4px; }
    .sub { color:var(--mu); font-size:.85rem; margin-bottom:24px; }

    /* ── KPI Row ── */
    .kpi-row { display:grid; grid-template-columns:repeat(6,1fr); gap:14px; margin-bottom:22px; }
    .kpi { background:var(--sur); border:1px solid var(--bord); border-radius:14px;
            padding:18px 16px; position:relative; overflow:hidden; transition:.25s; cursor:default; }
    .kpi:hover { border-color:rgba(255,255,255,.15); transform:translateY(-2px); }
    .kpi::after { content:''; position:absolute; top:0; left:0; right:0; height:3px; border-radius:3px 3px 0 0; }
    .kpi.a::after { background:linear-gradient(90deg,#f97316,#fb923c); }
    .kpi.b::after { background:linear-gradient(90deg,#a855f7,#c084fc); }
    .kpi.c::after { background:linear-gradient(90deg,#06b6d4,#22d3ee); }
    .kpi.d::after { background:linear-gradient(90deg,#3b82f6,#60a5fa); }
    .kpi.e::after { background:linear-gradient(90deg,#10b981,#34d399); }
    .kpi.f::after { background:linear-gradient(90deg,#f59e0b,#fbbf24); }
    .kpi-em  { font-size:1.4rem; margin-bottom:8px; }
    .kpi-val { font-size:1.3rem; font-weight:800; line-height:1; margin-bottom:4px; }
    .kpi-lbl { font-size:.7rem; font-weight:600; text-transform:uppercase; letter-spacing:.05em; color:var(--mu); }
    .kpi-sub { font-size:.68rem; color:var(--mu); margin-top:5px; }

    /* ── Charts ── */
    .chart-row { display:grid; grid-template-columns:3fr 2fr; gap:18px; margin-bottom:18px; }
    .chart-row2 { display:grid; grid-template-columns:1fr 1fr; gap:18px; margin-bottom:18px; }
    .chart-card { background:var(--sur); border:1px solid var(--bord); border-radius:16px; padding:22px; }
    .chart-hdr { font-size:.82rem; font-weight:700; color:var(--tx); margin-bottom:4px;
                  display:flex; align-items:center; justify-content:space-between; }
    .chart-sub { font-size:.72rem; color:var(--mu); margin-bottom:18px; }
    .tab-btns { display:flex; gap:4px; }
    .tab-btn { background:var(--sur2); border:none; border-radius:6px; padding:4px 12px;
                font-size:.72rem; font-weight:700; color:var(--mu); cursor:pointer; transition:.2s; }
    .tab-btn.active { background:#f97316; color:#fff; }

    /* ── Tables ── */
    .tables-row { display:grid; grid-template-columns:1fr 1fr 1fr; gap:18px; margin-bottom:18px; }
    .rank-card { background:var(--sur); border:1px solid var(--bord); border-radius:16px; overflow:hidden; }
    .rank-hdr { padding:16px 18px; border-bottom:1px solid var(--bord);
                 font-size:.82rem; font-weight:700; display:flex; align-items:center; gap:8px; }
    .rank-hdr i { color:var(--mu); }
    .rank-row { display:flex; align-items:center; gap:12px; padding:11px 18px;
                 border-bottom:1px solid var(--bord); transition:.15s; }
    .rank-row:last-child { border-bottom:none; }
    .rank-row:hover { background:var(--sur2); }
    .rank-num { width:26px; height:26px; border-radius:50%; display:flex; align-items:center;
                 justify-content:center; font-size:.7rem; font-weight:800; flex-shrink:0; }
    .r1 { background:rgba(251,191,36,.15); color:#fbbf24; }
    .r2 { background:rgba(156,163,175,.1); color:#9ca3af; }
    .r3 { background:rgba(180,100,40,.12); color:#c47a3a; }
    .rn { background:rgba(255,255,255,.05); color:#8a8a9a; }
    .rank-info { flex:1; min-width:0; }
    .rank-name { font-size:.82rem; font-weight:700; color:var(--tx); white-space:nowrap;
                  overflow:hidden; text-overflow:ellipsis; }
    .rank-meta { font-size:.7rem; color:var(--mu); margin-top:1px; }
    .rank-val2 { font-size:.82rem; font-weight:700; color:#f97316; flex-shrink:0; }
    .bar-wrap { height:4px; background:rgba(255,255,255,.06); border-radius:4px; margin-top:4px; }
    .bar-fill { height:4px; border-radius:4px;
                 background:linear-gradient(90deg,#f97316,#fbbf24); transition:.8s ease; }

    /* ── Recent Orders ── */
    .recent-card { background:var(--sur); border:1px solid var(--bord); border-radius:16px; overflow:hidden; margin-bottom:18px; }
    .recent-hdr { padding:16px 20px; border-bottom:1px solid var(--bord);
                   display:flex; align-items:center; justify-content:space-between; }
    .recent-hdr-title { font-size:.85rem; font-weight:700; display:flex; align-items:center; gap:8px; }
    .recent-hdr-title i { color:var(--mu); }
    .view-all { font-size:.75rem; font-weight:700; color:#f97316; text-decoration:none; transition:.2s; }
    .view-all:hover { color:#fb923c; }
    table.rt { width:100%; }
    table.rt th { padding:10px 20px; font-size:.72rem; text-transform:uppercase; letter-spacing:.05em;
                   color:var(--mu); font-weight:600; border:none; background:var(--sur2); }
    table.rt td { padding:11px 20px; font-size:.82rem; border-bottom:1px solid var(--bord); color:var(--tx); }
    table.rt tr:last-child td { border-bottom:none; }
    table.rt tr:hover td { background:var(--sur2); }
    .sb { font-size:.7rem; font-weight:700; padding:3px 10px; border-radius:20px; }
    .sb-placed    { background:rgba(59,130,246,.15); color:#60a5fa; }
    .sb-confirmed { background:rgba(34,197,94,.15); color:#22c55e; }
    .sb-shipped   { background:rgba(245,158,11,.15); color:#fbbf24; }
    .sb-delivered { background:rgba(255,255,255,.08); color:#9ca3af; }
    .sb-cancelled { background:rgba(239,68,68,.12); color:#f87171; }

    .empty-hint { text-align:center; padding:28px; color:var(--mu); font-size:.82rem; }
  </style>
</head>
<body>
<jsp:include page="sidebar_admin.jsp"/>
<main class="main">
  <div class="page-title">📊 Analytics Dashboard</div>
  <div class="sub">Real-time platform insights — revenue, orders, top performers</div>

  <!-- ── KPI Row ── -->
  <div class="kpi-row">
    <div class="kpi a"><div class="kpi-em">💰</div>
      <div class="kpi-val">₹<%= String.format("%,.0f",totalRevenue) %></div>
      <div class="kpi-lbl">Total Revenue</div></div>
    <div class="kpi b"><div class="kpi-em">📅</div>
      <div class="kpi-val">₹<%= String.format("%,.0f",monthRevenue) %></div>
      <div class="kpi-lbl">This Month</div></div>
    <div class="kpi c"><div class="kpi-em">☀️</div>
      <div class="kpi-val">₹<%= String.format("%,.0f",todayRevenue) %></div>
      <div class="kpi-lbl">Today</div></div>
    <div class="kpi d"><div class="kpi-em">📦</div>
      <div class="kpi-val"><%= totalOrders %></div>
      <div class="kpi-lbl">Total Orders</div>
      <div class="kpi-sub"><%= deliveredC %> delivered</div></div>
    <div class="kpi e"><div class="kpi-em">👥</div>
      <div class="kpi-val"><%= totalUsers %></div>
      <div class="kpi-lbl">Total Users</div>
      <div class="kpi-sub"><%= totalFarmers %>F · <%= totalBuyers %>B</div></div>
    <div class="kpi f"><div class="kpi-em">🌾</div>
      <div class="kpi-val"><%= totalProducts %></div>
      <div class="kpi-lbl">Products</div></div>
  </div>

  <!-- ── Revenue Chart + Status Donut ── -->
  <div class="chart-row">
    <div class="chart-card">
      <div class="chart-hdr">
        <span><i class="bi bi-graph-up me-2" style="color:#f97316"></i>Revenue Over Time</span>
        <div class="tab-btns">
          <button class="tab-btn active" id="btnDaily" onclick="showDaily()">Daily</button>
          <button class="tab-btn" id="btnMonthly" onclick="showMonthly()">Monthly</button>
        </div>
      </div>
      <div class="chart-sub" id="chartSubtext">Last 14 days</div>
      <canvas id="revenueChart" height="100"></canvas>
    </div>
    <div class="chart-card">
      <div class="chart-hdr"><i class="bi bi-pie-chart me-2" style="color:#a855f7"></i>Order Status</div>
      <div class="chart-sub">Breakdown by current status</div>
      <canvas id="statusChart" height="170"></canvas>
    </div>
  </div>

  <!-- ── Leaderboards ── -->
  <div class="tables-row">
    <!-- Top Products -->
    <div class="rank-card">
      <div class="rank-hdr"><i class="bi bi-trophy"></i> Top Products by Sales</div>
      <%
        int maxQty = topProducts.isEmpty() ? 1 : Integer.parseInt(topProducts.get(0)[1]);
        for (int i=0; i<topProducts.size(); i++) {
          String[] p=topProducts.get(i);
          String rc=i==0?"r1":i==1?"r2":i==2?"r3":"rn";
          int bp=maxQty>0?(int)(Integer.parseInt(p[1])*100.0/maxQty):0;
      %>
      <div class="rank-row">
        <div class="rank-num <%= rc %>"><%= i+1 %></div>
        <div class="rank-info">
          <div class="rank-name"><%= p[0] %></div>
          <div class="bar-wrap"><div class="bar-fill" style="width:<%= bp %>%"></div></div>
        </div>
        <div class="rank-val2"><%= p[1] %> sold</div>
      </div>
      <% } if (topProducts.isEmpty()) { %>
      <div class="empty-hint">No sales data yet</div>
      <% } %>
    </div>

    <!-- Top Buyers -->
    <div class="rank-card">
      <div class="rank-hdr"><i class="bi bi-person-heart"></i> Top Buyers by Spend</div>
      <% for (int i=0;i<topBuyers.size();i++) {
           String[] b=topBuyers.get(i);
           String rc=i==0?"r1":i==1?"r2":i==2?"r3":"rn"; %>
      <div class="rank-row">
        <div class="rank-num <%= rc %>"><%= i+1 %></div>
        <div class="rank-info">
          <div class="rank-name"><%= b[0] %></div>
          <div class="rank-meta"><%= b[1] %> orders</div>
        </div>
        <div class="rank-val2">₹<%= b[2] %></div>
      </div>
      <% } if (topBuyers.isEmpty()) { %><div class="empty-hint">No buyer data yet</div><% } %>
    </div>

    <!-- Top Farmers -->
    <div class="rank-card">
      <div class="rank-hdr"><i class="bi bi-flower1"></i> Top Farmers by Revenue</div>
      <% for (int i=0;i<topFarmers.size();i++) {
           String[] f=topFarmers.get(i);
           String rc=i==0?"r1":i==1?"r2":i==2?"r3":"rn"; %>
      <div class="rank-row">
        <div class="rank-num <%= rc %>"><%= i+1 %></div>
        <div class="rank-info">
          <div class="rank-name"><%= f[0] %></div>
          <div class="rank-meta"><%= f[1] %> products</div>
        </div>
        <div class="rank-val2">₹<%= f[2] %></div>
      </div>
      <% } if (topFarmers.isEmpty()) { %><div class="empty-hint">No farmer data yet</div><% } %>
    </div>
  </div>

  <!-- ── Recent Orders ── -->
  <div class="recent-card">
    <div class="recent-hdr">
      <div class="recent-hdr-title"><i class="bi bi-clock-history"></i> Recent Orders</div>
      <a href="admin_orders.jsp" class="view-all">View all orders →</a>
    </div>
    <table class="rt">
      <thead><tr><th>ID</th><th>Buyer</th><th>Total</th><th>Status</th><th>Date</th><th>Track</th></tr></thead>
      <tbody>
      <% if (recentOrders.isEmpty()) { %>
        <tr><td colspan="6"><div class="empty-hint">No orders yet</div></td></tr>
      <% } else { for (String[] o : recentOrders) {
           String sc = "sb-"+(o[3]!=null?o[3].toLowerCase():"placed"); %>
        <tr>
          <td style="color:var(--mu);font-family:monospace">#<%= o[0] %></td>
          <td style="font-weight:600"><%= o[1] %></td>
          <td style="color:#f97316;font-weight:700">₹<%= o[2] %></td>
          <td><span class="sb <%= sc %>"><%= o[3] %></span></td>
          <td style="color:var(--mu);font-size:.78rem"><%= o[4] %></td>
          <td><a href="track_order.jsp?id=<%= o[0] %>"
                 style="color:#22c55e;font-size:.75rem;font-weight:700;text-decoration:none">
            <i class="bi bi-geo-alt"></i> Track</a></td>
        </tr>
      <% } } %>
      </tbody>
    </table>
  </div>
</main>

<script>
const dailyLabels  = <%= dlJson %>;
const dailyData    = <%= drJson %>;
const monthLabels2 = <%= mlJson %>;
const monthData    = <%= mrJson %>;

// Shared chart config
Chart.defaults.color = '#8a8a9a';
Chart.defaults.font.family = 'DM Sans';

// ── Revenue chart (switchable daily/monthly) ─────────────────────────────
const revenueCtx = document.getElementById('revenueChart');
const revenueChart = new Chart(revenueCtx, {
  type: 'bar',
  data: {
    labels: dailyLabels.length ? dailyLabels : ['No Data'],
    datasets: [{
      label: 'Revenue (₹)',
      data: dailyData.length ? dailyData : [0],
      backgroundColor: ctx => {
        const g = ctx.chart.ctx.createLinearGradient(0,0,0,200);
        g.addColorStop(0,'rgba(249,115,22,0.5)');
        g.addColorStop(1,'rgba(249,115,22,0.05)');
        return g;
      },
      borderColor:'#f97316', borderWidth:2,
      borderRadius:6, borderSkipped:false,
    }]
  },
  options: {
    responsive:true,
    plugins:{ legend:{display:false},
      tooltip:{ callbacks:{ label: c=>'₹'+c.parsed.y.toLocaleString() } } },
    scales:{
      x:{ grid:{color:'rgba(255,255,255,.04)'}, ticks:{font:{size:10},maxRotation:45} },
      y:{ grid:{color:'rgba(255,255,255,.04)'},
          ticks:{ callback:v=>'₹'+v.toLocaleString(), font:{size:10} }, beginAtZero:true }
    }
  }
});

function showDaily() {
  revenueChart.data.labels   = dailyLabels.length ? dailyLabels : ['No Data'];
  revenueChart.data.datasets[0].data = dailyData.length ? dailyData : [0];
  revenueChart.update();
  document.getElementById('chartSubtext').textContent = 'Last 14 days';
  document.getElementById('btnDaily').classList.add('active');
  document.getElementById('btnMonthly').classList.remove('active');
}
function showMonthly() {
  revenueChart.data.labels   = monthLabels2.length ? monthLabels2 : ['No Data'];
  revenueChart.data.datasets[0].data = monthData.length ? monthData : [0];
  revenueChart.update();
  document.getElementById('chartSubtext').textContent = 'Last 6 months';
  document.getElementById('btnMonthly').classList.add('active');
  document.getElementById('btnDaily').classList.remove('active');
}

// ── Status donut chart ────────────────────────────────────────────────────
new Chart(document.getElementById('statusChart'),{
  type:'doughnut',
  data:{
    labels:['Placed','Confirmed','Shipped','Delivered','Cancelled'],
    datasets:[{
      data:[<%= placedC %>,<%= confirmedC %>,<%= shippedC %>,<%= deliveredC %>,<%= cancelledC %>],
      backgroundColor:['rgba(96,165,250,.2)','rgba(34,197,94,.2)','rgba(251,191,36,.2)','rgba(163,163,163,.2)','rgba(248,113,113,.2)'],
      borderColor:['#60a5fa','#22c55e','#fbbf24','#a3a3a3','#f87171'],
      borderWidth:2, hoverOffset:8
    }]
  },
  options:{
    responsive:true, cutout:'65%',
    plugins:{
      legend:{ position:'bottom', labels:{color:'#8a8a9a',font:{size:10},padding:10,boxWidth:10,borderRadius:3} },
      tooltip:{ callbacks:{ label: c=>c.label+': '+c.parsed+' orders' } }
    }
  }
});
</script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body></html>
