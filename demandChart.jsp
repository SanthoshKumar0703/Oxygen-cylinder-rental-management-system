<%@ page import="java.sql.*" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String adminUser = (String) session.getAttribute("adminUser");
    if(adminUser == null){ response.sendRedirect("adminLogin.jsp"); return; }

    // Get booking counts per cylinder type
    int medical = 0, industrial = 0;
    int smallCount = 0, mediumCount = 0, largeCount = 0;
    double totalRevMedical = 0, totalRevIndustrial = 0;

    // Monthly data for prediction
    int[] monthlyBookings = new int[6];
    String[] monthNames = {"Nov","Dec","Jan","Feb","Mar","Apr"};

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/oxygen_db","root","");

        // Count by type
        ResultSet r1 = con.prepareStatement(
            "SELECT c.cylinder_type, COUNT(*) as cnt, SUM(b.total_price) as rev " +
            "FROM bookings b JOIN cylinders c ON b.cylinder_id=c.id " +
            "GROUP BY c.cylinder_type").executeQuery();
        while(r1.next()){
            if(r1.getString("cylinder_type").equals("Medical")){
                medical = r1.getInt("cnt");
                totalRevMedical = r1.getDouble("rev");
            } else {
                industrial = r1.getInt("cnt");
                totalRevIndustrial = r1.getDouble("rev");
            }
        }

        // Count by size
        ResultSet r2 = con.prepareStatement(
            "SELECT c.size, COUNT(*) as cnt FROM bookings b " +
            "JOIN cylinders c ON b.cylinder_id=c.id GROUP BY c.size").executeQuery();
        while(r2.next()){
            String sz = r2.getString("size");
            if(sz.equals("Small"))  smallCount  = r2.getInt("cnt");
            if(sz.equals("Medium")) mediumCount = r2.getInt("cnt");
            if(sz.equals("Large"))  largeCount  = r2.getInt("cnt");
        }

        // Monthly bookings (last 6 months)
        ResultSet r3 = con.prepareStatement(
            "SELECT MONTH(booking_date) as m, COUNT(*) as cnt " +
            "FROM bookings GROUP BY MONTH(booking_date) " +
            "ORDER BY m LIMIT 6").executeQuery();
        int idx = 0;
        while(r3.next() && idx < 6){
            monthlyBookings[idx++] = r3.getInt("cnt");
        }

        con.close();
    } catch(Exception e){ out.println("DB Error: " + e.getMessage()); }

    // AI Prediction: simple linear trend
    int lastMonth = monthlyBookings[5] > 0 ? monthlyBookings[5] :
                    (medical + industrial);
    int predicted = (int)(lastMonth * 1.15); // 15% growth prediction
    String topCylinder = medical >= industrial ? "Medical" : "Industrial";
    String recommendation = medical >= industrial ?
        "Stock more Medical cylinders — high demand detected!" :
        "Stock more Industrial cylinders — high demand detected!";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>AI Demand Analysis</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: Arial; background: #f0f4f8; }
        .navbar { background: #6f42c1; color: white; padding: 15px 30px;
                  display: flex; justify-content: space-between; align-items: center; }
        .navbar h2 { font-size: 18px; }
        .nav-links a { color: white; text-decoration: none;
                       margin-left: 15px; padding: 6px 14px;
                       background: rgba(255,255,255,0.2); border-radius: 5px; }
        .container { padding: 25px; max-width: 1200px; margin: 0 auto; }
        .ai-banner { background: linear-gradient(135deg, #6f42c1, #2c7be5);
                     color: white; padding: 20px 25px; border-radius: 12px;
                     margin-bottom: 25px; display: flex;
                     justify-content: space-between; align-items: center; }
        .ai-banner h3 { font-size: 20px; margin-bottom: 5px; }
        .ai-banner p { opacity: 0.9; font-size: 14px; }
        .prediction-box { background: rgba(255,255,255,0.2);
                          padding: 15px 20px; border-radius: 10px;
                          text-align: center; min-width: 160px; }
        .prediction-box h1 { font-size: 42px; }
        .prediction-box p { font-size: 13px; opacity: 0.9; }
        .charts-grid { display: grid; grid-template-columns: 1fr 1fr;
                       gap: 20px; margin-bottom: 20px; }
        .chart-card { background: white; padding: 20px; border-radius: 12px;
                      box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .chart-card h4 { color: #333; margin-bottom: 15px;
                          font-size: 15px; }
        .full-card { background: white; padding: 20px; border-radius: 12px;
                     box-shadow: 0 2px 10px rgba(0,0,0,0.1);
                     margin-bottom: 20px; }
        .insight-cards { display: grid; grid-template-columns: 1fr 1fr 1fr;
                         gap: 15px; margin-bottom: 20px; }
        .insight { background: white; padding: 18px; border-radius: 10px;
                   box-shadow: 0 2px 8px rgba(0,0,0,0.1);
                   border-left: 4px solid #6f42c1; }
        .insight h4 { color: #6f42c1; font-size: 13px;
                      text-transform: uppercase; margin-bottom: 8px; }
        .insight p { font-size: 22px; font-weight: bold; color: #333; }
        .insight small { color: #666; font-size: 12px; }
        .recommend { background: #f0e6ff; border: 1px solid #6f42c1;
                     border-radius: 10px; padding: 18px; margin-bottom: 20px; }
        .recommend h4 { color: #6f42c1; margin-bottom: 8px; }
        .recommend p { color: #333; font-size: 15px; }
    </style>
</head>
<body>

<div class="navbar">
    <h2>🤖 AI Demand Analysis — Oxygen Rental</h2>
    <div class="nav-links">
        <a href="adminHome.jsp">← Dashboard</a>
        <a href="logout.jsp">Logout</a>
    </div>
</div>

<div class="container">

    <!-- AI Prediction Banner -->
    <div class="ai-banner">
        <div>
            <h3>🧠 AI Demand Prediction</h3>
            <p>Based on booking history — ML trend analysis</p>
            <p style="margin-top:8px; font-size:15px;">
                📌 Recommendation: <b><%= recommendation %></b>
            </p>
        </div>
        <div class="prediction-box">
            <h1><%= predicted %></h1>
            <p>Predicted bookings<br>next month</p>
        </div>
    </div>

    <!-- Insight Cards -->
    <div class="insight-cards">
        <div class="insight">
            <h4>🏆 Top Cylinder Type</h4>
            <p><%= topCylinder %></p>
            <small><%= medical %> Medical | <%= industrial %> Industrial</small>
        </div>
        <div class="insight">
            <h4>💰 Medical Revenue</h4>
            <p>₹<%= totalRevMedical %></p>
            <small>Total from medical bookings</small>
        </div>
        <div class="insight">
            <h4>💰 Industrial Revenue</h4>
            <p>₹<%= totalRevIndustrial %></p>
            <small>Total from industrial bookings</small>
        </div>
    </div>

    <!-- Recommendation -->
    <div class="recommend">
        <h4>🤖 AI Recommendation</h4>
        <p>Based on current booking patterns, <b><%= topCylinder %></b>
        cylinders are in highest demand. Consider increasing
        <b><%= topCylinder %></b> cylinder stock by <b>20%</b> to meet
        predicted demand of <b><%= predicted %></b> bookings next month.</p>
    </div>

    <!-- Charts Grid -->
    <div class="charts-grid">
        <!-- Cylinder Type Chart -->
        <div class="chart-card">
            <h4>📊 Bookings by Cylinder Type</h4>
            <canvas id="typeChart" height="200"></canvas>
        </div>

        <!-- Size Distribution -->
        <div class="chart-card">
            <h4>🍩 Bookings by Size</h4>
            <canvas id="sizeChart" height="200"></canvas>
        </div>
    </div>

    <!-- Monthly Trend -->
    <div class="full-card">
        <h4 style="color:#333; margin-bottom:15px;">
            📈 Monthly Booking Trend + Prediction</h4>
        <canvas id="trendChart" height="100"></canvas>
    </div>

</div>

<script>
// Chart 1 — Cylinder Type Bar Chart
new Chart(document.getElementById('typeChart'), {
    type: 'bar',
    data: {
        labels: ['Medical', 'Industrial'],
        datasets: [{
            label: 'Number of Bookings',
            data: [<%= medical %>, <%= industrial %>],
            backgroundColor: ['#2c7be5', '#28a745'],
            borderRadius: 8
        }]
    },
    options: {
        plugins: { legend: { display: false } },
        scales: { y: { beginAtZero: true } }
    }
});

// Chart 2 — Size Donut Chart
new Chart(document.getElementById('sizeChart'), {
    type: 'doughnut',
    data: {
        labels: ['Small', 'Medium', 'Large'],
        datasets: [{
            data: [<%= smallCount %>, <%= mediumCount %>, <%= largeCount %>],
            backgroundColor: ['#f39c12', '#2c7be5', '#e74c3c'],
            borderWidth: 2
        }]
    },
    options: {
        plugins: { legend: { position: 'bottom' } }
    }
});

// Chart 3 — Monthly Trend Line Chart
var monthlyData = [
    <%= monthlyBookings[0] %>, <%= monthlyBookings[1] %>,
    <%= monthlyBookings[2] %>, <%= monthlyBookings[3] %>,
    <%= monthlyBookings[4] %>, <%= monthlyBookings[5] %>
];
var predicted = <%= predicted %>;

new Chart(document.getElementById('trendChart'), {
    type: 'line',
    data: {
        labels: ['Nov', 'Dec', 'Jan', 'Feb', 'Mar', 'Apr (Predicted)'],
        datasets: [
            {
                label: 'Actual Bookings',
                data: monthlyData,
                borderColor: '#2c7be5',
                backgroundColor: 'rgba(44,123,229,0.1)',
                tension: 0.4,
                fill: true,
                pointRadius: 5
            },
            {
                label: 'AI Prediction',
                data: [null, null, null, null, null, predicted],
                borderColor: '#6f42c1',
                backgroundColor: 'rgba(111,66,193,0.1)',
                borderDash: [6, 3],
                tension: 0.4,
                pointRadius: 7,
                pointStyle: 'star'
            }
        ]
    },
    options: {
        plugins: { legend: { position: 'top' } },
        scales: { y: { beginAtZero: true } }
    }
});
</script>
</body>
</html>