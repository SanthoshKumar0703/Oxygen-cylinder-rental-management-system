<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Signup - OxyRental</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: #0a0a1a;
            min-height: 100vh;
            display: flex; align-items: center;
            justify-content: center;
            overflow: hidden;
        }
        .bg-animation {
            position: fixed; top: 0; left: 0;
            width: 100%; height: 100%; z-index: 0;
            background: linear-gradient(135deg, #0a0a1a, #0d1b3e, #0a1628);
        }
        .bubble {
            position: absolute; border-radius: 50%;
            background: rgba(44,123,229,0.07);
            animation: float 8s infinite ease-in-out;
        }
        .bubble:nth-child(1){width:100px;height:100px;left:5%;top:15%;animation-delay:0s;}
        .bubble:nth-child(2){width:150px;height:150px;left:85%;top:10%;animation-delay:2s;}
        .bubble:nth-child(3){width:70px;height:70px;left:45%;top:65%;animation-delay:4s;}
        .bubble:nth-child(4){width:120px;height:120px;left:15%;top:75%;animation-delay:1s;}
        .bubble:nth-child(5){width:80px;height:80px;left:75%;top:55%;animation-delay:3s;}
        @keyframes float {
            0%,100%{transform:translateY(0) scale(1);opacity:0.5;}
            50%{transform:translateY(-25px) scale(1.1);opacity:1;}
        }
        .card {
            position: relative; z-index: 10;
            background: rgba(255,255,255,0.05);
            backdrop-filter: blur(20px);
            border: 1px solid rgba(255,255,255,0.1);
            border-radius: 20px; padding: 45px 40px;
            width: 420px;
            box-shadow: 0 25px 50px rgba(0,0,0,0.5);
            animation: slideUp 0.6s ease;
        }
        @keyframes slideUp {
            from{opacity:0;transform:translateY(40px);}
            to{opacity:1;transform:translateY(0);}
        }
        .logo {
            text-align: center; margin-bottom: 30px;
        }
        .logo-icon {
            width: 65px; height: 65px;
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            border-radius: 18px; display: flex;
            align-items: center; justify-content: center;
            font-size: 32px; margin: 0 auto 15px;
            box-shadow: 0 10px 30px rgba(44,123,229,0.4);
            animation: pulse 2s infinite;
        }
        @keyframes pulse {
            0%,100%{box-shadow:0 0 0 0 rgba(44,123,229,0.4);}
            50%{box-shadow:0 0 0 12px rgba(44,123,229,0);}
        }
        .logo h2 {
            color: white; font-size: 24px; font-weight: 700;
        }
        .logo p { color: rgba(255,255,255,0.4); font-size: 13px; margin-top: 5px; }
        label {
            color: rgba(255,255,255,0.7); font-size: 13px;
            font-weight: 600; display: block; margin-bottom: 7px;
            text-transform: uppercase; letter-spacing: 0.5px;
        }
        .input-group { position: relative; margin-bottom: 20px; }
        .input-icon {
            position: absolute; left: 14px; top: 50%;
            transform: translateY(-50%); font-size: 16px;
        }
        input {
            width: 100%; padding: 13px 14px 13px 42px;
            background: rgba(255,255,255,0.07);
            border: 1px solid rgba(255,255,255,0.12);
            border-radius: 10px; color: white;
            font-size: 15px; transition: all 0.3s;
        }
        input::placeholder { color: rgba(255,255,255,0.3); }
        input:focus {
            outline: none;
            border-color: #2c7be5;
            background: rgba(44,123,229,0.1);
            box-shadow: 0 0 0 3px rgba(44,123,229,0.15);
        }
        .btn {
            width: 100%; padding: 14px;
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            color: white; border: none; border-radius: 10px;
            font-size: 16px; font-weight: 700; cursor: pointer;
            transition: all 0.3s; margin-top: 5px;
            box-shadow: 0 5px 20px rgba(44,123,229,0.4);
        }
        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 30px rgba(44,123,229,0.5);
        }
        .divider {
            text-align: center; color: rgba(255,255,255,0.2);
            font-size: 12px; margin: 20px 0;
            display: flex; align-items: center; gap: 10px;
        }
        .divider::before,.divider::after {
            content:''; flex:1; height:1px;
            background:rgba(255,255,255,0.1);
        }
        .login-link {
            text-align: center; color: rgba(255,255,255,0.4);
            font-size: 14px;
        }
        .login-link a {
            color: #00d4ff; text-decoration: none; font-weight: 600;
        }
        .login-link a:hover { text-decoration: underline; }
        .error {
            background: rgba(231,76,60,0.15);
            border: 1px solid rgba(231,76,60,0.3);
            color: #ff6b6b; padding: 12px; border-radius: 8px;
            margin-bottom: 20px; text-align: center; font-size: 14px;
        }
    </style>
</head>
<body>
<div class="bg-animation">
    <div class="bubble"></div>
    <div class="bubble"></div>
    <div class="bubble"></div>
    <div class="bubble"></div>
    <div class="bubble"></div>
</div>

<div class="card">
    <div class="logo">
        <div class="logo-icon">🫁</div>
        <h2>Create Account</h2>
        <p>Join OxyRental today — it's free!</p>
    </div>

    <form action="SignupServlet" method="post">
        <label>Username</label>
        <div class="input-group">
            <span class="input-icon">👤</span>
            <input type="text" name="username"
                   placeholder="Enter your username" required>
        </div>

        <label>Password</label>
        <div class="input-group">
            <span class="input-icon">🔒</span>
            <input type="password" name="password"
                   placeholder="Create a password" required>
        </div>

        <button class="btn" type="submit">
            🚀 Create Account
        </button>
    </form>

    <div class="divider">Already have an account?</div>
    <div class="login-link">
        <a href="login.jsp">🔓 Login here</a>
    </div>
</div>
</body>
</html>