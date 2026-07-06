<%@ page import="java.sql.*" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    String username = (String) session.getAttribute("username");
    if(userId == null){
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Bookings - OxyRental</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: #0a0a1a; color: white; min-height: 100vh;
        }
        .bg {
            position: fixed; top: 0; left: 0;
            width: 100%; height: 100%; z-index: 0;
            background: linear-gradient(135deg, #0a0a1a, #0d1b3e, #0a1628);
        }
        .bubble {
            position: absolute; border-radius: 50%;
            background: rgba(44,123,229,0.06);
            animation: float 10s infinite ease-in-out;
        }
        .bubble:nth-child(1){width:120px;height:120px;left:5%;top:15%;animation-delay:0s;}
        .bubble:nth-child(2){width:180px;height:180px;left:80%;top:8%;animation-delay:2s;}
        .bubble:nth-child(3){width:80px;height:80px;left:45%;top:70%;animation-delay:4s;}
        .bubble:nth-child(4){width:140px;height:140px;left:20%;top:65%;animation-delay:1s;}
        @keyframes float {
            0%,100%{transform:translateY(0);opacity:0.4;}
            50%{transform:translateY(-25px);opacity:0.8;}
        }
        /* Floating Icons */
        .cyl-float {
            position: fixed; font-size: 40px;
            opacity: 0.04; z-index: 1;
            animation: floatCyl 12s infinite ease-in-out;
            pointer-events: none;
        }
        .cyl-float:nth-child(1){left:3%;top:20%;animation-delay:0s;}
        .cyl-float:nth-child(2){left:90%;top:15%;animation-delay:3s;}
        .cyl-float:nth-child(3){left:85%;top:70%;animation-delay:6s;}
        @keyframes floatCyl {
            0%,100%{transform:translateY(0) scale(1);}
            50%{transform:translateY(-30px) scale(1.1);}
        }
        /* Navbar */
        .navbar {
            position: relative; z-index: 100;
            display: flex; justify-content: space-between;
            align-items: center; padding: 15px 30px;
            background: rgba(255,255,255,0.03);
            backdrop-filter: blur(15px);
            border-bottom: 1px solid rgba(255,255,255,0.07);
        }
        .nav-logo {
            display: flex; align-items: center; gap: 10px;
            font-size: 16px; font-weight: bold;
        }
        .logo-box {
            width: 38px; height: 38px;
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            border-radius: 10px; display: flex;
            align-items: center; justify-content: center; font-size: 20px;
        }
        .nav-right { display: flex; gap: 8px; }
        .nav-btn {
            padding: 7px 15px; border-radius: 20px;
            text-decoration: none; font-size: 13px;
            font-weight: 600; transition: all 0.3s;
            border: 1px solid rgba(255,255,255,0.15);
            color: rgba(255,255,255,0.8);
            background: rgba(255,255,255,0.05);
        }
        .nav-btn:hover { background: rgba(255,255,255,0.12); color: white; }
        .nav-btn.blue {
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            border-color: transparent; color: white;
        }
        .nav-btn.red {
            background: rgba(231,76,60,0.15);
            border-color: rgba(231,76,60,0.3); color: #ff6b6b;
        }
        /* Content */
        .content {
            position: relative; z-index: 10;
            padding: 30px 40px;
        }
        /* Page Title */
        .page-title {
            margin-bottom: 25px;
            animation: slideUp 0.5s ease;
        }
        @keyframes slideUp {
            from{opacity:0;transform:translateY(20px);}
            to{opacity:1;transform:translateY(0);}
        }
        .page-title h1 { font-size: 28px; font-weight: 800; }
        .page-title h1 span {
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .page-title p { color: rgba(255,255,255,0.4); font-size: 14px; margin-top: 5px; }
        /* Stats Row */
        .stats-row {
            display: flex; gap: 15px;
            margin-bottom: 25px; flex-wrap: wrap;
        }
        .stat-card {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.08);
            border-radius: 14px; padding: 20px 25px;
            flex: 1; min-width: 130px;
            transition: all 0.3s;
        }
        .stat-card:hover {
            transform: translateY(-3px);
            border-color: rgba(44,123,229,0.3);
        }
        .stat-card h3 {
            font-size: 30px; font-weight: 800;
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .stat-card p {
            color: rgba(255,255,255,0.4);
            font-size: 12px; margin-top: 4px;
        }
        /* Table Card */
        .table-card {
            background: rgba(255,255,255,0.04);
            border: 1px solid rgba(255,255,255,0.08);
            border-radius: 18px; overflow: hidden;
            animation: slideUp 0.7s ease;
        }
        .table-header {
            padding: 20px 25px;
            border-bottom: 1px solid rgba(255,255,255,0.06);
            display: flex; justify-content: space-between;
            align-items: center;
        }
        .table-header h3 {
            font-size: 16px; font-weight: 700;
            display: flex; align-items: center; gap: 8px;
        }
        table { width: 100%; border-collapse: collapse; }
        th {
            background: rgba(44,123,229,0.15);
            color: rgba(255,255,255,0.7);
            padding: 13px 16px; text-align: center;
            font-size: 12px; font-weight: 700;
            text-transform: uppercase; letter-spacing: 0.8px;
        }
        td {
            padding: 14px 16px; text-align: center;
            border-bottom: 1px solid rgba(255,255,255,0.04);
            font-size: 14px; color: rgba(255,255,255,0.75);
        }
        tr:last-child td { border-bottom: none; }
        tr:hover td { background: rgba(44,123,229,0.05); }
        /* Status Badges */
        .badge {
            display: inline-block; padding: 5px 13px;
            border-radius: 20px; font-size: 12px; font-weight: 700;
        }
        .b-pending {
            background: rgba(243,156,18,0.15); color: #f39c12;
            border: 1px solid rgba(243,156,18,0.3);
        }
        .b-confirmed {
            background: rgba(40,167,69,0.15); color: #28a745;
            border: 1px solid rgba(40,167,69,0.3);
        }
        .b-dispatched {
            background: rgba(44,123,229,0.15); color: #2c7be5;
            border: 1px solid rgba(44,123,229,0.3);
        }
        .b-delivered {
            background: rgba(0,212,255,0.15); color: #00d4ff;
            border: 1px solid rgba(0,212,255,0.3);
        }
        .b-returned {
            background: rgba(255,255,255,0.07); color: rgba(255,255,255,0.4);
            border: 1px solid rgba(255,255,255,0.1);
        }
        /* Track Button */
        .track-btn {
            display: inline-block; padding: 7px 16px;
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            color: white; text-decoration: none;
            border-radius: 20px; font-size: 12px;
            font-weight: 700; transition: all 0.3s;
        }
        .track-btn:hover {
            transform: scale(1.05);
            box-shadow: 0 5px 15px rgba(44,123,229,0.4);
        }
        /* Empty State */
        .empty-state {
            text-align: center; padding: 70px 20px;
            color: rgba(255,255,255,0.25);
        }
        .empty-state .empty-icon { font-size: 60px; margin-bottom: 15px; }
        .empty-state h3 { font-size: 22px; margin-bottom: 8px; }
        .empty-state p { font-size: 14px; }
        .empty-state a {
            color: #00d4ff; text-decoration: none; font-weight: 600;
        }
    </style>
</head>
<body>

<!-- Background -->
<div class="bg">
    <div class="bubble"></div>
    <div class="bubble"></div>
    <div class="bubble"></div>
    <div class="bubble"></div>
</div>

<!-- Floating Icons -->
<div class="cyl-float">📦</div>
<div class="cyl-float">🫁</div>
<div class="cyl-float">🚚</div>

<!-- Navbar -->
<nav class="navbar">
    <div class="nav-logo">
        <div class="logo-box">📦</div>
        <span>My Bookings</span>
    </div>
    <div class="nav-right">
        <a class="nav-btn blue" href="home.jsp">🏠 Home</a>
        <a class="nav-btn" href="priceSuggester.jsp">💡 Price</a>
        <a class="nav-btn" href="chatbot.jsp">🤖 Chat</a>
        <a class="nav-btn red" href="logout.jsp">Logout</a>
    </div>
</nav>

<div class="content">

    <!-- Page Title -->
    <div class="page-title">
        <h1>My Bookings — <span><%= username %></span></h1>
        <p>Track and manage all your cylinder rental bookings</p>
    </div>

    <%
        int totalB = 0; double totalS = 0;
        int activeB = 0; int completedB = 0;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con0 = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/oxygen_db","root","");

            PreparedStatement ps0 = con0.prepareStatement(
                "SELECT COUNT(*) as cnt, " +
                "COALESCE(SUM(total_price),0) as spent " +
                "FROM bookings WHERE user_id=?");
            ps0.setInt(1, userId);
            ResultSet rs0 = ps0.executeQuery();
            if(rs0.next()){
                totalB = rs0.getInt("cnt");
                totalS = rs0.getDouble("spent");
            }

            PreparedStatement ps1 = con0.prepareStatement(
                "SELECT COUNT(*) as cnt FROM bookings " +
                "WHERE user_id=? AND status NOT IN ('Returned','Delivered')");
            ps1.setInt(1, userId);
            ResultSet rs1 = ps1.executeQuery();
            if(rs1.next()) activeB = rs1.getInt("cnt");

            completedB = totalB - activeB;
            con0.close();
        } catch(Exception e){}
    %>

    <!-- Stats Row -->
    <div class="stats-row">
        <div class="stat-card">
            <h3><%= totalB %></h3>
            <p>📦 Total Bookings</p>
        </div>
        <div class="stat-card">
            <h3><%= activeB %></h3>
            <p>🔄 Active Rentals</p>
        </div>
        <div class="stat-card">
            <h3><%= completedB %></h3>
            <p>✅ Completed</p>
        </div>
        <div class="stat-card">
            <h3>₹<%= (int)totalS %></h3>
            <p>💰 Total Spent</p>
        </div>
    </div>

    <!-- Bookings Table -->
    <div class="table-card">
        <div class="table-header">
            <h3>📋 All Bookings</h3>
        </div>
        <table>
            <tr>
                <th>#ID</th>
                <th>Cylinder</th>
                <th>Size</th>
                <th>Start Date</th>
                <th>End Date</th>
                <th>Days</th>
                <th>Amount</th>
                <th>Status</th>
                <th>Track</th>
            </tr>
            <%
            boolean hasData = false;
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/oxygen_db","root","");
                PreparedStatement ps = con.prepareStatement(
                    "SELECT b.*, c.cylinder_type, c.size " +
                    "FROM bookings b " +
                    "JOIN cylinders c ON b.cylinder_id=c.id " +
                    "WHERE b.user_id=? " +
                    "ORDER BY b.booking_date DESC");
                ps.setInt(1, userId);
                ResultSet rs = ps.executeQuery();

                while(rs.next()){
                    hasData = true;
                    String status = rs.getString("status");
                    if(status == null) status = "Pending";
                    String bClass = "b-pending";
                    if(status.equals("Confirmed"))  bClass = "b-confirmed";
                    if(status.equals("Dispatched")) bClass = "b-dispatched";
                    if(status.equals("Delivered"))  bClass = "b-delivered";
                    if(status.equals("Returned"))   bClass = "b-returned";
                    String cylIcon = rs.getString("cylinder_type")
                        .equals("Medical") ? "🫁" : "⚗️";
            %>
            <tr>
                <td><b>#<%= rs.getInt("id") %></b></td>
                <td><%= cylIcon %> <%= rs.getString("cylinder_type") %></td>
                <td><%= rs.getString("size") %></td>
                <td><%= rs.getDate("start_date") %></td>
                <td><%= rs.getDate("end_date") %></td>
                <td><b><%= rs.getInt("total_days") %></b> days</td>
                <td><b>₹<%= (int)rs.getDouble("total_price") %></b></td>
                <td>
                    <span class="badge <%= bClass %>">
                        <%= status %>
                    </span>
                </td>
                <td>
                    <a class="track-btn"
                       href="trackOrder.jsp?id=<%= rs.getInt("id") %>">
                        🚚 Track
                    </a>
                </td>
            </tr>
            <%
                }
                con.close();
            } catch(Exception e){
                out.println("DB Error: " + e.getMessage());
            }

            if(!hasData){
            %>
            <tr>
                <td colspan="9">
                    <div class="empty-state">
                        <div class="empty-icon">📭</div>
                        <h3>No bookings yet!</h3>
                        <p>
                            <a href="home.jsp">Browse cylinders</a>
                            and make your first booking!
                        </p>
                    </div>
                </td>
            </tr>
            <% } %>
        </table>
    </div>
</div>

</body>
</html>