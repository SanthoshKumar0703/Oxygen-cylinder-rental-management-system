<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
    <title>Admin Login</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: Arial; background: #1a1a2e;
               display: flex; justify-content: center;
               align-items: center; height: 100vh; }
        .box { background: white; padding: 40px;
               border-radius: 12px; width: 380px;
               box-shadow: 0 5px 25px rgba(0,0,0,0.3); }
        .logo { text-align: center; margin-bottom: 25px; }
        .logo h2 { color: #e74c3c; font-size: 24px; }
        .logo p { color: #666; font-size: 14px; }
        label { font-weight: bold; color: #333;
                display: block; margin-bottom: 5px; }
        input { width: 100%; padding: 12px;
                margin-bottom: 18px; border: 1px solid #ddd;
                border-radius: 6px; font-size: 15px; }
        input:focus { border-color: #e74c3c; outline: none; }
        button { width: 100%; background: #e74c3c;
                 color: white; padding: 13px; border: none;
                 border-radius: 6px; font-size: 16px;
                 cursor: pointer; font-weight: bold; }
        button:hover { background: #c0392b; }
        .user-link { text-align: center; margin-top: 15px; }
        .user-link a { color: #2c7be5; text-decoration: none; }
        .error { background: #fdecea; color: #e74c3c;
                 padding: 10px; border-radius: 5px;
                 margin-bottom: 15px; text-align: center; }
    </style>
</head>
<body>
<div class="box">
    <div class="logo">
        <h2>🔐 Admin Panel</h2>
        <p>Oxygen Cylinder Rental System</p>
    </div>

    <% if(request.getParameter("error") != null) { %>
        <div class="error">❌ Invalid admin credentials!</div>
    <% } %>

    <form action="AdminLoginServlet" method="post">
        <label>Username:</label>
        <input type="text" name="username" placeholder="Enter admin username" required>

        <label>Password:</label>
        <input type="password" name="password" placeholder="Enter password" required>

        <button type="submit">Login as Admin</button>
    </form>

    <div class="user-link">
        <a href="login.jsp">← Back to User Login</a>
    </div>
</div>
</body>
</html>