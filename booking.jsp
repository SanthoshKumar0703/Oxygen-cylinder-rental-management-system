<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String cid = request.getParameter("cid");
    String price = request.getParameter("price");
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
    <title>Book Cylinder</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: Arial; background: #f0f4f8;
               display: flex; justify-content: center; padding: 40px; }
        .box { background: white; padding: 30px; border-radius: 10px;
               width: 480px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        h2 { color: #2c7be5; text-align: center; margin-bottom: 20px; }
        label { font-weight: bold; color: #333;
                display: block; margin-bottom: 5px; }
        input, select, textarea {
            width: 100%; padding: 10px; margin-bottom: 16px;
            border: 1px solid #ccc; border-radius: 5px; font-size: 14px; }
        textarea { height: 80px; resize: none; }
        .info { background: #e8f4fd; padding: 12px; border-radius: 5px;
                margin-bottom: 15px; text-align: center; }
        .price-box { background: #fff3cd; padding: 12px; border-radius: 5px;
                     margin-bottom: 15px; text-align: center; font-size: 16px; }
        button { width: 100%; background: #2c7be5; color: white;
                 padding: 13px; border: none; border-radius: 5px;
                 font-size: 16px; cursor: pointer; font-weight: bold; }
        button:hover { background: #1a5dc8; }
        a { color: #2c7be5; display: block;
            text-align: center; margin-top: 15px; }
    </style>
</head>
<body>
<div class="box">
    <h2>📋 Book Cylinder</h2>
    <div class="info">
        Cylinder ID: <b>#<%= cid %></b> &nbsp;|&nbsp;
        Price: <b>₹<%= price %>/day</b>
    </div>

    <form action="BookingServlet" method="post">
        <input type="hidden" name="cylinderId" value="<%= cid %>">
        <input type="hidden" name="pricePerDay" value="<%= price %>">

        <label>Start Date:</label>
        <input type="date" name="startDate" id="startDate" required>

        <label>End Date:</label>
        <input type="date" name="endDate" id="endDate" required>

        <label>Delivery Address:</label>
        <textarea name="deliveryAddress"
            placeholder="Enter your full delivery address..." required></textarea>

        <label>Payment Method:</label>
        <select name="paymentMethod" id="paymentMethod">
    <option value="Cash">💵 Cash on Delivery</option>
    <option value="UPI">📱 UPI / GPay / PhonePe</option>
    <option value="Card">💳 Debit / Credit Card</option>
    <option value="NetBanking">🏦 Net Banking</option>
</select>

        <div class="price-box">
            Total: <b id="totalPrice">₹0</b> for
            <b id="totalDays">0</b> days
        </div>

        <button type="submit" onclick="return checkPayment()">
    ✅ Confirm Booking
</button>
    </form>
    <a href="home.jsp">← Back to Home</a>
</div>

<script>
    document.getElementById('startDate').addEventListener('change', calcPrice);
    document.getElementById('endDate').addEventListener('change', calcPrice);

    function calcPrice() {
        var start = new Date(document.getElementById('startDate').value);
        var end = new Date(document.getElementById('endDate').value);
        if(start && end && end > start) {
            var days = Math.round((end - start) / (1000*60*60*24));
            var total = days * <%= price %>;
            document.getElementById('totalDays').innerText = days;
            document.getElementById('totalPrice').innerText = '₹' + total;
        }
    }
    function checkPayment() {
    var method = document.getElementById('paymentMethod').value;
    var start = document.getElementById('startDate').value;
    var end = document.getElementById('endDate').value;
    var address = document.querySelector('[name=deliveryAddress]').value;

    if(!start || !end) {
        alert('Please select start and end dates!');
        return false;
    }

    var days = Math.round(
        (new Date(end) - new Date(start)) / (1000*60*60*24));

    if(days <= 0) {
        alert('End date must be after start date!');
        return false;
    }

    var total = days * <%= price %>;

    if(method === 'UPI' || method === 'Card' || method === 'NetBanking') {
        window.location.href = 'paymentGateway.jsp?amount=' + total +
            '&days=' + days +
            '&bookingId=NEW' +
            '&address=' + encodeURIComponent(address);
        return false;
    }
    return true;
}
</script>
</body>
</html>