<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String amount = request.getParameter("amount");
    String bookingId = request.getParameter("bookingId");
    String days = request.getParameter("days");
    String address = request.getParameter("address");
    String username = (String) session.getAttribute("username");
    if(username == null){ response.sendRedirect("login.jsp"); return; }
    if(amount == null) amount = "0";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Payment Gateway</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: Arial; background: rgba(0,0,0,0.7);
               display: flex; justify-content: center;
               align-items: center; min-height: 100vh; }
        .gateway { background: white; width: 420px; border-radius: 14px;
                   overflow: hidden; box-shadow: 0 10px 40px rgba(0,0,0,0.3); }
        .gateway-header { background: #528FF0; color: white;
                          padding: 18px 20px;
                          display: flex; justify-content: space-between;
                          align-items: center; }
        .gateway-header h3 { font-size: 16px; }
        .amount-badge { background: rgba(255,255,255,0.25);
                        padding: 6px 14px; border-radius: 20px;
                        font-size: 18px; font-weight: bold; }
        .gateway-body { padding: 20px; }
        .merchant-info { display: flex; align-items: center; gap: 12px;
                         padding-bottom: 15px; border-bottom: 1px solid #eee;
                         margin-bottom: 15px; }
        .merchant-logo { width: 45px; height: 45px; background: #e8f4fd;
                         border-radius: 10px; display: flex;
                         align-items: center; justify-content: center;
                         font-size: 22px; }
        .merchant-info h4 { font-size: 15px; color: #333; }
        .merchant-info p { font-size: 12px; color: #666; }
        .pay-tabs { display: flex; border-bottom: 2px solid #eee;
                    margin-bottom: 18px; }
        .tab { flex: 1; padding: 10px; text-align: center;
               cursor: pointer; font-size: 13px; color: #666;
               border-bottom: 3px solid transparent; margin-bottom: -2px; }
        .tab.active { color: #528FF0; border-bottom-color: #528FF0;
                      font-weight: bold; }
        .tab-content { display: none; }
        .tab-content.active { display: block; }

        /* UPI Section */
        .upi-apps { display: grid; grid-template-columns: 1fr 1fr;
                    gap: 10px; margin-bottom: 15px; }
        .upi-app { border: 2px solid #eee; border-radius: 10px;
                   padding: 12px; display: flex; align-items: center;
                   gap: 10px; cursor: pointer; transition: all 0.2s; }
        .upi-app:hover { border-color: #528FF0; background: #f0f8ff; }
        .upi-app.selected { border-color: #528FF0; background: #e8f4fd; }
        .upi-icon { width: 36px; height: 36px; border-radius: 8px;
                    display: flex; align-items: center; justify-content: center;
                    font-size: 20px; }
        .upi-app span { font-size: 13px; font-weight: bold; color: #333; }
        .upi-input { width: 100%; padding: 11px; border: 2px solid #ddd;
                     border-radius: 8px; font-size: 14px; margin-bottom: 5px; }
        .upi-input:focus { border-color: #528FF0; outline: none; }
        .upi-hint { font-size: 12px; color: #888; margin-bottom: 15px; }

        /* Card Section */
        .card-visual { background: linear-gradient(135deg, #528FF0, #2c7be5);
                       border-radius: 12px; padding: 20px; color: white;
                       margin-bottom: 18px; position: relative; }
        .card-chip { width: 35px; height: 26px; background: #ffd700;
                     border-radius: 5px; margin-bottom: 15px; }
        .card-number { font-size: 18px; letter-spacing: 3px;
                       margin-bottom: 12px; }
        .card-details { display: flex; justify-content: space-between;
                        font-size: 12px; opacity: 0.8; }
        input.card-field { width: 100%; padding: 11px; margin-bottom: 12px;
                           border: 2px solid #ddd; border-radius: 8px;
                           font-size: 14px; }
        input.card-field:focus { border-color: #528FF0; outline: none; }
        .card-row { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
        .secure-badge { display: flex; align-items: center; gap: 6px;
                        font-size: 12px; color: #28a745; margin-bottom: 15px; }

        /* Netbanking */
        .bank-grid { display: grid; grid-template-columns: 1fr 1fr;
                     gap: 10px; margin-bottom: 15px; }
        .bank-item { border: 2px solid #eee; border-radius: 8px;
                     padding: 12px; text-align: center; cursor: pointer;
                     transition: all 0.2s; }
        .bank-item:hover { border-color: #528FF0; }
        .bank-item.selected { border-color: #528FF0; background: #e8f4fd; }
        .bank-icon { font-size: 24px; margin-bottom: 5px; }
        .bank-name { font-size: 12px; color: #333; font-weight: bold; }

        /* Pay Button */
        .pay-btn { width: 100%; background: #528FF0; color: white;
                   padding: 14px; border: none; border-radius: 10px;
                   font-size: 16px; font-weight: bold; cursor: pointer; }
        .pay-btn:hover { background: #3a7bd5; }
        .secure-footer { text-align: center; padding: 12px;
                         font-size: 12px; color: #aaa;
                         border-top: 1px solid #eee; margin-top: 5px; }

        /* Processing Screen */
        .processing { display: none; text-align: center; padding: 40px 20px; }
        .spinner { width: 60px; height: 60px; border: 5px solid #f0f0f0;
                   border-top-color: #528FF0; border-radius: 50%;
                   animation: spin 0.8s linear infinite;
                   margin: 0 auto 20px; }
        @keyframes spin { to { transform: rotate(360deg); } }

        /* Success Screen */
        .success { display: none; text-align: center; padding: 35px 20px; }
        .success-icon { width: 70px; height: 70px; background: #28a745;
                        border-radius: 50%; display: flex; align-items: center;
                        justify-content: center; font-size: 35px; color: white;
                        margin: 0 auto 15px; }
        .success h3 { color: #28a745; font-size: 22px; margin-bottom: 8px; }
        .success p { color: #666; font-size: 14px; margin-bottom: 5px; }
        .txn-id { background: #f8f9fa; padding: 10px; border-radius: 8px;
                  font-size: 13px; color: #333; margin: 12px 0; }
    </style>
</head>
<body>
<div class="gateway">

    <!-- Header -->
    <div class="gateway-header">
        <div>
            <h3>💳 Secure Payment</h3>
            <p style="font-size:12px; opacity:0.8;">Powered by PaySecure</p>
        </div>
        <div class="amount-badge">₹<%= amount %></div>
    </div>

    <!-- Main Content -->
    <div id="mainContent">
        <div class="gateway-body">

            <!-- Merchant Info -->
            <div class="merchant-info">
                <div class="merchant-logo">🫁</div>
                <div>
                    <h4>Oxygen Cylinder Rental</h4>
                    <p>Booking #<%= bookingId %> • <%= days %> days</p>
                </div>
            </div>

            <!-- Payment Tabs -->
            <div class="pay-tabs">
                <div class="tab active" onclick="switchTab('upi')">UPI</div>
                <div class="tab" onclick="switchTab('card')">Card</div>
                <div class="tab" onclick="switchTab('netbank')">Net Banking</div>
            </div>

            <!-- UPI Tab -->
            <div class="tab-content active" id="tab-upi">
                <div class="upi-apps">
                    <div class="upi-app" onclick="selectUPI(this,'GPay')">
                        <div class="upi-icon">🟢</div>
                        <span>Google Pay</span>
                    </div>
                    <div class="upi-app" onclick="selectUPI(this,'PhonePe')">
                        <div class="upi-icon">🟣</div>
                        <span>PhonePe</span>
                    </div>
                    <div class="upi-app" onclick="selectUPI(this,'Paytm')">
                        <div class="upi-icon">🔵</div>
                        <span>Paytm</span>
                    </div>
                    <div class="upi-app" onclick="selectUPI(this,'BHIM')">
                        <div class="upi-icon">🟠</div>
                        <span>BHIM UPI</span>
                    </div>
                </div>
                <p style="text-align:center; font-size:13px;
                           color:#666; margin-bottom:10px;">— or enter UPI ID —</p>
                <input class="upi-input" id="upiId" type="text"
                       placeholder="yourname@upi">
                <p class="upi-hint">e.g. mobilenumber@upi or name@okhdfcbank</p>
                <button class="pay-btn" onclick="processPayment('UPI')">
                    ✅ Pay ₹<%= amount %>
                </button>
            </div>

            <!-- Card Tab -->
            <div class="tab-content" id="tab-card">
                <div class="card-visual">
                    <div class="card-chip"></div>
                    <div class="card-number" id="displayCardNum">
                        •••• •••• •••• ••••</div>
                    <div class="card-details">
                        <span>CARD HOLDER<br><b id="displayName"><%= username.toUpperCase() %></b></span>
                        <span>EXPIRES<br><b id="displayExp">MM/YY</b></span>
                    </div>
                </div>
                <div class="secure-badge">🔒 256-bit SSL Secured Payment</div>
                <input class="card-field" type="text" maxlength="19"
                       placeholder="Card Number"
                       oninput="formatCard(this)"
                       onkeyup="document.getElementById('displayCardNum').innerText=this.value||'•••• •••• •••• ••••'">
                <input class="card-field" type="text"
                       placeholder="Cardholder Name"
                       oninput="document.getElementById('displayName').innerText=this.value.toUpperCase()||'<%= username.toUpperCase() %>'">
                <div class="card-row">
                    <input class="card-field" type="text"
                           placeholder="MM/YY" maxlength="5"
                           oninput="document.getElementById('displayExp').innerText=this.value||'MM/YY'">
                    <input class="card-field" type="password"
                           placeholder="CVV" maxlength="3">
                </div>
                <button class="pay-btn" onclick="processPayment('Card')">
                    💳 Pay ₹<%= amount %>
                </button>
            </div>

            <!-- Net Banking Tab -->
            <div class="tab-content" id="tab-netbank">
                <div class="bank-grid">
                    <div class="bank-item" onclick="selectBank(this)">
                        <div class="bank-icon">🏦</div>
                        <div class="bank-name">SBI</div>
                    </div>
                    <div class="bank-item" onclick="selectBank(this)">
                        <div class="bank-icon">🏦</div>
                        <div class="bank-name">HDFC</div>
                    </div>
                    <div class="bank-item" onclick="selectBank(this)">
                        <div class="bank-icon">🏦</div>
                        <div class="bank-name">ICICI</div>
                    </div>
                    <div class="bank-item" onclick="selectBank(this)">
                        <div class="bank-icon">🏦</div>
                        <div class="bank-name">Axis Bank</div>
                    </div>
                    <div class="bank-item" onclick="selectBank(this)">
                        <div class="bank-icon">🏦</div>
                        <div class="bank-name">Kotak</div>
                    </div>
                    <div class="bank-item" onclick="selectBank(this)">
                        <div class="bank-icon">🏦</div>
                        <div class="bank-name">PNB</div>
                    </div>
                </div>
                <button class="pay-btn" onclick="processPayment('NetBanking')">
                    🏦 Pay ₹<%= amount %>
                </button>
            </div>

        </div>
        <div class="secure-footer">
            🔒 100% Secure | Encrypted | PCI DSS Compliant
        </div>
    </div>

    <!-- Processing Screen -->
    <div class="processing" id="processingScreen">
        <div class="spinner"></div>
        <h3 style="color:#333; margin-bottom:8px;">Processing Payment...</h3>
        <p style="color:#666; font-size:14px;">Please wait, do not close this window</p>
        <p style="color:#528FF0; font-size:13px; margin-top:10px;"
           id="processingMsg">Connecting to bank...</p>
    </div>

    <!-- Success Screen -->
    <div class="success" id="successScreen">
        <div class="success-icon">✓</div>
        <h3>Payment Successful!</h3>
        <p>₹<%= amount %> paid successfully</p>
        <p style="color:#333;">Booking #<%= bookingId %> confirmed!</p>
        <div class="txn-id">
            Transaction ID: <b id="txnId">TXN<%= bookingId %>DEMO</b>
        </div>
        <p style="font-size:13px; color:#28a745;">
            ✅ Amount will be debited from your account</p>
        <br>
        <button class="pay-btn" onclick="goToSuccess()"
                style="background:#28a745;">
            Continue →
        </button>
    </div>

</div>

<script>
    function switchTab(tab) {
        document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
        document.querySelectorAll('.tab-content').forEach(t =>
            t.classList.remove('active'));
        event.target.classList.add('active');
        document.getElementById('tab-' + tab).classList.add('active');
    }

    function selectUPI(el, name) {
        document.querySelectorAll('.upi-app').forEach(a =>
            a.classList.remove('selected'));
        el.classList.add('selected');
        document.getElementById('upiId').placeholder = 'number@' +
            name.toLowerCase();
    }

    function selectBank(el) {
        document.querySelectorAll('.bank-item').forEach(b =>
            b.classList.remove('selected'));
        el.classList.add('selected');
    }

    function formatCard(input) {
        var v = input.value.replace(/\D/g,'').substring(0,16);
        input.value = v.replace(/(.{4})/g,'$1 ').trim();
    }

    var messages = [
        'Connecting to bank...',
        'Verifying payment details...',
        'Authenticating transaction...',
        'Processing payment...',
        'Payment confirmed!'
    ];

    function processPayment(method) {
        // Show processing screen
        document.getElementById('mainContent').style.display = 'none';
        document.getElementById('processingScreen').style.display = 'block';

        // Animate processing messages
        var i = 0;
        var interval = setInterval(function() {
            if(i < messages.length) {
                document.getElementById('processingMsg').innerText =
                    messages[i];
                i++;
            } else {
                clearInterval(interval);
                showSuccess(method);
            }
        }, 700);
    }

    function showSuccess(method) {
        document.getElementById('processingScreen').style.display = 'none';
        document.getElementById('successScreen').style.display = 'block';

        // Generate fake transaction ID
        var txnId = 'TXN' + Date.now().toString().slice(-8) +
                    Math.random().toString(36).substring(2,6).toUpperCase();
        document.getElementById('txnId').innerText = txnId;
    }

    function goToSuccess() {
        window.location.href = 'bookingSuccess.jsp?price=<%= amount %>' +
            '&days=<%= days %>&bookingId=<%= bookingId %>' +
            '&address=<%= address %>';
    }
</script>
</body>
</html>