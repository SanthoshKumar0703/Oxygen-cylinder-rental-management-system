<%@ page import="java.sql.*" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String username = (String) session.getAttribute("username");
    if(username == null){ response.sendRedirect("login.jsp"); return; }

    String suggestedPrice = "";
    String suggestion = "";
    String savingsMsg = "";
    String cylinderType = request.getParameter("cylinderType");
    String days = request.getParameter("days");

    if(cylinderType != null && days != null && !days.isEmpty()){
        int numDays = Integer.parseInt(days);
        double basePrice = 0;

        if(cylinderType.equals("Medical-Portable"))    basePrice = 35;
        if(cylinderType.equals("Medical-Small"))       basePrice = 50;
        if(cylinderType.equals("Medical-Medium"))      basePrice = 80;
        if(cylinderType.equals("Medical-Large"))       basePrice = 120;
        if(cylinderType.equals("Medical-ExtraLarge"))  basePrice = 150;
        if(cylinderType.equals("Medical-Jumbo"))       basePrice = 200;
        if(cylinderType.equals("Industrial-Portable")) basePrice = 30;
        if(cylinderType.equals("Industrial-Small"))    basePrice = 40;
        if(cylinderType.equals("Industrial-Medium"))   basePrice = 70;
        if(cylinderType.equals("Industrial-Large"))    basePrice = 100;
        if(cylinderType.equals("Industrial-ExtraLarge")) basePrice = 130;

        double discount = 0;
        String discountLabel = "";
        if(numDays >= 30){
            discount = 0.20; discountLabel = "20% Monthly Discount";
            suggestion = "🎉 Best Deal! 20% long-term discount applied!";
        } else if(numDays >= 14){
            discount = 0.10; discountLabel = "10% Bi-weekly Discount";
            suggestion = "✅ Great! 10% two-week discount applied!";
        } else if(numDays >= 7){
            discount = 0.05; discountLabel = "5% Weekly Discount";
            suggestion = "👍 5% weekly discount applied!";
        } else {
            suggestion = "💡 Book 7+ days to unlock discounts!";
        }

        double dailyPrice = basePrice * (1 - discount);
        double total = dailyPrice * numDays;
        double savings = (basePrice * numDays) - total;

        suggestedPrice = String.format("%.0f", dailyPrice);
        savingsMsg = savings > 0 ?
            "You save ₹" + String.format("%.0f", savings) + "!" : "";
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>AI Price Suggester - OxyRental</title>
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
            background: linear-gradient(135deg,
                #0a0a1a 0%, #1a0a2e 50%, #0a1628 100%);
        }
        .bubble {
            position: absolute; border-radius: 50%;
            background: rgba(111,66,193,0.07);
            animation: float 10s infinite ease-in-out;
        }
        .bubble:nth-child(1){width:150px;height:150px;left:5%;top:10%;animation-delay:0s;}
        .bubble:nth-child(2){width:200px;height:200px;left:78%;top:5%;animation-delay:2s;}
        .bubble:nth-child(3){width:100px;height:100px;left:40%;top:70%;animation-delay:4s;}
        .bubble:nth-child(4){width:130px;height:130px;left:18%;top:60%;animation-delay:1s;}
        .bubble:nth-child(5){width:80px;height:80px;left:70%;top:75%;animation-delay:3s;}
        @keyframes float {
            0%,100%{transform:translateY(0);opacity:0.4;}
            50%{transform:translateY(-25px);opacity:0.8;}
        }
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
            0%,100%{transform:translateY(0);}
            50%{transform:translateY(-30px);}
        }
        /* Navbar */
        .navbar {
            position: relative; z-index: 100;
            display: flex; justify-content: space-between;
            align-items: center; padding: 15px 35px;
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
            background: linear-gradient(135deg, #6f42c1, #9b59b6);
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
        /* Main Content */
        .content {
            position: relative; z-index: 10;
            display: flex; justify-content: center;
            align-items: flex-start; padding: 40px 20px;
            gap: 25px; flex-wrap: wrap;
        }
        /* Card */
        .card {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.09);
            border-radius: 20px; padding: 35px;
            width: 460px;
            backdrop-filter: blur(15px);
            animation: slideUp 0.5s ease;
        }
        @keyframes slideUp {
            from{opacity:0;transform:translateY(30px);}
            to{opacity:1;transform:translateY(0);}
        }
        .card-header { text-align: center; margin-bottom: 28px; }
        .ai-badge {
            display: inline-block;
            background: linear-gradient(135deg, #6f42c1, #9b59b6);
            color: white; padding: 5px 16px;
            border-radius: 20px; font-size: 12px;
            font-weight: 700; margin-bottom: 14px;
        }
        .card-header h2 {
            font-size: 26px; font-weight: 800; color: white;
            margin-bottom: 6px;
        }
        .card-header p { color: rgba(255,255,255,0.45); font-size: 14px; }
        label {
            display: block; font-size: 13px; font-weight: 700;
            color: rgba(255,255,255,0.65); margin-bottom: 8px;
            text-transform: uppercase; letter-spacing: 0.5px;
        }
        select, input {
            width: 100%; padding: 13px 16px; margin-bottom: 20px;
            background: rgba(255,255,255,0.07);
            border: 1px solid rgba(255,255,255,0.12);
            border-radius: 10px; color: white;
            font-size: 14px; transition: all 0.3s;
        }
        select option { background: #1a1a2e; color: white; }
        select:focus, input:focus {
            outline: none; border-color: #6f42c1;
            background: rgba(111,66,193,0.1);
            box-shadow: 0 0 0 3px rgba(111,66,193,0.15);
        }
        input::placeholder { color: rgba(255,255,255,0.3); }
        .submit-btn {
            width: 100%; padding: 15px;
            background: linear-gradient(135deg, #6f42c1, #9b59b6);
            color: white; border: none; border-radius: 12px;
            font-size: 16px; font-weight: 700; cursor: pointer;
            transition: all 0.3s;
            box-shadow: 0 5px 20px rgba(111,66,193,0.4);
        }
        .submit-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 30px rgba(111,66,193,0.5);
        }
        /* Result Card */
        .result-card {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.09);
            border-radius: 20px; padding: 30px;
            width: 380px;
            backdrop-filter: blur(15px);
            animation: slideUp 0.6s ease;
        }
        .result-header { text-align: center; margin-bottom: 22px; }
        .result-header h3 {
            font-size: 18px; font-weight: 700;
            color: rgba(255,255,255,0.7); margin-bottom: 15px;
        }
        .price-display {
            background: linear-gradient(135deg,
                rgba(111,66,193,0.2), rgba(44,123,229,0.2));
            border: 1px solid rgba(111,66,193,0.3);
            border-radius: 16px; padding: 25px;
            text-align: center; margin-bottom: 18px;
        }
        .price-display .daily {
            font-size: 42px; font-weight: 900;
            background: linear-gradient(135deg, #9b59b6, #00d4ff);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .price-display .per-day {
            color: rgba(255,255,255,0.4); font-size: 14px;
        }
        .price-display .total {
            font-size: 18px; font-weight: 700;
            color: white; margin-top: 10px;
        }
        .savings-badge {
            display: inline-block;
            background: rgba(40,167,69,0.2);
            border: 1px solid rgba(40,167,69,0.4);
            color: #28a745; padding: 6px 18px;
            border-radius: 20px; font-size: 14px;
            font-weight: 700; margin: 10px 0;
        }
        .suggestion-box {
            background: rgba(111,66,193,0.1);
            border: 1px solid rgba(111,66,193,0.25);
            border-radius: 12px; padding: 15px;
            color: rgba(255,255,255,0.8);
            font-size: 14px; margin-bottom: 18px;
            text-align: center;
        }
        /* Discount Info Cards */
        .discount-grid {
            display: grid; grid-template-columns: 1fr 1fr 1fr;
            gap: 10px; margin-bottom: 20px;
        }
        .discount-item {
            background: rgba(255,255,255,0.04);
            border: 1px solid rgba(255,255,255,0.07);
            border-radius: 10px; padding: 12px 8px;
            text-align: center;
        }
        .discount-item .pct {
            font-size: 20px; font-weight: 800;
            background: linear-gradient(135deg, #6f42c1, #00d4ff);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .discount-item .days-label {
            font-size: 11px; color: rgba(255,255,255,0.4);
            margin-top: 3px;
        }
        .book-now-btn {
            display: block; width: 100%; padding: 14px;
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            color: white; text-decoration: none;
            border-radius: 12px; text-align: center;
            font-weight: 700; font-size: 15px;
            transition: all 0.3s;
            box-shadow: 0 5px 15px rgba(44,123,229,0.4);
        }
        .book-now-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(44,123,229,0.5);
        }
        .back-link {
            display: block; text-align: center;
            margin-top: 15px; color: #9b59b6;
            text-decoration: none; font-size: 14px;
        }
        /* Tips Card */
        .tips-card {
            background: rgba(255,255,255,0.04);
            border: 1px solid rgba(255,255,255,0.07);
            border-radius: 14px; padding: 20px;
            margin-top: 20px;
        }
        .tips-card h4 {
            font-size: 14px; font-weight: 700;
            color: rgba(255,255,255,0.6);
            margin-bottom: 12px;
            text-transform: uppercase; letter-spacing: 0.5px;
        }
        .tip-item {
            display: flex; gap: 10px; align-items: flex-start;
            margin-bottom: 8px; font-size: 13px;
            color: rgba(255,255,255,0.55);
        }
    </style>
</head>
<body>

<div class="bg">
    <div class="bubble"></div>
    <div class="bubble"></div>
    <div class="bubble"></div>
    <div class="bubble"></div>
    <div class="bubble"></div>
</div>

<div class="cyl-float">💡</div>
<div class="cyl-float">🫁</div>
<div class="cyl-float">💰</div>

<!-- Navbar -->
<nav class="navbar">
    <div class="nav-logo">
        <div class="logo-box">💡</div>
        <span>AI Price Suggester</span>
    </div>
    <div class="nav-right">
        <a class="nav-btn blue" href="home.jsp">🏠 Home</a>
        <a class="nav-btn" href="chatbot.jsp">🤖 Chat</a>
        <a class="nav-btn" href="myBookings.jsp">📦 Bookings</a>
    </div>
</nav>

<div class="content">

    <!-- Input Card -->
    <div class="card">
        <div class="card-header">
            <div class="ai-badge">🤖 AI Powered</div>
            <h2>Smart Price Suggester</h2>
            <p>Get the best price recommendation for your rental</p>
        </div>

        <form method="get" action="priceSuggester.jsp">
            <label>Cylinder Type & Size</label>
            <select name="cylinderType">
                <optgroup label="🏥 Medical Cylinders">
                    <option value="Medical-Portable"
                        <%= "Medical-Portable".equals(cylinderType)?"selected":"" %>>
                        🫁 Medical — Portable (₹35/day)</option>
                    <option value="Medical-Small"
                        <%= "Medical-Small".equals(cylinderType)?"selected":"" %>>
                        🫁 Medical — Small (₹50/day)</option>
                    <option value="Medical-Medium"
                        <%= "Medical-Medium".equals(cylinderType)?"selected":"" %>>
                        🫁 Medical — Medium (₹80/day)</option>
                    <option value="Medical-Large"
                        <%= "Medical-Large".equals(cylinderType)?"selected":"" %>>
                        🫁 Medical — Large (₹120/day)</option>
                    <option value="Medical-ExtraLarge"
                        <%= "Medical-ExtraLarge".equals(cylinderType)?"selected":"" %>>
                        🫁 Medical — Extra Large (₹150/day)</option>
                    <option value="Medical-Jumbo"
                        <%= "Medical-Jumbo".equals(cylinderType)?"selected":"" %>>
                        🫁 Medical — Jumbo (₹200/day)</option>
                </optgroup>
                <optgroup label="⚙️ Industrial Cylinders">
                    <option value="Industrial-Portable"
                        <%= "Industrial-Portable".equals(cylinderType)?"selected":"" %>>
                        ⚙️ Industrial — Portable (₹30/day)</option>
                    <option value="Industrial-Small"
                        <%= "Industrial-Small".equals(cylinderType)?"selected":"" %>>
                        ⚙️ Industrial — Small (₹40/day)</option>
                    <option value="Industrial-Medium"
                        <%= "Industrial-Medium".equals(cylinderType)?"selected":"" %>>
                        ⚙️ Industrial — Medium (₹70/day)</option>
                    <option value="Industrial-Large"
                        <%= "Industrial-Large".equals(cylinderType)?"selected":"" %>>
                        ⚙️ Industrial — Large (₹100/day)</option>
                    <option value="Industrial-ExtraLarge"
                        <%= "Industrial-ExtraLarge".equals(cylinderType)?"selected":"" %>>
                        ⚙️ Industrial — Extra Large (₹130/day)</option>
                </optgroup>
            </select>

            <label>Number of Days</label>
            <input type="number" name="days" min="1" max="365"
                   value="<%= days != null ? days : "" %>"
                   placeholder="Enter number of rental days" required>

            <button type="submit" class="submit-btn">
                🤖 Get AI Price Suggestion
            </button>
        </form>

        <!-- Discount Info -->
        <div class="tips-card">
            <h4>🎉 Available Discounts</h4>
            <div class="discount-grid">
                <div class="discount-item">
                    <div class="pct">5%</div>
                    <div class="days-label">7+ days</div>
                </div>
                <div class="discount-item">
                    <div class="pct">10%</div>
                    <div class="days-label">14+ days</div>
                </div>
                <div class="discount-item">
                    <div class="pct">20%</div>
                    <div class="days-label">30+ days</div>
                </div>
            </div>
            <div class="tip-item">💡 Longer rental = bigger savings!</div>
            <div class="tip-item">🚚 Free delivery included in all plans</div>
            <div class="tip-item">✅ No hidden charges</div>
        </div>

        <a class="back-link" href="home.jsp">← Back to Home</a>
    </div>

    <!-- Result Card -->
    <% if(!suggestedPrice.isEmpty()){ %>
    <div class="result-card">
        <div class="result-header">
            <h3>🤖 AI Recommendation</h3>
            <div class="price-display">
                <div class="daily">₹<%= suggestedPrice %></div>
                <div class="per-day">per day</div>
                <div class="total">
                    Total: ₹<%= Integer.parseInt(suggestedPrice) *
                        Integer.parseInt(days) %>
                    for <%= days %> days
                </div>
                <% if(!savingsMsg.isEmpty()){ %>
                <div class="savings-badge">💰 <%= savingsMsg %></div>
                <% } %>
            </div>

            <div class="suggestion-box"><%= suggestion %></div>

            <div style="margin-bottom:15px; font-size:13px;
                        color:rgba(255,255,255,0.5); text-align:left;">
                <div style="margin-bottom:6px;">
                    📦 Cylinder: <b style="color:white;"><%= cylinderType.replace("-"," ") %></b>
                </div>
                <div style="margin-bottom:6px;">
                    📅 Duration: <b style="color:white;"><%= days %> days</b>
                </div>
                <div>
                    💰 Daily Rate: <b style="color:#9b59b6;">₹<%= suggestedPrice %>/day</b>
                </div>
            </div>

            <a class="book-now-btn" href="home.jsp">
                🫁 Browse & Book Now →
            </a>
        </div>
    </div>
    <% } %>

</div>
</body>
</html>