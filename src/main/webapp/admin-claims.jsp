
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%!
    public String safeAdmin(Object value) {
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

    if (session.getAttribute("userID") == null ||
        !"admin".equalsIgnoreCase(
            String.valueOf(session.getAttribute("role")))) {
        response.sendRedirect(context + "/login.jsp");
        return;
    }

    List<Map<String, Object>> claims =
        (List<Map<String, Object>>) request.getAttribute("claims");

    if (claims == null) claims = new ArrayList<>();

    int pending = 0;
    int approved = 0;
    int rejected = 0;
    int completed = 0;
    int disputed = 0;
    int awaitingAdmin = 0;

    for (Map<String, Object> c : claims) {
        String s = String.valueOf(c.get("claimStatus"));
        boolean d = Boolean.TRUE.equals(c.get("isDisputed"));

        if (d) disputed++;
        if ("pending".equalsIgnoreCase(s)) pending++;
        if ("approved".equalsIgnoreCase(s)) approved++;
        if ("rejected".equalsIgnoreCase(s)) rejected++;
        if ("completed".equalsIgnoreCase(s)) completed++;
        if ("awaiting_admin".equalsIgnoreCase(s)) awaitingAdmin++;
    }

    SimpleDateFormat df = new SimpleDateFormat("dd MMM yyyy, hh:mm a");
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Findr | Monitor Claims</title>

<link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&family=Playfair+Display:wght@600;700&display=swap" rel="stylesheet">

<style>
* {
    box-sizing:border-box;
    margin:0;
    padding:0;
}

body {
    font-family:'DM Sans',sans-serif;
    background:#f5f4f0;
    color:#292720;
}

.sidebar {
    width:245px;
    background:#25241f;
    color:#fff;
    position:fixed;
    inset:0 auto 0 0;
    padding:30px 22px;
    display:flex;
    flex-direction:column;
}

.logo {
    color:#fff;
    text-decoration:none;
    font-size:26px;
    font-weight:800;
    margin-bottom:48px;
}

.logo span {
    color:#d2aa50;
}

.menu-label {
    font-size:10px;
    letter-spacing:2px;
    color:#8e897d;
    font-weight:800;
    margin-bottom:18px;
}

nav {
    display:grid;
    gap:9px;
}

nav a, .logout {
    text-decoration:none;
    color:#c9c4b8;
    padding:12px 14px;
    border-radius:7px;
    font-size:13px;
    font-weight:600;
}

nav a:hover, nav a.active {
    background:#3a3830;
    color:#e0bb69;
}

.sidebar-bottom {
    margin-top:auto;
}

.main {
    margin-left:245px;
    padding:35px 4%;
    max-width:1600px;
}

.topbar {
    display:flex;
    justify-content:space-between;
    align-items:center;
    color:#898477;
    font-size:12px;
    padding-bottom:22px;
    border-bottom:1px solid #e6e1d7;
}

.admin-tag {
    color:#9a7736;
    background:#f1e8d6;
    padding:8px 13px;
    border-radius:20px;
    font-size:10px;
    font-weight:800;
    letter-spacing:1px;
}

.welcome {
    padding:38px 0 26px;
}

.eyebrow {
    color:#a4833e;
    font-size:10px;
    letter-spacing:2px;
    font-weight:800;
    margin-bottom:12px;
}

h1 {
    font-family:'Playfair Display',serif;
    font-size:36px;
    margin-bottom:10px;
}

h1 span {
    color:#b18a3c;
}

.subtitle {
    color:#817c71;
    font-size:13px;
    line-height:1.7;
}

.stats {
    display:grid;
    grid-template-columns:repeat(6,minmax(110px,1fr));
    gap:13px;
    margin:10px 0 32px;
}

.stat {
    background:#fff;
    border:1px solid #e9e4d9;
    border-radius:10px;
    padding:18px;
}

.stat p {
    color:#898477;
    font-size:10px;
    font-weight:800;
    letter-spacing:1px;
}

.stat h2 {
    font-size:27px;
    margin-top:10px;
}

.section-title {
    font-family:'Playfair Display',serif;
    font-size:24px;
    margin-bottom:16px;
}

.note {
    padding:14px 17px;
    background:#f1eadb;
    color:#80632f;
    border-radius:8px;
    font-size:12px;
    line-height:1.7;
    margin-bottom:22px;
}

.claim {
    background:#fff;
    border:1px solid #e9e4d9;
    border-radius:11px;
    padding:22px;
    margin-bottom:16px;
}

.claim-top {
    display:flex;
    justify-content:space-between;
    gap:14px;
    align-items:flex-start;
    padding-bottom:15px;
    border-bottom:1px solid #eeeae2;
}

.item-label {
    color:#a4833e;
    font-size:10px;
    font-weight:800;
    letter-spacing:1.5px;
    margin-bottom:7px;
}

h3 {
    font-family:'Playfair Display',serif;
    font-size:21px;
}

.claim-id {
    color:#999285;
    font-size:11px;
    margin-top:5px;
}

.status {
    border-radius:20px;
    padding:7px 12px;
    font-size:10px;
    font-weight:800;
    text-transform:capitalize;
    white-space:nowrap;
}

.pending {
    background:#fff2d9;
    color:#a36d16;
}

.approved {
    background:#e5f2e7;
    color:#39764b;
}

.rejected {
    background:#f9e8e5;
    color:#ac5044;
}

.completed {
    background:#e5f2e7;
    color:#39764b;
}

.disputed {
    background:#f2e8fb;
    color:#8051a5;
}

.awaiting_admin {
    background:#fff2d9;
    color:#a36d16;
}

.details {
    display:grid;
    grid-template-columns:repeat(4,minmax(120px,1fr));
    gap:15px;
    padding:18px 0;
}

.detail-label {
    display:block;
    color:#999285;
    font-size:10px;
    margin-bottom:6px;
}

.detail-value {
    font-size:12px;
    font-weight:700;
    overflow-wrap:anywhere;
}

.message {
    background:#f8f7f3;
    border-left:3px solid #d2aa50;
    padding:14px;
    border-radius:0 7px 7px 0;
    color:#69645a;
    font-size:12px;
    line-height:1.7;
    overflow-wrap:anywhere;
}

.message strong {
    display:block;
    color:#a4833e;
    font-size:10px;
    letter-spacing:1px;
    margin-bottom:5px;
}

.handover {
    margin-top:15px;
    padding:14px;
    background:#f2f6f0;
    border-radius:8px;
    color:#506b4f;
    font-size:12px;
    line-height:1.8;
}

.handover strong {
    display:block;
    margin-bottom:5px;
}

.empty {
    background:#fff;
    padding:45px 20px;
    text-align:center;
    border:1px solid #e9e4d9;
    border-radius:10px;
    color:#817c71;
    font-size:13px;
}

.close-button {
    background:#39764b;
    color:white;
    padding:12px 18px;
    border:0;
    border-radius:7px;
    font-weight:700;
    cursor:pointer;
    margin-top:12px;
}

.close-button:hover {
    background:#2d603c;
}

@media(max-width:1100px) {
    .stats {
        grid-template-columns:repeat(3,1fr);
    }
}

@media(max-width:1000px) {
    .sidebar {
        width:205px;
    }

    .main {
        margin-left:205px;
    }

    .details {
        grid-template-columns:repeat(2,1fr);
    }
}

@media(max-width:650px) {
    .sidebar {
        position:static;
        width:100%;
        padding:18px;
    }

    .logo {
        margin-bottom:18px;
    }

    nav {
        grid-template-columns:repeat(2,1fr);
    }

    .main {
        margin-left:0;
        padding:22px 16px;
    }

    .stats {
        grid-template-columns:repeat(2,1fr);
    }

    h1 {
        font-size:30px;
    }

    .claim-top {
        flex-direction:column;
    }

    .details {
        grid-template-columns:repeat(2,1fr);
    }
}
</style>
</head>

<body>

<aside class="sidebar">

    <a class="logo" href="<%= context %>/admin-dashboard">
        Findr<span>.</span>
    </a>

    <p class="menu-label">ADMIN MENU</p>

    <nav>
        <a href="<%= context %>/admin-dashboard">Dashboard</a>
        <a href="<%= context %>/admin-items">Manage Reports</a>
        <a class="active" href="<%= context %>/admin-claims">Monitor Claims</a>
        <a href="<%= context %>/admin-disputes">Disputed Claims</a>
        <a href="<%= context %>/admin-users">Manage Students</a>
    </nav>

    <div class="sidebar-bottom">
        <a class="logout" href="<%= context %>/logout">Logout</a>
    </div>

</aside>

<main class="main">

    <header class="topbar">
        <span>Workspace / Monitor Claims</span>
        <span class="admin-tag">ADMINISTRATOR</span>
    </header>

    <% if ("success".equals(request.getParameter("closure"))) { %>
        <div class="note">
            Request closed successfully. The item has been removed from active listings.
        </div>
    <% } else if ("notready".equals(request.getParameter("closure"))) { %>
        <div class="note">
            This request is not ready for closure. Both student confirmations
            and an active item are required.
        </div>
    <% } %>

    <section class="welcome">
        <p class="eyebrow">CLAIM MANAGEMENT</p>

        <h1>Monitor <span>Claims.</span></h1>

        <p class="subtitle">
            View claim activity, finder decisions, disputes and handover confirmations.
            Claim approval is handled by the student who reported the found item.
        </p>
    </section>

    <section class="stats">

        <article class="stat">
            <p>TOTAL CLAIMS</p>
            <h2><%= claims.size() %></h2>
        </article>

        <article class="stat">
            <p>PENDING</p>
            <h2><%= pending %></h2>
        </article>

        <article class="stat">
            <p>APPROVED</p>
            <h2><%= approved %></h2>
        </article>

        <article class="stat">
            <p>COMPLETED</p>
            <h2><%= completed %></h2>
        </article>

        <article class="stat">
            <p>DISPUTED</p>
            <h2><%= disputed %></h2>
        </article>

        <article class="stat">
            <p>AWAITING ADMIN CLOSURE</p>
            <h2><%= awaitingAdmin %></h2>
        </article>

    </section>

    <div class="note">
        <strong>Admin monitoring:</strong>
        Finders approve or reject claims. A handover is completed only after
        both the claimant and finder confirm. Once both students confirm,
        the request appears as awaiting admin closure. The admin must close
        the request before the item is removed from active listings.
    </div>

    <h2 class="section-title">All Claim Records</h2>

    <% if (claims.isEmpty()) { %>

        <div class="empty">
            No claim records are available yet.
        </div>

    <% } else { %>

        <% for (Map<String, Object> claim : claims) {

            String status = String.valueOf(claim.get("claimStatus"));

            boolean isDisputed =
                Boolean.TRUE.equals(claim.get("isDisputed"));

            boolean claimantConfirmed =
                Boolean.TRUE.equals(claim.get("claimantConfirmed"));

            boolean finderConfirmed =
                Boolean.TRUE.equals(claim.get("finderConfirmed"));

            String statusClass = "pending";

            if (isDisputed) {
                statusClass = "disputed";
            } else if ("approved".equalsIgnoreCase(status)) {
                statusClass = "approved";
            } else if ("rejected".equalsIgnoreCase(status)) {
                statusClass = "rejected";
            } else if ("completed".equalsIgnoreCase(status)) {
                statusClass = "completed";
            } else if ("awaiting_admin".equalsIgnoreCase(status)) {
                statusClass = "awaiting_admin";
            }

            Object created = claim.get("createdAt");

            String createdText = created == null
                ? "Not available"
                : df.format((java.util.Date) created);

            Object handoverDate = claim.get("handoverCompletedAt");
        %>

        <article class="claim">

            <div class="claim-top">

                <div>
                    <p class="item-label">CLAIMED ITEM</p>

                    <h3>
                        <%= safeAdmin(claim.get("itemName")) %>
                    </h3>

                    <p class="claim-id">
                        Claim #<%= safeAdmin(claim.get("claimID")) %>
                        · Item #<%= safeAdmin(claim.get("itemID")) %>
                    </p>
                </div>

                <span class="status <%= statusClass %>">
                    <%= isDisputed ? "Disputed" : safeAdmin(status.replace("_", " ")) %>
                </span>

            </div>

            <div class="details">

                <div>
                    <span class="detail-label">Claimant</span>
                    <span class="detail-value">
                        <%= safeAdmin(claim.get("claimantName")) %>
                    </span>
                </div>

                <div>
                    <span class="detail-label">Finder / Reporter</span>
                    <span class="detail-value">
                        <%= safeAdmin(claim.get("finderName")) %>
                    </span>
                </div>

                <div>
                    <span class="detail-label">Item Type</span>
                    <span class="detail-value">
                        <%= safeAdmin(claim.get("itemType")) %>
                    </span>
                </div>

                <div>
                    <span class="detail-label">Submitted</span>
                    <span class="detail-value">
                        <%= createdText %>
                    </span>
                </div>

            </div>

            <div class="message">
                <strong>CLAIMANT'S MESSAGE</strong>
                <%= safeAdmin(claim.get("claimMessage")) %>
            </div>

            <% if ("approved".equalsIgnoreCase(status) ||
                   "awaiting_admin".equalsIgnoreCase(status) ||
                   "completed".equalsIgnoreCase(status)) { %>

                <div class="handover">

                    <strong>Handover Confirmation</strong>

                    Claimant:
                    <%= claimantConfirmed ? "Confirmed" : "Awaiting confirmation" %>
                    <br>

                    Finder:
                    <%= finderConfirmed ? "Confirmed" : "Awaiting confirmation" %>

                    <% if (handoverDate != null) { %>
                        <br>
                        Both confirmations received on:
                        <%= df.format((java.util.Date) handoverDate) %>
                    <% } %>

                </div>

            <% } %>

            <% if ("awaiting_admin".equalsIgnoreCase(status)
                    && claimantConfirmed
                    && finderConfirmed
                    && !isDisputed) { %>

                <div class="note" style="margin-top:15px;">
                    Both students have confirmed the handover.
                    This request is waiting for final admin approval
                    before the item is removed from active listings.
                </div>

                <form action="<%= context %>/admin-claims"
                      method="post"
                      onsubmit="return confirm('Close this request and archive the item from active listings?');">

                    <input type="hidden"
                           name="claimID"
                           value="<%= safeAdmin(claim.get("claimID")) %>">

                    <button type="submit" class="close-button">
                        Close Request &amp; Archive Item
                    </button>

                </form>

            <% } %>

            <% if (isDisputed) { %>

                <div class="handover">

                    This claim is currently disputed and awaiting admin review.

                    <a href="<%= context %>/admin-disputes"
                       style="color:#8051a5;font-weight:800;">
                        Open Disputed Claims
                    </a>

                </div>

            <% } %>

        </article>

        <% } %>

    <% } %>

</main>

</body>
</html>
