
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%!
    public String safe(Object value) {
        if (value == null) return "";
        return String.valueOf(value)
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
    }
%>

<%
    String context = request.getContextPath();

    if (session.getAttribute("userID") == null) {
        response.sendRedirect(context + "/login.jsp");
        return;
    }

    List<Map<String, Object>> claims =
        (List<Map<String, Object>>) request.getAttribute("claims");

    if (claims == null) claims = new ArrayList<>();

    SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM yyyy");

    int totalClaims = claims.size();
    int pendingCount = 0;
    int approvedCount = 0;
    int rejectedCount = 0;
    int completedCount = 0;

    for (Map<String, Object> claim : claims) {
        String status = String.valueOf(claim.get("claimStatus"));

        if ("pending".equalsIgnoreCase(status)) pendingCount++;
        else if ("approved".equalsIgnoreCase(status)) approvedCount++;
        else if ("rejected".equalsIgnoreCase(status)) rejectedCount++;
        else if ("completed".equalsIgnoreCase(status)) completedCount++;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Claims | Findr</title>

    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&family=Playfair+Display:wght@600;700&display=swap" rel="stylesheet">

    <style>
        * { margin:0; padding:0; box-sizing:border-box; }

        body {
            font-family:'DM Sans',sans-serif;
            background:#f6f5f1;
            color:#292720;
            min-height:100vh;
        }

        header {
            background:#25241f;
            padding:18px 7%;
            display:flex;
            justify-content:space-between;
            align-items:center;
            box-shadow:0 4px 15px rgba(0,0,0,.08);
        }

        .logo {
            display:flex;
            align-items:center;
            gap:9px;
            color:white;
            text-decoration:none;
            font-size:25px;
            font-weight:800;
            white-space:nowrap;
        }

        .logo svg {
            width:26px;
            height:26px;
            stroke:#d2aa50;
            stroke-width:2.8;
            fill:none;
        }

        .gold-dot { color:#d2aa50; }

        nav {
            display:flex;
            align-items:center;
            gap:25px;
        }

        nav a {
            color:#d4d0c5;
            text-decoration:none;
            font-size:13px;
            font-weight:600;
        }

        nav a:hover, nav a.active { color:#d2aa50; }

        .container {
            max-width:1150px;
            margin:0 auto;
            padding:48px 25px 70px;
        }

        .heading {
            display:flex;
            justify-content:space-between;
            align-items:flex-end;
            gap:20px;
            margin-bottom:32px;
        }

        .eyebrow {
            color:#a4833e;
            font-size:11px;
            font-weight:800;
            letter-spacing:2px;
            margin-bottom:12px;
        }

        .heading h1 {
            font-family:'Playfair Display',serif;
            font-size:39px;
            margin-bottom:9px;
        }

        .heading h1 span { color:#b18a3c; }

        .heading p {
            color:#817c71;
            font-size:14px;
            line-height:1.6;
        }

        .browse-btn {
            background:#d2aa50;
            color:#25241f;
            padding:13px 20px;
            border-radius:8px;
            text-decoration:none;
            font-size:13px;
            font-weight:800;
            border:0;
            cursor:pointer;
            display:inline-block;
        }

        .browse-btn:hover { background:#bd9540; }

        .summary-grid {
            display:grid;
            grid-template-columns:repeat(4,1fr);
            gap:17px;
            margin-bottom:38px;
        }

        .summary-card {
            background:white;
            border:1px solid #e9e4d9;
            border-radius:13px;
            padding:22px;
            box-shadow:0 5px 18px rgba(0,0,0,.025);
        }

        .summary-label {
            color:#817c71;
            font-size:12px;
            font-weight:600;
            margin-bottom:13px;
        }

        .summary-number {
            font-family:'Playfair Display',serif;
            font-size:34px;
            font-weight:700;
        }

        .pending-card .summary-number { color:#b17b24; }
        .approved-card .summary-number { color:#4b805b; }
        .rejected-card .summary-number { color:#b65d50; }
        .completed-card .summary-number { color:#39764b; }

        .summary-line {
            width:34px;
            height:3px;
            background:#d2aa50;
            border-radius:5px;
            margin-top:13px;
        }

        .section-heading {
            display:flex;
            justify-content:space-between;
            align-items:center;
            margin-bottom:20px;
        }

        .section-heading h2 {
            font-family:'Playfair Display',serif;
            font-size:25px;
        }

        .section-heading span {
            color:#817c71;
            font-size:12px;
        }

        .claim-card {
            background:white;
            border:1px solid #e9e4d9;
            border-radius:14px;
            padding:25px;
            margin-bottom:18px;
            box-shadow:0 5px 20px rgba(0,0,0,.035);
        }

        .card-top {
            display:flex;
            justify-content:space-between;
            align-items:flex-start;
            gap:15px;
            padding-bottom:20px;
            border-bottom:1px solid #eeeae2;
        }

        .item-label {
            color:#a4833e;
            font-size:10px;
            font-weight:800;
            letter-spacing:1.5px;
            text-transform:uppercase;
            margin-bottom:8px;
        }

        .card-top h3 {
            font-family:'Playfair Display',serif;
            font-size:22px;
            overflow-wrap:anywhere;
        }

        .claim-id {
            color:#999285;
            font-size:11px;
            margin-top:7px;
        }

        .status {
            padding:8px 14px;
            border-radius:30px;
            font-size:11px;
            font-weight:800;
            text-transform:capitalize;
            white-space:nowrap;
        }

        .pending { background:#fff2d9; color:#a36d16; }
        .approved { background:#e5f2e7; color:#39764b; }
        .rejected { background:#f9e8e5; color:#ac5044; }
        .disputed { background:#f2e8fb; color:#8051a5; }
        .other { background:#eeece7; color:#696457; }

        .details {
            display:grid;
            grid-template-columns:repeat(3,1fr);
            gap:22px;
            padding:23px 0;
        }

        .detail-label {
            display:block;
            color:#999285;
            font-size:11px;
            font-weight:600;
            margin-bottom:7px;
        }

        .detail-value {
            color:#39362e;
            font-size:13px;
            font-weight:700;
            overflow-wrap:anywhere;
        }

        .message {
            background:#f8f7f3;
            border-left:3px solid #d2aa50;
            border-radius:0 9px 9px 0;
            padding:17px 19px;
        }

        .message-title {
            display:block;
            color:#8f7136;
            font-size:10px;
            font-weight:800;
            letter-spacing:1px;
            text-transform:uppercase;
            margin-bottom:8px;
        }

        .message p {
            color:#666157;
            font-size:13px;
            line-height:1.7;
            overflow-wrap:anywhere;
        }

        .handover-box {
            margin-top:18px;
            padding:18px;
            background:#eef6ef;
            border:1px solid #d5e8d8;
            border-radius:10px;
            color:#39764b;
            font-size:13px;
            line-height:1.8;
        }

        .handover-box strong {
            display:block;
            margin-bottom:7px;
            font-size:14px;
        }

        .handover-btn {
            margin-top:13px;
            padding:11px 17px;
            background:#39764b;
            color:white;
            border:0;
            border-radius:7px;
            font-weight:700;
            cursor:pointer;
        }

        .handover-btn:hover { background:#2d603c; }

        .dispute-note {
            margin-top:18px;
            padding:16px 18px;
            background:#f2e8fb;
            border-radius:9px;
            color:#8051a5;
            font-size:13px;
            line-height:1.6;
        }

        .dispute-btn {
            margin-top:12px;
            padding:11px 17px;
            background:#8051a5;
            color:white;
            border:0;
            border-radius:7px;
            font-weight:700;
            cursor:pointer;
        }

        .feedback {
            padding:14px 18px;
            border-radius:8px;
            margin-bottom:20px;
            font-size:13px;
        }

        .success {
            background:#e5f2e7;
            color:#39764b;
        }

        .error {
            background:#f9e8e5;
            color:#ac5044;
        }

        .empty {
            background:white;
            border:1px solid #e9e4d9;
            border-radius:15px;
            padding:65px 25px;
            text-align:center;
        }

        .empty h2 {
            font-family:'Playfair Display',serif;
            font-size:26px;
            margin-bottom:10px;
        }

        .empty p {
            color:#817c71;
            font-size:13px;
            line-height:1.7;
            margin-bottom:23px;
        }

        @media(max-width:850px) {
            .summary-grid { grid-template-columns:repeat(2,1fr); }
            .details { grid-template-columns:repeat(2,1fr); }
            header { padding:18px 5%; }
            nav { gap:15px; }
        }

        @media(max-width:600px) {
            header { flex-direction:column; gap:18px; }
            nav { flex-wrap:wrap; justify-content:center; gap:14px; }
            .container { padding:35px 16px 50px; }
            .heading { flex-direction:column; align-items:flex-start; }
            .heading h1 { font-size:32px; }
            .summary-card { padding:17px; }
            .summary-number { font-size:29px; }
            .card-top { flex-direction:column; }
            .details { grid-template-columns:1fr 1fr; gap:18px 12px; }
            .claim-card { padding:19px; }
        }
    </style>
</head>

<body>

<header>
    <a href="<%= context %>/dashboard" class="logo">
        <svg viewBox="0 0 40 40" aria-hidden="true">
            <circle cx="16" cy="16" r="10"></circle>
            <path d="M23.5 23.5 L34 34"></path>
        </svg>
        <span>Findr<span class="gold-dot">.</span></span>
    </a>

    <nav>
        <a href="<%= context %>/dashboard">Dashboard</a>
        <a href="<%= context %>/items">Browse Items</a>
        <a href="<%= context %>/my-claims" class="active">My Claims</a>
        <a href="<%= context %>/finder-claims">Incoming Claims</a>
        <a href="<%= context %>/logout">Logout</a>
    </nav>
</header>

<main class="container">

    <section class="heading">
        <div>
            <p class="eyebrow">YOUR ACTIVITY</p>
            <h1>My <span>Claims.</span></h1>
            <p>Keep track of the items you've claimed and their latest status.</p>
        </div>

        <a href="<%= context %>/items" class="browse-btn">
            + Browse Found Items
        </a>
    </section>

    <% if ("success".equals(request.getParameter("dispute"))) { %>
        <div class="feedback success">
            Your dispute has been submitted successfully.
        </div>
    <% } %>

    <% if ("success".equals(request.getParameter("handover"))) { %>
        <div class="feedback success">
            Your confirmation has been recorded. The claim will be completed after both students confirm the handover.
        </div>
    <% } %>

    <section class="summary-grid">
        <div class="summary-card">
            <p class="summary-label">Total Claims</p>
            <div class="summary-number"><%= totalClaims %></div>
            <div class="summary-line"></div>
        </div>

        <div class="summary-card pending-card">
            <p class="summary-label">Pending</p>
            <div class="summary-number"><%= pendingCount %></div>
            <div class="summary-line"></div>
        </div>

        <div class="summary-card approved-card">
            <p class="summary-label">Approved</p>
            <div class="summary-number"><%= approvedCount %></div>
            <div class="summary-line"></div>
        </div>

        <div class="summary-card completed-card">
            <p class="summary-label">Completed</p>
            <div class="summary-number"><%= completedCount %></div>
            <div class="summary-line"></div>
        </div>
    </section>

    <section>
        <div class="section-heading">
            <h2>Submitted Claims</h2>
            <span><%= totalClaims %> records</span>
        </div>

        <% if (claims.isEmpty()) { %>
            <div class="empty">
                <h2>No Claims Yet</h2>
                <p>
                    You haven't submitted any claims yet.<br>
                    Browse found items to see if something belongs to you.
                </p>
                <a href="<%= context %>/items" class="browse-btn">
                    Browse Found Items
                </a>
            </div>
        <% } else { %>

            <% for (Map<String, Object> claim : claims) {

                String status = String.valueOf(claim.get("claimStatus"));
                boolean isDisputed = Boolean.TRUE.equals(claim.get("isDisputed"));

                String statusClass = "other";

                if (isDisputed) {
                    statusClass = "disputed";
                } else if ("pending".equalsIgnoreCase(status)) {
                    statusClass = "pending";
                } else if ("approved".equalsIgnoreCase(status)) {
                    statusClass = "approved";
                } else if ("completed".equalsIgnoreCase(status)) {
                    statusClass = "approved";
                } else if ("rejected".equalsIgnoreCase(status)) {
                    statusClass = "rejected";
                }

                String displayStatus = isDisputed ? "Disputed" : status;

                Object submittedDate = claim.get("createdAt");
                String formattedDate = "Not available";

                if (submittedDate instanceof Date) {
                    formattedDate = dateFormat.format((Date) submittedDate);
                }

                boolean claimantConfirmed =
                    Boolean.TRUE.equals(claim.get("claimantConfirmed"));

                boolean finderConfirmed =
                    Boolean.TRUE.equals(claim.get("finderConfirmed"));
            %>

                <article class="claim-card">

                    <div class="card-top">
                        <div>
                            <p class="item-label">Claimed Item</p>
                            <h3><%= safe(claim.get("itemName")) %></h3>
                            <p class="claim-id">
                                Claim Reference #<%= safe(claim.get("claimID")) %>
                            </p>
                        </div>

                        <span class="status <%= statusClass %>">
                            <%= safe(displayStatus) %>
                        </span>
                    </div>

                    <div class="details">
                        <div>
                            <span class="detail-label">Item Type</span>
                            <span class="detail-value">
                                <%= safe(claim.get("itemType")) %>
                            </span>
                        </div>

                        <div>
                            <span class="detail-label">Location</span>
                            <span class="detail-value">
                                <%= safe(claim.get("location")) %>
                            </span>
                        </div>

                        <div>
                            <span class="detail-label">Item Date</span>
                            <span class="detail-value">
                                <%= claim.get("itemDate") == null
                                    ? "Not specified"
                                    : safe(claim.get("itemDate")) %>
                            </span>
                        </div>

                        <div>
                            <span class="detail-label">Submitted On</span>
                            <span class="detail-value"><%= formattedDate %></span>
                        </div>
                    </div>

                    <div class="message">
                        <span class="message-title">Your Claim Message</span>
                        <p><%= safe(claim.get("claimMessage")) %></p>
                    </div>

                    <% if ("approved".equalsIgnoreCase(status) && !isDisputed) { %>

                        <div class="handover-box">
                            <strong>Handover Progress</strong>

                            Your confirmation:
                            <%= claimantConfirmed ? "Confirmed" : "Not confirmed yet" %><br>

                            Finder confirmation:
                            <%= finderConfirmed ? "Confirmed" : "Awaiting finder" %>

                            <% if (!claimantConfirmed) { %>
                                <form action="<%= context %>/confirm-handover"
                                      method="post"
                                      onsubmit="return confirm('Confirm that you have physically received this item?');">

                                    <input type="hidden" name="claimID"
                                           value="<%= safe(claim.get("claimID")) %>">

                                    <button type="submit" class="handover-btn">
                                        Confirm Item Received
                                    </button>
                                </form>
                            <% } %>
                        </div>

                    <% } else if ("completed".equalsIgnoreCase(status)) { %>

                        <div class="handover-box">
                            <strong>Handover Completed</strong>
                            Both students have confirmed the handover. This claim is now completed.
                        </div>

                    <% } %>

                    <% if ("rejected".equalsIgnoreCase(status) && !isDisputed) { %>

                        <div class="dispute-note">
                            Your claim was rejected. If you believe this decision is incorrect,
                            you can raise a dispute for admin review.

                            <form action="<%= context %>/raise-dispute"
                                  method="post"
                                  onsubmit="return confirm('Are you sure you want to raise a dispute?');">

                                <input type="hidden" name="claimID"
                                       value="<%= safe(claim.get("claimID")) %>">

                                <button type="submit" class="dispute-btn">
                                    Raise Dispute
                                </button>
                            </form>
                        </div>

                    <% } else if (isDisputed) { %>

                        <div class="dispute-note">
                            Your dispute has been submitted and is waiting for admin review.
                        </div>

                    <% } %>

                </article>

            <% } %>

        <% } %>
    </section>

</main>

</body>
</html>
