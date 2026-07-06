<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String price = request.getParameter("price");
    String days = request.getParameter("days");
    String username = (String) session.getAttribute("username");
    if(username == null){
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
    <title>Booking Confirmed</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: Arial; background: #f0f4f8;
               display: flex; justify-content: center;
               align-items: center; height: 100vh; }
        .box { background: white; padding: 50px 40px;
               border-radius: 15px; text-align: center;
               box-shadow: 0 5px 20px rgba(0,0,0,0.1);
               width: 400px; }
        .tick { font-size: 70px; }
        h2 { color: #28a745; margin: 15px 0 10px; font-size: 26px; }
        .info { background: #f0f9f0; border-radius: 8px;
                padding: 20px; margin: 20px 0; }
        .info p { font-size: 16px; margin: 8px 0; color: #333; }
        .info span { font-weight: bold; color: #2c7be5; }
        .buttons { display: flex; gap: 10px; margin-top: 20px; }
        a.btn { flex: 1; padding: 12px; border-radius: 8px;
                text-decoration: none; font-size: 15px;
                text-align: center; }
        a.btn1 { background: #2c7be5; color: white; }
        a.btn2 { background: #28a745; color: white; }
        a.btn1:hover { background: #1a5dc8; }
        a.btn2:hover { background: #1e7e34; }
    </style>
</head>
<body>
<div class="box">
    <div class="tick">✅</div>
    <h2>Booking Confirmed!</h2>
    <p style="color:#666">Your oxygen cylinder has been booked successfully.</p>

    <div class="info">
        <p>👤 Customer: <span><%= username %></span></p>
        <p>📅 Duration: <span><%= days %> days</span></p>
        <p>💰 Total Amount: <span>₹<%= price %></span></p>
    </div>

    <div class="buttons">
        <a class="btn btn1" href="home.jsp">🏠 Home</a>
        <a class="btn btn2" href="myBookings.jsp">📦 My Bookings</a>
    </div>
</div>
</body>
</html>