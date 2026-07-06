<%@ page import="java.sql.*" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String adminUser = (String) session.getAttribute("adminUser");
    if(adminUser == null){
        response.sendRedirect("adminLogin.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: Arial; background: #f0f4f8; }
        .navbar { background: #e74c3c; color: white; padding: 15px 30px;
                  display: flex; justify-content: space-between; align-items: center; }
        .navbar h2 { font-size: 18px; }
        a.logout { color: white; text-decoration: none;
                   background: rgba(0,0,0,0.2);
                   padding: 8px 16px; border-radius: 5px; }
        .cards { display: flex; gap: 20px; padding: 25px; flex-wrap: wrap; }
        .card { background: white; padding: 22px; border-radius: 10px;
                flex: 1; min-width: 160px; text-align: center;
                box-shadow: 0 2px 8px rgba(0,0,0,0.1); }
        .card h1 { font-size: 38px; margin-bottom: 8px; }
        .card p { color: #666; font-size: 14px; }
        .c1 h1 { color: #2c7be5; }
        .c2 h1 { color: #28a745; }
        .c3 h1 { color: #e74c3c; }
        .c4 h1 { color: #f39c12; }
        .section { padding: 0 25px 30px; }
        .section h3 { color: #333; margin-bottom: 15px; font-size: 17px; }
        table { width: 100%; border-collapse: collapse; background: white;
                border-radius: 10px; overflow: hidden;
                box-shadow: 0 2px 8px rgba(0,0,0,0.1); }
        th { background: #e74c3c; color: white; padding: 12px;
             text-align: center; font-size: 13px; }
        td { padding: 10px; border-bottom: 1px solid #eee;
             text-align: center; font-size: 13px; }
        tr:hover { background: #fff5f5; }
        select { padding: 4px; border-radius: 4px;
                 font-size: 12px; border: 1px solid #ddd; }
        .update-btn { background: #28a745; color: white; border: none;
                      padding: 5px 10px; border-radius: 4px;
                      cursor: pointer; font-size: 12px; }
        .update-btn:hover { background: #1e7e34; }
    </style>
</head>
<body>

<div class="navbar">
    <h2>🛠️ Admin Dashboard — Oxygen Cylinder Rental</h2>
    <div>
        <a style="color:white; text-decoration:none; margin-right:10px;
                  background:rgba(255,255,255,0.2); padding:7px 14px;
                  border-radius:5px;" href="demandChart.jsp">
            📊 AI Analytics
        </a>
        <a class="logout" href="logout.jsp">Logout</a>
    </div>
</div>

<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/oxygen_db","root","");

        ResultSet r1 = con.prepareStatement(
            "SELECT COUNT(*) FROM users").executeQuery();
        r1.next(); int totalUsers = r1.getInt(1);

        ResultSet r2 = con.prepareStatement(
            "SELECT COUNT(*) FROM bookings").executeQuery();
        r2.next(); int totalBookings = r2.getInt(1);

        ResultSet r3 = con.prepareStatement(
            "SELECT COALESCE(SUM(amount),0) FROM payments").executeQuery();
        r3.next(); double totalRevenue = r3.getDouble(1);

        ResultSet r4 = con.prepareStatement(
            "SELECT COUNT(*) FROM cylinders WHERE status='Available'").executeQuery();
        r4.next(); int available = r4.getInt(1);
%>

<div class="cards">
    <div class="card c1"><h1><%= totalUsers %></h1><p>👥 Total Users</p></div>
    <div class="card c2"><h1><%= totalBookings %></h1><p>📦 Total Bookings</p></div>
    <div class="card c3"><h1>₹<%= totalRevenue %></h1><p>💰 Total Revenue</p></div>
    <div class="card c4"><h1><%= available %></h1><p>🫁 Available Cylinders</p></div>
</div>

<div class="section">
    <h3>📋 All Bookings</h3>
    <table>
        <tr>
            <th>ID</th><th>Customer</th><th>Cylinder</th>
            <th>Size</th><th>Start</th><th>End</th>
            <th>Days</th><th>Amount</th><th>Payment</th>
            <th>Tracking</th><th>Update Status</th>
        </tr>
        <%
            ResultSet rs = con.prepareStatement(
                "SELECT b.id, u.username, c.cylinder_type, c.size, " +
                "b.start_date, b.end_date, b.total_days, b.total_price, " +
                "b.tracking_status, p.payment_method " +
                "FROM bookings b " +
                "JOIN users u ON b.user_id=u.id " +
                "JOIN cylinders c ON b.cylinder_id=c.id " +
                "LEFT JOIN payments p ON p.booking_id=b.id " +
                "ORDER BY b.booking_date DESC").executeQuery();

            boolean hasData = false;
            while(rs.next()){
                hasData = true;
                String tracking = rs.getString("tracking_status");
                if(tracking == null) tracking = "Order Placed";
        %>
        <tr>
            <td>#<%= rs.getInt("id") %></td>
            <td><%= rs.getString("username") %></td>
            <td><%= rs.getString("cylinder_type") %></td>
            <td><%= rs.getString("size") %></td>
            <td><%= rs.getDate("start_date") %></td>
            <td><%= rs.getDate("end_date") %></td>
            <td><%= rs.getInt("total_days") %></td>
            <td>₹<%= rs.getDouble("total_price") %></td>
            <td><%= rs.getString("payment_method") %></td>
            <td><b><%= tracking %></b></td>
            <td>
                <form action="UpdateStatusServlet" method="post">
                    <input type="hidden" name="bookingId"
                           value="<%= rs.getInt("id") %>">
                    <select name="newStatus">
                        <option>Order Placed</option>
                        <option>Confirmed</option>
                        <option>Dispatched</option>
                        <option>Delivered</option>
                        <option>Returned</option>
                    </select>
                    <button type="submit" class="update-btn">✅ Update</button>
                </form>
            </td>
        </tr>
        <%
            }
            if(!hasData){
        %>
        <tr>
            <td colspan="11" style="padding:30px; color:#666;">
                No bookings yet.
            </td>
        </tr>
        <%
            }
            con.close();
        } catch(Exception e){
            out.println("Error: " + e.getMessage());
        }
        %>
    </table>
</div>
</body>
</html>