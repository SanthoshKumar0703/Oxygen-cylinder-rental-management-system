<%@ page import="java.sql.*" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String bookingIdStr = request.getParameter("id");
    if(bookingIdStr == null){ response.sendRedirect("myBookings.jsp"); return; }
    int bookingId = Integer.parseInt(bookingIdStr);
    String username = (String) session.getAttribute("username");
    if(username == null){ response.sendRedirect("login.jsp"); return; }

    String cylinderType = "", size = "", trackingStatus = "Order Placed";
    String deliveryAddress = "", startDate = "", endDate = "";
    double totalPrice = 0;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/oxygen_db","root","");
        PreparedStatement ps = con.prepareStatement(
            "SELECT b.*, c.cylinder_type, c.size FROM bookings b " +
            "JOIN cylinders c ON b.cylinder_id=c.id WHERE b.id=?");
        ps.setInt(1, bookingId);
        ResultSet rs = ps.executeQuery();
        if(rs.next()){
            cylinderType = rs.getString("cylinder_type");
            size = rs.getString("size");
            trackingStatus = rs.getString("tracking_status");
            if(trackingStatus == null) trackingStatus = "Order Placed";
            deliveryAddress = rs.getString("delivery_address");
            if(deliveryAddress == null) deliveryAddress = "Not provided";
            totalPrice = rs.getDouble("total_price");
            startDate = rs.getDate("start_date").toString();
            endDate = rs.getDate("end_date").toString();
        }
        con.close();
    } catch(Exception e){ out.println("Error: " + e.getMessage()); }

    int step = 1;
    if(trackingStatus.equals("Confirmed"))  step = 2;
    if(trackingStatus.equals("Dispatched")) step = 3;
    if(trackingStatus.equals("Delivered"))  step = 4;
    if(trackingStatus.equals("Returned"))   step = 5;
    String icon = cylinderType.equals("Medical") ? "🫁" : "⚗️";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Track Order #<%= bookingId %></title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        html, body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: #0a0a1a !important;
            color: white !important;
            min-height: 100vh;
            overflow-x: hidden;
        }
        .bg {
            position: fixed; top: 0; left: 0;
            width: 100%; height: 100%; z-index: 0;
            background: linear-gradient(135deg,
                #0a0a1a 0%, #0d1b3e 50%, #0a1628 100%);
        }
        .bubble {
            position: absolute; border-radius: 50%;
            background: rgba(44,123,229,0.07);
            animation: float 10s infinite ease-in-out;
        }
        .bubble:nth-child(1){width:150px;height:150px;left:5%;top:10%;animation-delay:0s;}
        .bubble:nth-child(2){width:200px;height:200px;left:78%;top:5%;animation-delay:2s;}
        .bubble:nth-child(3){width:100px;height:100px;left:40%;top:65%;animation-delay:4s;}
        .bubble:nth-child(4){width:130px;height:130px;left:18%;top:60%;animation-delay:1s;}
        .bubble:nth-child(5){width:80px;height:80px;left:70%;top:75%;animation-delay:3s;}
        @keyframes float {
            0%,100%{transform:translateY(0) scale(1);opacity:0.4;}
            50%{transform:translateY(-30px) scale(1.05);opacity:0.8;}
        }
        .cyl-float {
            position: fixed; font-size: 45px;
            opacity: 0.05; z-index: 1;
            animation: floatCyl 14s infinite ease-in-out;
            pointer-events: none;
        }
        .cyl-float:nth-child(1){left:2%;top:25%;animation-delay:0s;}
        .cyl-float:nth-child(2){left:88%;top:12%;animation-delay:4s;}
        .cyl-float:nth-child(3){left:82%;top:68%;animation-delay:7s;}
        .cyl-float:nth-child(4){left:12%;top:80%;animation-delay:2s;}
        @keyframes floatCyl {
            0%,100%{transform:translateY(0) rotate(0deg);}
            50%{transform:translateY(-35px) rotate(10deg);}
        }
        /* Navbar */
        .navbar {
            position: relative; z-index: 100;
            display: flex; justify-content: space-between;
            align-items: center; padding: 15px 35px;
            background: rgba(255,255,255,0.03);
            backdrop-filter: blur(20px);
            border-bottom: 1px solid rgba(255,255,255,0.07);
        }
        .nav-logo {
            display: flex; align-items: center; gap: 12px;
            font-size: 17px; font-weight: bold; color: white;
        }
        .logo-box {
            width: 40px; height: 40px;
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            border-radius: 10px; display: flex;
            align-items: center; justify-content: center; font-size: 20px;
        }
        .nav-right { display: flex; gap: 10px; }
        .nav-btn {
            padding: 8px 18px; border-radius: 25px;
            text-decoration: none; font-size: 13px;
            font-weight: 700; transition: all 0.3s;
            border: 1px solid rgba(255,255,255,0.15);
            color: rgba(255,255,255,0.85);
            background: rgba(255,255,255,0.06);
        }
        .nav-btn:hover {
            background: rgba(255,255,255,0.14);
            color: white; transform: translateY(-1px);
        }
        .nav-btn.blue {
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            border-color: transparent; color: white;
            box-shadow: 0 4px 15px rgba(44,123,229,0.3);
        }
        .nav-btn.blue:hover {
            box-shadow: 0 6px 20px rgba(44,123,229,0.5);
        }
        .nav-btn.red {
            background: rgba(231,76,60,0.15);
            border-color: rgba(231,76,60,0.35); color: #ff7675;
        }
        .nav-btn.red:hover { background: rgba(231,76,60,0.25); }
        /* Container */
        .container {
            position: relative; z-index: 10;
            max-width: 750px; margin: 0 auto; padding: 35px 20px;
        }
        /* Cards */
        .card {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.09);
            border-radius: 20px; padding: 28px;
            margin-bottom: 22px;
            backdrop-filter: blur(15px);
            animation: slideUp 0.5s ease;
        }
        @keyframes slideUp {
            from{opacity:0;transform:translateY(25px);}
            to{opacity:1;transform:translateY(0);}
        }
        /* Card Header */
        .card-header {
            display: flex; align-items: center;
            gap: 15px; margin-bottom: 22px;
            padding-bottom: 18px;
            border-bottom: 1px solid rgba(255,255,255,0.07);
        }
        .card-icon {
            width: 52px; height: 52px;
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            border-radius: 14px; display: flex;
            align-items: center; justify-content: center;
            font-size: 26px;
            box-shadow: 0 5px 15px rgba(44,123,229,0.3);
        }
        .card-header h2 {
            font-size: 21px; font-weight: 800; color: white;
        }
        .card-header p {
            color: rgba(255,255,255,0.4); font-size: 13px; margin-top: 3px;
        }
        .status-badge {
            display: inline-block; padding: 5px 16px;
            border-radius: 25px; font-size: 13px; font-weight: 700;
            background: rgba(44,123,229,0.2);
            border: 1px solid rgba(44,123,229,0.4);
            color: #00d4ff; margin-left: 8px;
        }
        /* Progress Bar */
        .progress-section { margin-bottom: 22px; }
        .progress-label {
            display: flex; justify-content: space-between;
            font-size: 13px; color: rgba(255,255,255,0.5);
            margin-bottom: 10px;
        }
        .progress-bar {
            height: 10px; background: rgba(255,255,255,0.08);
            border-radius: 10px; overflow: hidden;
        }
        .progress-fill {
            height: 100%;
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            border-radius: 10px;
            transition: width 1.5s ease;
            box-shadow: 0 0 10px rgba(44,123,229,0.5);
        }
        /* Info Grid */
        .info-grid {
            display: grid; grid-template-columns: 1fr 1fr;
            gap: 14px; margin-bottom: 14px;
        }
        .info-item {
            background: rgba(255,255,255,0.04);
            border: 1px solid rgba(255,255,255,0.07);
            padding: 14px 16px; border-radius: 12px;
            font-size: 13px; color: rgba(255,255,255,0.55);
        }
        .info-item span {
            color: #00d4ff; font-weight: 700;
            display: block; margin-top: 5px; font-size: 15px;
        }
        .info-full {
            background: rgba(255,255,255,0.04);
            border: 1px solid rgba(255,255,255,0.07);
            padding: 14px 16px; border-radius: 12px;
            font-size: 13px; color: rgba(255,255,255,0.55);
        }
        .info-full span {
            color: #00d4ff; font-weight: 700;
            display: block; margin-top: 5px; font-size: 15px;
        }
        /* Timeline */
        .section-title {
            font-size: 17px; font-weight: 700;
            color: white; margin-bottom: 28px;
            display: flex; align-items: center; gap: 10px;
        }
        .step-row { display: flex; align-items: flex-start; }
        .step-left {
            display: flex; flex-direction: column; align-items: center;
        }
        .step-circle {
            width: 52px; height: 52px; border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            font-size: 20px; font-weight: bold; flex-shrink: 0;
            border: 3px solid rgba(255,255,255,0.1);
            background: rgba(255,255,255,0.04);
            transition: all 0.4s;
        }
        .done {
            background: linear-gradient(135deg, #28a745, #20c997) !important;
            border-color: transparent !important; color: white !important;
            box-shadow: 0 5px 18px rgba(40,167,69,0.4);
        }
        .active {
            background: linear-gradient(135deg, #2c7be5, #00d4ff) !important;
            border-color: transparent !important; color: white !important;
            box-shadow: 0 5px 20px rgba(44,123,229,0.5);
            animation: pulse 2s infinite;
        }
        @keyframes pulse {
            0%,100%{box-shadow:0 5px 20px rgba(44,123,229,0.5);}
            50%{box-shadow:0 5px 35px rgba(44,123,229,0.8);}
        }
        .pending {
            background: rgba(255,255,255,0.03) !important;
            color: rgba(255,255,255,0.18) !important;
            border-color: rgba(255,255,255,0.08) !important;
        }
        .step-line {
            width: 3px; height: 42px;
            background: rgba(255,255,255,0.07);
            margin: 4px 0; border-radius: 3px;
        }
        .line-done {
            background: linear-gradient(to bottom,
                #28a745, #20c997) !important;
            box-shadow: 0 0 8px rgba(40,167,69,0.3);
        }
        .step-content {
            margin-left: 22px; padding: 10px 0; flex: 1;
        }
        .step-title {
            font-weight: 700; font-size: 16px; margin-bottom: 5px;
        }
        .title-done { color: #28a745; }
        .title-active { color: #00d4ff; }
        .title-pending { color: rgba(255,255,255,0.22); }
        .step-desc {
            font-size: 13px; color: rgba(255,255,255,0.32);
        }
        /* Map Button */
        .map-btn {
            display: block; width: 100%; padding: 16px;
            background: linear-gradient(135deg, #4285F4, #34a853);
            color: white; border: none; border-radius: 14px;
            font-size: 15px; font-weight: 700;
            text-align: center; text-decoration: none;
            transition: all 0.3s;
            box-shadow: 0 5px 18px rgba(66,133,244,0.35);
        }
        .map-btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 28px rgba(66,133,244,0.5);
        }
        .back-link {
            display: inline-block; margin-top: 10px;
            color: #00d4ff; text-decoration: none;
            font-size: 14px; font-weight: 600;
        }
        .back-link:hover { opacity: 0.75; }
    </style>
</head>
<body>

<!-- Dark Background -->
<div class="bg">
    <div class="bubble"></div>
    <div class="bubble"></div>
    <div class="bubble"></div>
    <div class="bubble"></div>
    <div class="bubble"></div>
</div>

<!-- Floating Cylinder Icons -->
<div class="cyl-float">🫁</div>
<div class="cyl-float">⚗️</div>
<div class="cyl-float">🚚</div>
<div class="cyl-float">📦</div>

<!-- Navbar with Home + Logout -->
<nav class="navbar">
    <div class="nav-logo">
        <div class="logo-box">🚚</div>
        <span>Order Tracking</span>
    </div>
    <div class="nav-right">
        <a class="nav-btn" href="myBookings.jsp">📦 My Bookings</a>
        <a class="nav-btn blue" href="home.jsp">🏠 Home</a>
        <a class="nav-btn red" href="logout.jsp">Logout</a>
    </div>
</nav>

<div class="container">

    <!-- Booking Info Card -->
    <div class="card">
        <div class="card-header">
            <div class="card-icon"><%= icon %></div>
            <div>
                <h2>Track Order #<%= bookingId %>
                    <span class="status-badge"><%= trackingStatus %></span>
                </h2>
                <p>Real-time delivery tracking for <%= username %></p>
            </div>
        </div>

        <!-- Progress Bar -->
        <div class="progress-section">
            <div class="progress-label">
                <span>📊 Delivery Progress</span>
                <span><b><%= step * 20 %>%</b> Complete</span>
            </div>
            <div class="progress-bar">
                <div class="progress-fill"
                     style="width:<%= step * 20 %>%"></div>
            </div>
        </div>

        <!-- Info Grid -->
        <div class="info-grid">
            <div class="info-item">
                <%= icon %> Cylinder Type
                <span><%= cylinderType %> (<%= size %>)</span>
            </div>
            <div class="info-item">
                💰 Total Amount
                <span>₹<%= (int)totalPrice %></span>
            </div>
            <div class="info-item">
                📅 Start Date
                <span><%= startDate %></span>
            </div>
            <div class="info-item">
                📅 End Date
                <span><%= endDate %></span>
            </div>
        </div>
        <div class="info-full">
            📍 Delivery Address
            <span><%= deliveryAddress %></span>
        </div>
    </div>

    <!-- Timeline Card -->
    <div class="card">
        <div class="section-title">🗓️ Delivery Timeline</div>

        <!-- Step 1 -->
        <div class="step-row">
            <div class="step-left">
                <div class="step-circle done">✓</div>
                <div class="step-line <%= step>=2?"line-done":"" %>"></div>
            </div>
            <div class="step-content">
                <div class="step-title title-done">Order Placed</div>
                <div class="step-desc">Your booking has been received</div>
            </div>
        </div>

        <!-- Step 2 -->
        <div class="step-row">
            <div class="step-left">
                <div class="step-circle <%= step>=2?"done":step==1?"active":"pending" %>">
                    <%= step>=2?"✓":"2" %>
                </div>
                <div class="step-line <%= step>=3?"line-done":"" %>"></div>
            </div>
            <div class="step-content">
                <div class="step-title <%= step>=2?"title-done":step==1?"title-active":"title-pending" %>">
                    Confirmed
                </div>
                <div class="step-desc">Booking confirmed by admin</div>
            </div>
        </div>

        <!-- Step 3 -->
        <div class="step-row">
            <div class="step-left">
                <div class="step-circle <%= step>=3?"done":step==2?"active":"pending" %>">
                    <%= step>=3?"✓":"3" %>
                </div>
                <div class="step-line <%= step>=4?"line-done":"" %>"></div>
            </div>
            <div class="step-content">
                <div class="step-title <%= step>=3?"title-done":step==2?"title-active":"title-pending" %>">
                    Dispatched
                </div>
                <div class="step-desc">Cylinder is on the way to you 🚚</div>
            </div>
        </div>

        <!-- Step 4 -->
        <div class="step-row">
            <div class="step-left">
                <div class="step-circle <%= step>=4?"done":step==3?"active":"pending" %>">
                    <%= step>=4?"✓":"4" %>
                </div>
                <div class="step-line <%= step>=5?"line-done":"" %>"></div>
            </div>
            <div class="step-content">
                <div class="step-title <%= step>=4?"title-done":step==3?"title-active":"title-pending" %>">
                    Delivered
                </div>
                <div class="step-desc">Cylinder delivered to your address ✅</div>
            </div>
        </div>

        <!-- Step 5 -->
        <div class="step-row">
            <div class="step-left">
                <div class="step-circle <%= step>=5?"done":step==4?"active":"pending" %>">
                    <%= step>=5?"✓":"5" %>
                </div>
            </div>
            <div class="step-content">
                <div class="step-title <%= step>=5?"title-done":step==4?"title-active":"title-pending" %>">
                    Returned
                </div>
                <div class="step-desc">Cylinder returned successfully 🎉</div>
            </div>
        </div>
    </div>

    <!-- Google Maps Card -->
    <div class="card">
        <div class="section-title">🗺️ Delivery Location</div>
        <div class="info-full" style="margin-bottom:18px;">
            📍 Address
            <span><%= deliveryAddress %></span>
        </div>
        <a class="map-btn" target="_blank"
           href="https://www.google.com/maps/search/<%=
               java.net.URLEncoder.encode(deliveryAddress, "UTF-8") %>">
            🗺️ Open in Google Maps
        </a>
    </div>

    <a class="back-link" href="myBookings.jsp">
        ← Back to My Bookings
    </a>

</div>
</body>
</html>