
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List,java.util.Map" %>

<%!
    public String safeDispute(Object value) {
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

    List<Map<String, Object>> disputes =
        (List<Map<String, Object>>) request.getAttribute("disputes");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Findr | Disputed Claims</title>

    <link rel="stylesheet" href="<%= context %>/css/admin-dashboard.css">
    <link rel="stylesheet" href="<%= context %>/css/admin-disputes.css">

    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Playfair+Display:wght@600;700&display=swap" rel="stylesheet">

    <style>
        .sidebar .logo {
            display: flex;
            align-items: center;
            gap: 9px;
            color: white;
            text-decoration: none;
            font-family: 'DM Sans', sans-serif;
            font-size: 25px;
            font-weight: 700;
            margin-bottom: 65px;
            white-space: nowrap;
        }

        .sidebar .logo svg {
            width: 25px;
            height: 25px;
            flex-shrink: 0;
            stroke: #d2aa50;
            stroke-width: 2.8;
            fill: none;
        }

        .sidebar .logo span {
            color: white;
        }

        .sidebar .logo .gold-dot {
            color: #d2aa50;
        }
    </style>
</head>

<body>

<aside class="sidebar">

    <a class="logo" href="<%= context %>/admin-dashboard">
        <svg viewBox="0 0 40 40" aria-hidden="true">
            <circle cx="16" cy="16" r="10"></circle>
            <path d="M23.5 23.5 L34 34"></path>
        </svg>
        <span>Findr<span class="gold-dot">.</span></span>
    </a>

    <p class="menu-label">ADMIN MENU</p>

    <a href="<%= context %>/admin-dashboard">Dashboard</a>
    <a href="<%= context %>/admin-items">Manage Reports</a>
    <a href="<%= context %>/admin-claims">Manage Claims</a>
    <a class="active" href="<%= context %>/admin-disputes">Disputed Claims</a>
    <a href="<%= context %>/admin-users">Manage Students</a>

    <div class="sidebar-bottom">
        <a href="<%= context %>/logout">Logout</a>
    </div>

</aside>

<main class="main">

    <div class="topbar">
        <span>Workspace / Disputed Claims</span>
        <span class="admin-tag">ADMINISTRATOR</span>
    </div>

    <section class="dispute-heading">
        <p class="eyebrow">CAMPUS MANAGEMENT</p>
        <h1>Disputed <span>Claims.</span></h1>
        <p>Investigate disputed claims and record the final resolution.</p>
    </section>

    <% if ("success".equals(request.getParameter("updated"))) { %>
        <div class="success-message">
            Dispute resolved successfully.
        </div>
    <% } else if ("notfound".equals(request.getParameter("updated"))) { %>
        <div class="info-message">
            This dispute was already resolved or could not be found.
        </div>
    <% } else if ("conflict".equals(request.getParameter("updated"))) { %>
        <div class="info-message">
            This claim cannot be approved because another claim for this item
            has already been approved or completed. Review the case before
            taking further action.
        </div>
    <% } %>

    <section class="disputes-panel">

        <div class="panel-heading">
            <div>
                <h2>Cases Requiring Attention</h2>
                <p>Only claims currently marked as disputed appear here.</p>
            </div>

            <span class="dispute-count">
                <%= disputes == null ? 0 : disputes.size() %> Disputes
            </span>
        </div>

        <% if (disputes == null || disputes.isEmpty()) { %>

            <div class="empty-state">
                <div class="empty-icon">✓</div>
                <h3>No disputed claims</h3>
                <p>There are currently no disputed claims requiring review.</p>
            </div>

        <% } else { %>

            <div class="disputes-list">

                <% for (Map<String, Object> dispute : disputes) { %>

                    <article class="dispute-card">

                        <div class="dispute-top">
                            <div>
                                <span class="dispute-id">
                                    CASE #<%= safeDispute(dispute.get("claimID")) %>
                                </span>

                                <h3>
                                    <%= safeDispute(dispute.get("itemName")) %>
                                </h3>

                                <p class="item-type">
                                    <%= safeDispute(dispute.get("itemType")) %> item
                                    · Item #<%= safeDispute(dispute.get("itemID")) %>
                                </p>
                            </div>

                            <span class="disputed-label">UNDER REVIEW</span>
                        </div>

                        <div class="dispute-details">

                            <div>
                                <small>CLAIMANT</small>
                                <strong>
                                    <%= safeDispute(dispute.get("claimantName")) %>
                                </strong>
                            </div>

                            <div>
                                <small>CLAIM SUBMITTED</small>
                                <strong>
                                    <%= safeDispute(dispute.get("createdAt")) %>
                                </strong>
                            </div>

                            <div>
                                <small>PREVIOUS STATUS</small>
                                <strong>
                                    <%= safeDispute(dispute.get("claimStatus")) %>
                                </strong>
                            </div>

                        </div>

                        <div class="message-box">
                            <small>CLAIM MESSAGE</small>
                            <p>
                                <%= safeDispute(dispute.get("claimMessage")) %>
                            </p>
                        </div>

                        <form action="<%= context %>/admin-disputes"
                              method="post"
                              class="resolution-form"
                              onsubmit="return confirm('Confirm this dispute resolution?');">

                            <input type="hidden"
                                   name="claimId"
                                   value="<%= safeDispute(dispute.get("claimID")) %>">

                            <label for="notes-<%= safeDispute(dispute.get("claimID")) %>">
                                ADMIN REVIEW NOTES
                            </label>

                            <textarea
                                id="notes-<%= safeDispute(dispute.get("claimID")) %>"
                                name="adminNotes"
                                rows="3"
                                placeholder="Write the reason for your decision..."><%= safeDispute(dispute.get("adminNotes")) %></textarea>

                            <div class="resolution-actions">

                                <button type="submit"
                                        name="decision"
                                        value="approved"
                                        class="approve-btn">
                                    Approve Claim
                                </button>

                                <button type="submit"
                                        name="decision"
                                        value="rejected"
                                        class="reject-btn">
                                    Reject Claim
                                </button>

                            </div>

                        </form>

                    </article>

                <% } %>

            </div>

        <% } %>

    </section>

</main>

</body>
</html>
