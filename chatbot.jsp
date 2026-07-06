<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String username = (String) session.getAttribute("username");
    if(username == null){ response.sendRedirect("login.jsp"); return; }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>OxyBot AI Assistant</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: #0a0a1a; color: white;
            height: 100vh; display: flex;
            flex-direction: column; overflow: hidden;
        }
        .bg {
            position: fixed; top: 0; left: 0;
            width: 100%; height: 100%; z-index: 0;
            background: linear-gradient(135deg, #0a0a1a, #0d1b3e, #0a1628);
        }
        .bubble {
            position: absolute; border-radius: 50%;
            background: rgba(111,66,193,0.06);
            animation: float 10s infinite ease-in-out;
        }
        .bubble:nth-child(1){width:150px;height:150px;left:5%;top:10%;animation-delay:0s;}
        .bubble:nth-child(2){width:200px;height:200px;left:78%;top:5%;animation-delay:2s;}
        .bubble:nth-child(3){width:100px;height:100px;left:40%;top:70%;animation-delay:4s;}
        @keyframes float {
            0%,100%{transform:translateY(0);opacity:0.4;}
            50%{transform:translateY(-25px);opacity:0.8;}
        }
        /* Navbar */
        .navbar {
            position: relative; z-index: 100;
            display: flex; justify-content: space-between;
            align-items: center; padding: 14px 30px;
            background: rgba(255,255,255,0.03);
            backdrop-filter: blur(15px);
            border-bottom: 1px solid rgba(255,255,255,0.07);
            flex-shrink: 0;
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
        .nav-btn:hover { background: rgba(255,255,255,0.12); }
        .nav-btn.blue {
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            border-color: transparent; color: white;
        }
        /* Chat Layout */
        .chat-wrapper {
            position: relative; z-index: 10;
            flex: 1; display: flex;
            justify-content: center; align-items: stretch;
            padding: 20px; gap: 20px; overflow: hidden;
        }
        /* Sidebar */
        .sidebar {
            width: 240px; flex-shrink: 0;
            display: flex; flex-direction: column; gap: 12px;
        }
        .sidebar-card {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.08);
            border-radius: 14px; padding: 16px;
        }
        .sidebar-card h4 {
            font-size: 13px; font-weight: 700;
            color: rgba(255,255,255,0.6);
            text-transform: uppercase; letter-spacing: 0.5px;
            margin-bottom: 12px;
        }
        .topic-btn {
            display: block; width: 100%; padding: 9px 12px;
            background: rgba(255,255,255,0.04);
            border: 1px solid rgba(255,255,255,0.07);
            border-radius: 8px; color: rgba(255,255,255,0.7);
            font-size: 13px; cursor: pointer; text-align: left;
            transition: all 0.2s; margin-bottom: 6px;
        }
        .topic-btn:hover {
            background: rgba(111,66,193,0.2);
            border-color: rgba(111,66,193,0.4);
            color: white;
        }
        .status-dot {
            display: inline-block; width: 8px; height: 8px;
            background: #28a745; border-radius: 50%; margin-right: 6px;
            animation: blink 2s infinite;
        }
        @keyframes blink {
            0%,100%{opacity:1;} 50%{opacity:0.3;}
        }
        /* Main Chat */
        .chat-main {
            flex: 1; display: flex; flex-direction: column;
            max-width: 750px;
        }
        .chat-box {
            background: rgba(255,255,255,0.04);
            border: 1px solid rgba(255,255,255,0.08);
            border-radius: 20px; flex: 1;
            display: flex; flex-direction: column;
            overflow: hidden;
        }
        .chat-header {
            background: linear-gradient(135deg,
                rgba(111,66,193,0.3), rgba(44,123,229,0.2));
            padding: 18px 22px;
            border-bottom: 1px solid rgba(255,255,255,0.07);
            display: flex; align-items: center; gap: 14px;
        }
        .bot-avatar {
            width: 46px; height: 46px;
            background: linear-gradient(135deg, #6f42c1, #9b59b6);
            border-radius: 50%; display: flex;
            align-items: center; justify-content: center;
            font-size: 22px;
            box-shadow: 0 5px 15px rgba(111,66,193,0.4);
        }
        .chat-header h3 { font-size: 16px; font-weight: 700; }
        .chat-header p { font-size: 12px; color: rgba(255,255,255,0.5); }
        .messages {
            flex: 1; overflow-y: auto; padding: 20px;
            display: flex; flex-direction: column; gap: 14px;
        }
        .messages::-webkit-scrollbar { width: 4px; }
        .messages::-webkit-scrollbar-track { background: transparent; }
        .messages::-webkit-scrollbar-thumb {
            background: rgba(255,255,255,0.1); border-radius: 2px;
        }
        .msg-row {
            display: flex; gap: 10px; align-items: flex-end;
        }
        .msg-row.user { flex-direction: row-reverse; }
        .msg-avatar {
            width: 32px; height: 32px; border-radius: 50%;
            display: flex; align-items: center;
            justify-content: center; font-size: 16px;
            flex-shrink: 0;
        }
        .bot-av {
            background: linear-gradient(135deg, #6f42c1, #9b59b6);
        }
        .user-av {
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
        }
        .msg-bubble {
            max-width: 75%; padding: 12px 16px;
            border-radius: 18px; font-size: 14px;
            line-height: 1.6; white-space: pre-line;
        }
        .bot-bubble {
            background: rgba(111,66,193,0.15);
            border: 1px solid rgba(111,66,193,0.25);
            color: rgba(255,255,255,0.9);
            border-radius: 4px 18px 18px 18px;
        }
        .user-bubble {
            background: linear-gradient(135deg, #2c7be5, #00d4ff);
            color: white;
            border-radius: 18px 4px 18px 18px;
        }
        .msg-time {
            font-size: 11px; color: rgba(255,255,255,0.25);
            margin-top: 4px; text-align: right;
        }
        /* Typing indicator */
        .typing-row { display: none; }
        .typing-bubble {
            background: rgba(111,66,193,0.15);
            border: 1px solid rgba(111,66,193,0.25);
            padding: 12px 18px; border-radius: 4px 18px 18px 18px;
            display: flex; gap: 5px; align-items: center;
        }
        .dot {
            width: 8px; height: 8px; background: #9b59b6;
            border-radius: 50%;
            animation: typingDot 1.4s infinite;
        }
        .dot:nth-child(2){ animation-delay: 0.2s; }
        .dot:nth-child(3){ animation-delay: 0.4s; }
        @keyframes typingDot {
            0%,60%,100%{transform:translateY(0);}
            30%{transform:translateY(-6px);}
        }
        /* Input Area */
        .input-area {
            padding: 16px; border-top: 1px solid rgba(255,255,255,0.06);
            display: flex; gap: 10px; align-items: center;
        }
        .chat-input {
            flex: 1; padding: 13px 18px;
            background: rgba(255,255,255,0.07);
            border: 1px solid rgba(255,255,255,0.12);
            border-radius: 25px; color: white;
            font-size: 14px; outline: none;
            transition: all 0.3s;
        }
        .chat-input::placeholder { color: rgba(255,255,255,0.3); }
        .chat-input:focus {
            border-color: #6f42c1;
            background: rgba(111,66,193,0.1);
            box-shadow: 0 0 0 3px rgba(111,66,193,0.15);
        }
        .send-btn {
            width: 46px; height: 46px; border-radius: 50%;
            background: linear-gradient(135deg, #6f42c1, #9b59b6);
            border: none; color: white; font-size: 18px;
            cursor: pointer; transition: all 0.3s;
            display: flex; align-items: center; justify-content: center;
            box-shadow: 0 4px 15px rgba(111,66,193,0.4);
        }
        .send-btn:hover {
            transform: scale(1.1);
            box-shadow: 0 6px 20px rgba(111,66,193,0.6);
        }
        /* Quick replies */
        .quick-replies {
            padding: 0 16px 12px;
            display: flex; flex-wrap: wrap; gap: 8px;
        }
        .qr-btn {
            background: rgba(111,66,193,0.15);
            border: 1px solid rgba(111,66,193,0.3);
            color: #9b59b6; padding: 6px 14px;
            border-radius: 20px; font-size: 12px;
            cursor: pointer; transition: all 0.2s;
        }
        .qr-btn:hover {
            background: rgba(111,66,193,0.3); color: white;
        }
    </style>
</head>
<body>
<div class="bg">
    <div class="bubble"></div>
    <div class="bubble"></div>
    <div class="bubble"></div>
</div>

<!-- Navbar -->
<nav class="navbar">
    <div class="nav-logo">
        <div class="logo-box">🤖</div>
        <span>OxyBot AI Assistant</span>
    </div>
    <div class="nav-right">
        <a class="nav-btn blue" href="home.jsp">🏠 Home</a>
        <a class="nav-btn" href="myBookings.jsp">📦 Bookings</a>
        <a class="nav-btn" href="logout.jsp"
           style="color:#ff6b6b;">Logout</a>
    </div>
</nav>

<div class="chat-wrapper">

    <!-- Sidebar -->
    <div class="sidebar">
        <div class="sidebar-card">
            <h4>🤖 Bot Status</h4>
            <p style="font-size:13px; color:rgba(255,255,255,0.6);">
                <span class="status-dot"></span>
                OxyBot is online
            </p>
            <p style="font-size:12px; color:rgba(255,255,255,0.35);
                      margin-top:8px;">
                AI-powered assistant for oxygen cylinder rental queries
            </p>
        </div>

        <div class="sidebar-card">
            <h4>💬 Quick Topics</h4>
            <button class="topic-btn"
                    onclick="sendQuick('What cylinders are available?')">
                🫁 Available Cylinders
            </button>
            <button class="topic-btn"
                    onclick="sendQuick('What are the prices and discounts?')">
                💰 Pricing & Discounts
            </button>
            <button class="topic-btn"
                    onclick="sendQuick('How do I book a cylinder?')">
                📋 How to Book
            </button>
            <button class="topic-btn"
                    onclick="sendQuick('How can I track my order?')">
                🚚 Track My Order
            </button>
            <button class="topic-btn"
                    onclick="sendQuick('What payment methods do you accept?')">
                💳 Payment Options
            </button>
            <button class="topic-btn"
                    onclick="sendQuick('How do I return the cylinder?')">
                🔄 Return Process
            </button>
            <button class="topic-btn"
                    onclick="sendQuick('Are there any nearby shops?')">
                🏪 Nearby Shops
            </button>
            <button class="topic-btn"
                    onclick="sendQuick('What are your contact details?')">
                📞 Contact Us
            </button>
        </div>

        <div class="sidebar-card">
            <h4>👤 Logged in as</h4>
            <p style="font-size:14px; color:#00d4ff; font-weight:700;">
                <%= username %>
            </p>
        </div>
    </div>

    <!-- Main Chat -->
    <div class="chat-main">
        <div class="chat-box">
            <div class="chat-header">
                <div class="bot-avatar">🤖</div>
                <div>
                    <h3>OxyBot — Advanced AI Assistant</h3>
                    <p>
                        <span class="status-dot"></span>
                        Online • Replies instantly
                    </p>
                </div>
            </div>

            <div class="messages" id="messages">
                <div class="msg-row">
                    <div class="msg-avatar bot-av">🤖</div>
                    <div>
                        <div class="msg-bubble bot-bubble">
👋 Hello <b><%= username %></b>! I'm <b>OxyBot</b>, your advanced AI assistant for Oxygen Cylinder Rental.

I can help you with:
• 🫁 Cylinder availability & types
• 💰 Pricing, discounts & offers
• 📋 Booking process & guidance
• 🚚 Order tracking & delivery
• 💳 Payment methods
• 🏪 Nearby rental shops
• 📞 Contact & support

What would you like to know today?
                        </div>
                        <div class="msg-time">Just now</div>
                    </div>
                </div>
            </div>

            <!-- Typing Indicator -->
            <div class="msg-row typing-row" id="typingRow">
                <div class="msg-avatar bot-av">🤖</div>
                <div class="typing-bubble">
                    <div class="dot"></div>
                    <div class="dot"></div>
                    <div class="dot"></div>
                </div>
            </div>

            <!-- Quick Replies -->
            <div class="quick-replies" id="quickReplies">
                <button class="qr-btn"
                        onclick="sendQuick('Available cylinders')">
                    🫁 Cylinders
                </button>
                <button class="qr-btn"
                        onclick="sendQuick('Prices')">
                    💰 Prices
                </button>
                <button class="qr-btn"
                        onclick="sendQuick('How to book')">
                    📋 Book
                </button>
                <button class="qr-btn"
                        onclick="sendQuick('Track order')">
                    🚚 Track
                </button>
                <button class="qr-btn"
                        onclick="sendQuick('Discounts')">
                    🎉 Offers
                </button>
            </div>

            <!-- Input -->
            <div class="input-area">
                <input class="chat-input" id="userInput"
                       placeholder="Ask me anything about oxygen cylinders..."
                       onkeypress="if(event.key==='Enter') sendMessage()">
                <button class="send-btn" onclick="sendMessage()">➤</button>
            </div>
        </div>
    </div>
</div>
<script>
// =============================================
// ADVANCED AI KNOWLEDGE BASE
// =============================================
var kb = {
    greetings: {
        patterns: ['hello','hi','hey','good morning','good evening',
                   'good afternoon','namaste','vanakkam','sup','what\'s up'],
        response: `👋 Hello! Great to see you here!

I'm OxyBot, your AI assistant for OxyRental. I'm here to help you 24/7.

How can I assist you today? You can ask me about:
• Cylinder availability & booking
• Prices & discounts
• Order tracking
• Payment methods
• Nearby shops`
    },

    cylinders: {
        patterns: ['cylinder','available','type','medical','industrial',
                   'oxygen','what do you have','show','list'],
        response: `🫁 We offer these oxygen cylinders:

MEDICAL CYLINDERS:
• Portable    — ₹35/day  (Home oxygen therapy)
• Small       — ₹50/day  (Short-term medical use)
• Medium      — ₹80/day  (Standard medical use)
• Large       — ₹120/day (Long-term medical use)
• Extra Large — ₹150/day (Hospital use)
• Jumbo       — ₹200/day (ICU & critical care)

INDUSTRIAL CYLINDERS:
• Portable    — ₹30/day  (Light industrial use)
• Small       — ₹40/day  (Welding & cutting)
• Medium      — ₹70/day  (Manufacturing)
• Large       — ₹100/day (Heavy industrial)
• Extra Large — ₹130/day (Large scale operations)

All cylinders are safety-certified and regularly maintained! ✅`
    },

    pricing: {
        patterns: ['price','cost','rate','how much','charge','fee',
                   'rupee','rupees','₹','expensive','cheap','afford'],
        response: `💰 Our Pricing Structure:

MEDICAL: ₹35 to ₹200 per day
INDUSTRIAL: ₹30 to ₹130 per day

🎉 SPECIAL DISCOUNTS:
• Book 7+ days  → 5% OFF
• Book 14+ days → 10% OFF
• Book 30+ days → 20% OFF (Best Value!)

💡 Use our AI Price Suggester for personalized pricing!
Go to Home → Click "💡 Price Suggester"

All prices include free delivery & pickup! 🚚`
    },

    discounts: {
        patterns: ['discount','offer','deal','save','saving','off',
                   'promo','coupon','cheap','best price'],
        response: `🎉 Current Discounts & Offers:

✅ Weekly Deal    → Book 7+ days = 5% OFF
✅ Bi-weekly Deal → Book 14+ days = 10% OFF
✅ Monthly Deal   → Book 30+ days = 20% OFF

💡 PRO TIP: Book for 30 days to save the most!
Example: Medical Medium cylinder
• Without discount: ₹80 × 30 = ₹2,400
• With 20% off: ₹64 × 30 = ₹1,920
• YOU SAVE: ₹480! 🎊

Use our AI Price Suggester to calculate your savings!`
    },

    booking: {
        patterns: ['book','rent','order','reserve','how to','process',
                   'steps','procedure','place order','hire'],
        response: `📋 How to Book a Cylinder:

STEP 1: Login to your account ✅
STEP 2: Click "🫁 Browse Cylinders" on Home page
STEP 3: Choose your cylinder type & size
STEP 4: Click "Book Now" button
STEP 5: Select start & end dates
STEP 6: Enter your delivery address
STEP 7: Choose payment method
STEP 8: Confirm booking!

⏱️ Booking takes less than 2 minutes!
🚚 Delivery within 24 hours of confirmation.

Need help? I'm here! 😊`
    },

    tracking: {
        patterns: ['track','status','where','delivery','dispatch',
                   'delivered','location','my order','order status'],
        response: `🚚 Track Your Order:

HOW TO TRACK:
1. Click "📦 My Bookings" in navbar
2. Find your booking in the list
3. Click "🚚 Track" button
4. See live timeline & Google Maps!

ORDER STATUS STAGES:
📍 Order Placed → Booking received
✅ Confirmed    → Admin approved
🚛 Dispatched  → On the way to you
📦 Delivered   → Arrived at your door
🔄 Returned    → Cylinder collected

📍 Each stage shows on Google Maps too!`
    },

    payment: {
        patterns: ['pay','payment','gpay','phonepe','paytm','upi',
                   'card','cash','netbanking','online','transfer'],
        response: `💳 Payment Methods We Accept:

DIGITAL PAYMENTS:
📱 Google Pay (GPay)
📱 PhonePe
📱 Paytm
📱 BHIM UPI
💳 Debit Card
💳 Credit Card
🏦 Net Banking (SBI, HDFC, ICICI, Axis, Kotak, PNB)

OFFLINE:
💵 Cash on Delivery

All online payments are:
🔒 256-bit SSL Encrypted
✅ PCI DSS Compliant
⚡ Instant confirmation`
    },

    return: {
        patterns: ['return','give back','pickup','collect','handover',
                   'end rental','stop rental','cancel'],
        response: `🔄 Cylinder Return Process:

STEP 1: Your admin will update status to "Returned"
STEP 2: Our team contacts you for pickup
STEP 3: Cylinder is collected from your address
STEP 4: You can see the status update in tracking

IMPORTANT NOTES:
⏰ Return on or before your end date
📞 Early return? Call us: +91 98765 43210
💰 No extra charges for early return!
⚠️ Late returns may incur additional charges

After return, the cylinder becomes available for others! ♻️`
    },

    shops: {
        patterns: ['shop','store','near','nearby','location','where to get',
                   'outlet','branch','center','centre','office'],
        response: `🏪 Our Rental Shop Locations:

1. 🏥 OxyLife Medical
   📍 12 Anna Nagar, Chennai
   📞 9876543210 | 🕐 8AM-10PM

2. 🏥 AirCare Cylinders
   📍 45 Gandhi Road, Coimbatore
   📞 9865432109 | 🕐 7AM-9PM

3. 🏥 BreathEasy Store
   📍 78 Main Street, Madurai
   📞 9754321098 | 🕐 9AM-8PM

4. 🏥 OxyPlus Medical
   📍 23 Park Avenue, Salem
   📞 9643210987 | 🕐 8AM-9PM

5. 🏥 PureAir Rentals
   📍 56 Lake Road, Trichy
   📞 9532109876 | 🕐 7AM-10PM

6. 🏥 MediOxy Center
   📍 34 Hospital Road, Erode
   📞 9421098765 | 🕐 24 Hours ⭐

👉 Go to Home → "🏪 Nearby Shops" to see on Google Maps!`
    },

    contact: {
        patterns: ['contact','phone','call','email','support','help',
                   'reach','address','whatsapp','telegram'],
        response: `📞 Contact OxyRental:

CUSTOMER SUPPORT:
📱 Phone: +91 98765 43210
📧 Email: support@oxyrental.com
💬 WhatsApp: +91 98765 43210

EMERGENCY OXYGEN:
🆘 Emergency: +91 98765 43210
⏰ Available: 24/7 for emergencies

HEAD OFFICE:
🏢 OxyRental Headquarters
📍 Tamil Nadu, India

WORKING HOURS:
🕐 Mon-Sat: 8:00 AM - 10:00 PM
🕐 Sunday: 9:00 AM - 6:00 PM
🆘 Emergency: 24/7`
    },

    safety: {
        patterns: ['safe','safety','danger','hazard','risk','precaution',
                   'handle','store','storage','certificate','certified'],
        response: `⚠️ Safety Guidelines for Oxygen Cylinders:

STORAGE:
✅ Store in cool, dry, ventilated area
✅ Keep away from heat sources
✅ Store upright & secured
❌ Never store near flammable materials

HANDLING:
✅ Use only approved regulators
✅ Check valve before use
✅ Handle with care — no dropping!
❌ Never use oil/grease near cylinders

EMERGENCY:
🆘 Leak detected? Ventilate area immediately
🆘 Call us: +91 98765 43210
🚒 Fire: Call 101 immediately

All our cylinders are:
✅ ISI certified
✅ Pressure tested
✅ Regularly inspected`
    },

    medical: {
        patterns: ['medical','hospital','patient','doctor','therapy',
                   'oxygen therapy','home oxygen','icu','covid'],
        response: `🏥 Medical Oxygen Cylinders:
        
BEST FOR:
• Home oxygen therapy
• Post-surgery recovery
• COVID-19 treatment
• COPD & respiratory conditions
• Emergency oxygen supply
• Hospital & ICU use

MEDICAL SIZES:
🔹 Portable (₹35/day) — 1-2 hours use
🔹 Small (₹50/day)    — 4-6 hours use
🔹 Medium (₹80/day)   — 8-12 hours use
🔹 Large (₹120/day)   — 16-24 hours use
🔹 XL (₹150/day)      — 24+ hours use
🔹 Jumbo (₹200/day)   — Hospital/ICU use

⚠️ Medical cylinders require doctor prescription for certain uses.
📞 Need guidance? Call: +91 98765 43210`
    },

    industrial: {
        patterns: ['industrial','welding','cutting','manufacturing',
                   'factory','workshop','construction','metal'],
        response: `⚙️ Industrial Oxygen Cylinders:

BEST FOR:
• Metal welding & cutting
• Manufacturing processes
• Construction work
• Laboratory use
• Food processing
• Water treatment

INDUSTRIAL SIZES:
🔧 Portable (₹30/day)    — Light tasks
🔧 Small (₹40/day)       — Basic welding
🔧 Medium (₹70/day)      — Regular use
🔧 Large (₹100/day)      — Heavy operations
🔧 Extra Large (₹130/day) — Industrial scale

All industrial cylinders come with:
✅ Pressure gauges
✅ Safety valves
✅ Usage manual`
    },

    thanks: {
        patterns: ['thank','thanks','thank you','thx','ty','great',
                   'awesome','helpful','perfect','good bot','nice'],
        response: `😊 You're very welcome, <%= username %>!

I'm always here to help you 24/7.

Is there anything else you'd like to know about:
• 🫁 Cylinders & booking
• 💰 Prices & discounts
• 🚚 Delivery & tracking
• 🏪 Nearby shops

Feel free to ask anytime! 🌟`
    },

    bye: {
        patterns: ['bye','goodbye','see you','later','exit','quit',
                   'that\'s all','nothing','ok bye','take care'],
        response: `👋 Goodbye, <%= username %>!

Thank you for using OxyRental. Stay safe and healthy! 🌟

Quick links before you go:
🏠 Home page
📦 My Bookings
📞 Emergency: +91 98765 43210

Come back anytime — OxyBot is always here! 🤖💙`
    }
};

// =============================================
// AI RESPONSE ENGINE
// =============================================
function getResponse(input) {
    var msg = input.toLowerCase().trim();

    // Check each knowledge base category
    for(var category in kb) {
        var patterns = kb[category].patterns;
        for(var i = 0; i < patterns.length; i++) {
            if(msg.includes(patterns[i])) {
                return kb[category].response;
            }
        }
    }

    // Smart fallback responses
    if(msg.length < 3) {
        return "Please type a complete question so I can help you better! 😊";
    }

    if(msg.includes('?')) {
        return `🤔 I couldn't find a specific answer to that question.

Let me suggest some topics I can help with:
• 🫁 Cylinder types & availability
• 💰 Pricing & discounts
• 📋 How to book
• 🚚 Order tracking
• 💳 Payment methods
• 🏪 Nearby shops
• 📞 Contact us

Please try asking about one of these topics!`;
    }

    return `🤖 I'm still learning! I didn't quite understand that.

Try asking me:
• "What cylinders are available?"
• "What are the prices?"
• "How do I book?"
• "How to track my order?"
• "What payment methods?"
• "Where are nearby shops?"

Or click a topic button on the left! 😊`;
}

// =============================================
// CHAT FUNCTIONS
// =============================================
function getTime() {
    var now = new Date();
    var h = now.getHours();
    var m = now.getMinutes();
    var ampm = h >= 12 ? 'PM' : 'AM';
    h = h % 12 || 12;
    return h + ':' + (m < 10 ? '0' + m : m) + ' ' + ampm;
}

function addMessage(text, isUser) {
    var messages = document.getElementById('messages');
    var row = document.createElement('div');
    row.className = 'msg-row' + (isUser ? ' user' : '');

    var avatar = document.createElement('div');
    avatar.className = 'msg-avatar ' + (isUser ? 'user-av' : 'bot-av');
    avatar.innerText = isUser ? '👤' : '🤖';

    var msgWrap = document.createElement('div');
    var bubble = document.createElement('div');
    bubble.className = 'msg-bubble ' + (isUser ? 'user-bubble' : 'bot-bubble');
    bubble.innerText = text;

    var time = document.createElement('div');
    time.className = 'msg-time';
    time.innerText = getTime();

    msgWrap.appendChild(bubble);
    msgWrap.appendChild(time);
    row.appendChild(avatar);
    row.appendChild(msgWrap);
    messages.appendChild(row);
    messages.scrollTop = messages.scrollHeight;
}

function sendMessage() {
    var input = document.getElementById('userInput');
    var msg = input.value.trim();
    if(!msg) return;

    // Add user message
    addMessage(msg, true);
    input.value = '';

    // Hide quick replies after first message
    document.getElementById('quickReplies').style.display = 'none';

    // Show typing indicator
    var typingRow = document.getElementById('typingRow');
    typingRow.style.display = 'flex';
    document.getElementById('messages').scrollTop =
        document.getElementById('messages').scrollHeight;

    // Calculate response delay (more realistic)
    var delay = Math.min(800 + msg.length * 15, 2000);

    setTimeout(function() {
        typingRow.style.display = 'none';
        var response = getResponse(msg);
        addMessage(response, false);
    }, delay);
}

function sendQuick(msg) {
    document.getElementById('userInput').value = msg;
    sendMessage();
}

// Focus input on load
window.onload = function() {
    document.getElementById('userInput').focus();
};
</script>
</body>
</html>