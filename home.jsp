<%@ page import="java.sql.*" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String username = (String) session.getAttribute("username");
    if(username == null){ response.sendRedirect("login.jsp"); return; }
    int totalBookings = 0;
    double totalSpent = 0;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/oxygen_db","root","");
        Integer userId = (Integer) session.getAttribute("userId");
        PreparedStatement ps = con.prepareStatement(
            "SELECT COUNT(*) as cnt, COALESCE(SUM(total_price),0) as spent " +
            "FROM bookings WHERE user_id=?");
        ps.setInt(1, userId);
        ResultSet rs = ps.executeQuery();
        if(rs.next()){
            totalBookings = rs.getInt("cnt");
            totalSpent = rs.getDouble("spent");
        }
        con.close();
    } catch(Exception e){}
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Home - OxyRental</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: #0a0a1a; color: white;
            min-height: 100vh; overflow-x: hidden;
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
        .bubble:nth-child(5){width:100px;height:100px;left:70%;top:50%;animation-delay:3s;}
        .bubble:nth-child(6){width:60px;height:60px;left:35%;top:25%;animation-delay:5s;}
        @keyframes float {
            0%,100%{transform:translateY(0) rotate(0deg);opacity:0.4;}
            50%{transform:translateY(-30px) rotate(180deg);opacity:0.8;}
        }
        .cyl-float {
            position: fixed; font-size: 40px;
            opacity: 0.06; z-index: 1;
            animation: floatCyl 12s infinite ease-in-out;
            pointer-events: none;
        }
        .cyl-float:nth-child(1){left:3%;top:20%;animation-delay:0s;font-size:50px;}
        .cyl-float:nth-child(2){left:90%;top:15%;animation-delay:3s;font-size:35px;}
        .cyl-float:nth-child(3){left:15%;top:75%;animation-delay:6s;font-size:45px;}
        .cyl-float:nth-child(4){left:80%;top:70%;animation-delay:2s;font-size:30px;}
        .cyl-float:nth-child(5){left:50%;top:85%;animation-delay:4s;font-size:55px;}
        .cyl-float:nth-child(6){left:65%;top:35%;animation-delay:7s;font-size:38px;}
        .cyl-float:nth-child(7){left:25%;top:45%;animation-delay:5s;font-size:42px;}
        @keyframes floatCyl {
            0%,100%{transform:translateY(0) scale(1);}
            50%{transform:translateY(-40px) scale(1.1);}
        }
        /* Navbar */
        .navbar {
            position: relative; z-index: 100;
            display: flex; justify-content: space-between;
            align-items: center; padding: 18px 40px;
            background: rgba(255,255,255,0.03);
            backdrop-filter: blur(15px);
            border-bottom: 1px solid rgba(255,255,255,0.07);
        }
        .nav-logo {
            display: flex; align-items: center; gap: 10px;
            font-size: 18px; font-weight: bold;
        }
        .logo-box {
            width: 38px; height: 38px;
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            border-radius: 10px; display: flex;
            align-items: center; justify-content: center;
            font-size: 20px;
        }
        .nav-right { display: flex; gap: 10px; align-items: center; }
        .nav-btn {
            padding: 8px 16px; border-radius: 20px;
            text-decoration: none; font-size: 13px;
            font-weight: 600; transition: all 0.3s;
            border: 1px solid rgba(255,255,255,0.15);
            color: rgba(255,255,255,0.8);
            background: rgba(255,255,255,0.05);
        }
        .nav-btn:hover { background: rgba(255,255,255,0.12); color: white; }
        .nav-btn.active {
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            border-color: transparent; color: white;
        }
        .nav-btn.red {
            background: rgba(231,76,60,0.15);
            border-color: rgba(231,76,60,0.3);
            color: #ff6b6b;
        }
        /* Hero */
        .hero {
            position: relative; z-index: 10;
            text-align: center; padding: 70px 40px 50px;
        }
        .hero-badge {
            display: inline-block;
            background: rgba(44,123,229,0.2);
            border: 1px solid rgba(44,123,229,0.4);
            color: #00d4ff; padding: 7px 18px;
            border-radius: 30px; font-size: 13px;
            margin-bottom: 20px;
            animation: fadeIn 0.8s ease;
        }
        .hero h1 {
            font-size: 52px; font-weight: 800;
            line-height: 1.2; margin-bottom: 15px;
            animation: fadeIn 1s ease;
        }
        .hero h1 span {
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .hero p {
            color: rgba(255,255,255,0.55);
            font-size: 17px; margin-bottom: 40px;
            animation: fadeIn 1.2s ease;
        }
        @keyframes fadeIn {
            from{opacity:0;transform:translateY(20px);}
            to{opacity:1;transform:translateY(0);}
        }
        /* Stats */
        .stats {
            display: flex; justify-content: center;
            gap: 20px; margin-bottom: 45px; flex-wrap: wrap;
        }
        .stat-card {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.08);
            border-radius: 14px; padding: 20px 30px;
            text-align: center; min-width: 130px;
            transition: all 0.3s;
        }
        .stat-card:hover {
            transform: translateY(-5px);
            border-color: rgba(44,123,229,0.4);
            background: rgba(44,123,229,0.1);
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
        /* Action Buttons */
        .action-buttons {
            display: flex; gap: 15px;
            justify-content: center; flex-wrap: wrap;
            margin-bottom: 30px;
        }
        .action-btn {
            padding: 16px 28px; border-radius: 50px;
            text-decoration: none; font-size: 15px;
            font-weight: 700; transition: all 0.3s;
            display: flex; align-items: center; gap: 8px;
            cursor: pointer; border: none;
        }
        .btn-blue {
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            color: white;
            box-shadow: 0 5px 20px rgba(44,123,229,0.4);
        }
        .btn-blue:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 30px rgba(44,123,229,0.5);
        }
        .btn-outline {
            background: rgba(255,255,255,0.06);
            border: 1px solid rgba(255,255,255,0.15) !important;
            color: white;
        }
        .btn-outline:hover {
            background: rgba(255,255,255,0.12);
            transform: translateY(-3px);
        }
        .btn-green {
            background: linear-gradient(135deg, #28a745, #20c997);
            color: white;
            box-shadow: 0 5px 20px rgba(40,167,69,0.3);
        }
        .btn-green:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 30px rgba(40,167,69,0.4);
        }
        .btn-purple {
            background: linear-gradient(135deg, #6f42c1, #9b59b6);
            color: white;
            box-shadow: 0 5px 20px rgba(111,66,193,0.4);
            text-decoration: none;
        }
        .btn-purple:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 30px rgba(111,66,193,0.5);
        }
        .btn-chat {
            background: linear-gradient(135deg, #e74c3c, #c0392b);
            color: white;
            box-shadow: 0 5px 20px rgba(231,76,60,0.4);
            text-decoration: none;
        }
        .btn-chat:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 30px rgba(231,76,60,0.5);
        }
        /* Sections */
        .section {
            position: relative; z-index: 10;
            padding: 0 40px 60px; display: none;
        }
        .section.active { display: block; }
        .section-header {
            text-align: center; margin-bottom: 35px;
        }
        .section-header h2 { font-size: 32px; font-weight: 700; }
        .section-header h2 span {
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .section-header p {
            color: rgba(255,255,255,0.4); margin-top: 8px;
        }
        /* Filter Tabs */
        .filter-tabs {
            display: flex; justify-content: center;
            gap: 10px; margin-bottom: 30px; flex-wrap: wrap;
        }
        .filter-tab {
            padding: 8px 22px; border-radius: 25px;
            border: 1px solid rgba(255,255,255,0.15);
            background: rgba(255,255,255,0.05);
            color: rgba(255,255,255,0.6);
            cursor: pointer; font-size: 14px;
            transition: all 0.3s;
        }
        .filter-tab.active, .filter-tab:hover {
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            border-color: transparent; color: white;
        }
        /* Cylinders Grid */
        .cylinders-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
            gap: 20px; max-width: 1200px; margin: 0 auto;
        }
        .cyl-card {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.08);
            border-radius: 16px; padding: 25px 20px;
            text-align: center; transition: all 0.3s;
            position: relative; overflow: hidden;
        }
        .cyl-card::before {
            content: ''; position: absolute;
            top: 0; left: 0; right: 0; height: 3px;
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
        }
        .cyl-card:hover {
            transform: translateY(-8px);
            border-color: rgba(44,123,229,0.4);
            box-shadow: 0 20px 40px rgba(44,123,229,0.15);
        }
        .cyl-card.rented { opacity: 0.6; }
        .cyl-card.rented::before {
            background: linear-gradient(135deg, #e74c3c, #c0392b);
        }
        .cyl-icon { font-size: 52px; margin-bottom: 12px; }
        .cyl-type {
            font-size: 11px; font-weight: 700;
            text-transform: uppercase; letter-spacing: 1px;
            color: #00d4ff; margin-bottom: 6px;
        }
        .cyl-name { font-size: 18px; font-weight: 700; margin-bottom: 4px; }
        .cyl-price {
            font-size: 22px; font-weight: 800;
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin: 10px 0;
        }
        .cyl-price small {
            font-size: 13px;
            -webkit-text-fill-color: rgba(255,255,255,0.4);
        }
        .badge {
            display: inline-block; padding: 4px 14px;
            border-radius: 20px; font-size: 12px;
            font-weight: 700; margin-bottom: 15px;
        }
        .badge-available {
            background: rgba(40,167,69,0.2); color: #28a745;
            border: 1px solid rgba(40,167,69,0.3);
        }
        .badge-rented {
            background: rgba(231,76,60,0.2); color: #e74c3c;
            border: 1px solid rgba(231,76,60,0.3);
        }
        .book-btn {
            display: block; width: 100%;
            padding: 11px; border-radius: 25px;
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            color: white; text-decoration: none;
            font-weight: 700; font-size: 14px;
            transition: all 0.3s; border: none; cursor: pointer;
        }
        .book-btn:hover { transform: scale(1.03); }
        .book-btn.disabled {
            background: rgba(255,255,255,0.1);
            color: rgba(255,255,255,0.3); cursor: not-allowed;
        }
        /* Shops */
        .shops-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 20px; max-width: 1200px; margin: 0 auto 30px;
        }
        .shop-card {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.08);
            border-radius: 16px; padding: 22px;
            transition: all 0.3s; position: relative; overflow: hidden;
        }
        .shop-card::before {
            content: ''; position: absolute;
            top: 0; left: 0; right: 0; height: 3px;
            background: linear-gradient(135deg, #28a745, #20c997);
        }
        .shop-card:hover {
            transform: translateY(-5px);
            border-color: rgba(40,167,69,0.3);
            box-shadow: 0 15px 35px rgba(40,167,69,0.1);
        }
        .shop-icon { font-size: 36px; margin-bottom: 12px; }
        .shop-name { font-size: 17px; font-weight: 700; margin-bottom: 8px; }
        .shop-detail {
            color: rgba(255,255,255,0.5); font-size: 13px;
            margin-bottom: 5px; display: flex; gap: 8px;
        }
        .shop-timing {
            display: inline-block; margin: 10px 0;
            background: rgba(40,167,69,0.15);
            border: 1px solid rgba(40,167,69,0.3);
            color: #28a745; padding: 3px 12px;
            border-radius: 20px; font-size: 12px;
        }
        .map-link {
            display: block; width: 100%; padding: 10px;
            background: linear-gradient(135deg, #4285F4, #34a853);
            color: white; text-decoration: none;
            border-radius: 10px; text-align: center;
            font-weight: 700; font-size: 13px;
            margin-top: 12px; transition: all 0.3s;
        }
        .map-link:hover { transform: scale(1.02); }
        .map-container {
            max-width: 1200px; margin: 0 auto;
            border-radius: 16px; overflow: hidden;
            border: 1px solid rgba(255,255,255,0.08);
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
    <div class="bubble"></div>
    <div class="bubble"></div>
</div>

<!-- Floating Cylinder Icons -->
<div class="cyl-float">🫁</div>
<div class="cyl-float">⚗️</div>
<div class="cyl-float">🫁</div>
<div class="cyl-float">💨</div>
<div class="cyl-float">🫁</div>
<div class="cyl-float">⚗️</div>
<div class="cyl-float">💊</div>

<!-- Navbar -->
<nav class="navbar">
    <div class="nav-logo">
        <div class="logo-box">🫁</div>
        <span>OxyRental</span>
    </div>
    <div class="nav-right">
        <a class="nav-btn" href="myBookings.jsp">📦 My Bookings</a>
        <a class="nav-btn red" href="logout.jsp">Logout</a>
    </div>
</nav>

<!-- Hero Section -->
<section class="hero">
    <div class="hero-badge">🏥 Oxygen Cylinder Rental Platform</div>
    <h1>Welcome back,<br><span><%= username %>! 👋</span></h1>
    <p>Your trusted source for medical & industrial oxygen cylinders</p>

    <!-- Stats -->
    <div class="stats">
        <div class="stat-card">
            <h3><%= totalBookings %></h3>
            <p>My Bookings</p>
        </div>
        <div class="stat-card">
            <h3>₹<%= (int)totalSpent %></h3>
            <p>Total Spent</p>
        </div>
        <div class="stat-card">
            <h3>24/7</h3>
            <p>Support</p>
        </div>
        <div class="stat-card">
            <h3>100%</h3>
            <p>Trusted</p>
        </div>
    </div>

    <!-- Action Buttons -->
    <div class="action-buttons">
        <button class="action-btn btn-blue"
                onclick="showSection('cylinders')">
            🫁 Browse Cylinders
        </button>
        <button class="action-btn btn-green"
                onclick="showSection('shops')">
            🏪 Nearby Shops
        </button>
        <a class="action-btn btn-outline" href="myBookings.jsp">
            📦 My Bookings
        </a>
        <a class="action-btn btn-purple" href="priceSuggester.jsp">
            💡 Price Suggester
        </a>
        <a class="action-btn btn-chat" href="chatbot.jsp">
            🤖 AI Chat
        </a>
    </div>
</section>

<!-- Cylinders Section -->
<section class="section" id="cylinders">
    <div class="section-header">
        <h2>Available <span>Cylinders</span></h2>
        <p>Choose from our wide range of medical and industrial cylinders</p>
    </div>

    <div class="filter-tabs">
        <div class="filter-tab active" onclick="filterCyl('all',this)">
            🫁 All Cylinders
        </div>
        <div class="filter-tab" onclick="filterCyl('Medical',this)">
            🏥 Medical
        </div>
        <div class="filter-tab" onclick="filterCyl('Industrial',this)">
            ⚙️ Industrial
        </div>
        <div class="filter-tab" onclick="filterCyl('Available',this)">
            ✅ Available Only
        </div>
    </div>

    <div class="cylinders-grid" id="cylGrid">
        <%
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con2 = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/oxygen_db","root","");
            ResultSet rs2 = con2.prepareStatement(
                "SELECT * FROM cylinders ORDER BY cylinder_type, size").executeQuery();
            while(rs2.next()){
                String type = rs2.getString("cylinder_type");
                String size = rs2.getString("size");
                double price = rs2.getDouble("price_per_day");
                String status = rs2.getString("status");
                int id = rs2.getInt("id");
                boolean avail = status.equals("Available");
                String cylIcon = type.equals("Medical") ? "🫁" : "⚗️";
        %>
        <div class="cyl-card <%= avail?"":"rented" %>"
             data-type="<%= type %>"
             data-status="<%= status %>">
            <div class="cyl-icon"><%= cylIcon %></div>
            <div class="cyl-type"><%= type %></div>
            <div class="cyl-name"><%= size %></div>
            <div class="cyl-price">
                ₹<%= (int)price %><small>/day</small>
            </div>
            <span class="badge <%= avail?"badge-available":"badge-rented" %>">
                <%= avail ? "✅ Available" : "❌ Rented" %>
            </span><br>
            <% if(avail){ %>
            <a class="book-btn"
               href="booking.jsp?cid=<%= id %>&price=<%= price %>">
                Book Now →
            </a>
            <% } else { %>
            <button class="book-btn disabled" disabled>
                Not Available
            </button>
            <% } %>
        </div>
        <%
            }
            con2.close();
        } catch(Exception e){
            out.println("Error: " + e.getMessage());
        }
        %>
    </div>
</section>
    
<!-- Nearby Shops Section -->
<section class="section" id="shops">
    <div class="section-header">
        <h2>Nearby <span>Rental Shops</span></h2>
        <p>Find oxygen cylinder rental shops near you across Tamil Nadu</p>
    </div>

    <div class="shops-grid">
        <%
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con3 = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/oxygen_db","root","");
            ResultSet rs3 = con3.prepareStatement(
                "SELECT * FROM shops ORDER BY shop_name").executeQuery();
            while(rs3.next()){
                double lat = rs3.getDouble("latitude");
                double lng = rs3.getDouble("longitude");
        %>
        <div class="shop-card">
            <div class="shop-icon">🏪</div>
            <div class="shop-name">
                <%= rs3.getString("shop_name") %>
            </div>
            <div class="shop-detail">
                📍 <%= rs3.getString("address") %>
            </div>
            <div class="shop-detail">
                📞 <%= rs3.getString("phone") %>
            </div>
            <div class="shop-detail">
                🏙️ <%= rs3.getString("area") %>
            </div>
            <span class="shop-timing">
                🕐 <%= rs3.getString("timing") %>
            </span>
            <a class="map-link" target="_blank"
               href="https://www.google.com/maps?q=<%= lat %>,<%= lng %>">
                🗺️ Open in Google Maps
            </a>
        </div>
        <%
            }
            con3.close();
        } catch(Exception e){
            out.println("Error: " + e.getMessage());
        }
        %>
    </div>

    <!-- Embedded Map -->
    <div class="map-container">
        <iframe
            src="https://www.google.com/maps/embed?pb=!1m16!1m12!1m3!1d3153.0!2d80.2707!3d13.0827!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!2m1!1soxygen+cylinder+rental+Tamil+Nadu!5e0!3m2!1sen!2sin!4v1234567890"
            width="100%" height="420" style="border:0; display:block;"
            allowfullscreen="" loading="lazy">
        </iframe>
    </div>
</section>

<script>
    function showSection(name) {
        document.querySelectorAll('.section').forEach(function(s){
            s.classList.remove('active');
        });
        document.getElementById(name).classList.add('active');
        document.getElementById(name).scrollIntoView({behavior:'smooth'});
    }

    function filterCyl(type, el) {
        document.querySelectorAll('.filter-tab').forEach(function(t){
            t.classList.remove('active');
        });
        el.classList.add('active');
        document.querySelectorAll('.cyl-card').forEach(function(card){
            var cardType = card.getAttribute('data-type');
            var cardStatus = card.getAttribute('data-status');
            if(type === 'all'){
                card.style.display = 'block';
            } else if(type === 'Available'){
                card.style.display =
                    cardStatus === 'Available' ? 'block' : 'none';
            } else {
                card.style.display = cardType === type ? 'block' : 'none';
            }
        });
    }
</script>
</body>
</html>