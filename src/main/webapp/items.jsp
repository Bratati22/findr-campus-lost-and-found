
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List,java.util.Map" %>

<%
    if (session.getAttribute("userID") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    List<Map<String, Object>> items =
        (List<Map<String, Object>>) request.getAttribute("items");

    String context = request.getContextPath();
    int loggedInUserID = (Integer) session.getAttribute("userID");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Browse Items | Findr</title>

    <link rel="stylesheet" href="<%= context %>/css/items.css">

    <style>
        .item-actions {
            display: flex;
            gap: 10px;
            margin-top: 20px;
            flex-wrap: wrap;
        }

        .item-action {
            flex: 1;
            min-width: 120px;
            text-align: center;
            padding: 12px 14px;
            border-radius: 8px;
            text-decoration: none;
            font-size: 12px;
            font-weight: 700;
            transition: .2s;
        }

        .view-details {
            background: #171613;
            color: white;
        }

        .view-details:hover {
            background: #39352d;
        }

        .claim-item {
            background: #d2aa50;
            color: #171613;
        }

        .claim-item:hover {
            background: #e2bd6e;
        }

        .reported-by-you {
            background: #eae7df;
            color: #716b60;
            cursor: default;
        }
    </style>
</head>

<body>

<div class="items-page">

    <header class="page-top">

        <div>
            <p class="eyebrow">THE CAMPUS COMMUNITY</p>

            <h1>Lost & Found Items</h1>

            <p class="page-description">
                Browse items reported by your campus community.
                Maybe what you're looking for is already here.
            </p>
        </div>

        <a href="<%= context %>/dashboard" class="back-link">
            <span>←</span> Back to Dashboard
        </a>

    </header>

    <section class="items-toolbar">
        <div class="results-label">
            Showing <strong><%= items != null ? items.size() : 0 %></strong>
            reported items
        </div>
    </section>

    <section class="items-grid">

        <% if (items != null && !items.isEmpty()) { %>

            <% for (Map<String, Object> item : items) {

                String itemType = String.valueOf(item.get("itemType"));
                String imagePath = (String) item.get("imagePath");

                String imageUrl = "";

                if (imagePath != null && !imagePath.trim().isEmpty()) {
                    imagePath = imagePath.trim();

                    if (imagePath.startsWith("http://")
                            || imagePath.startsWith("https://")) {
                        imageUrl = imagePath;
                    } else {
                        imageUrl = context + "/" +
                            imagePath.replaceFirst("^/+", "");
                    }
                }

                Object itemID = item.get("itemID");

                boolean isFound = "found".equalsIgnoreCase(itemType);

                int reporterID = ((Number) item.get("userID")).intValue();

                boolean isMyItem = reporterID == loggedInUserID;

                boolean canClaim = isFound && !isMyItem;
            %>

            <article class="item-card">

                <div class="item-image-wrap">

                    <% if (!imageUrl.isEmpty()) { %>

                        <img
                            src="<%= imageUrl %>"
                            alt="<%= item.get("itemName") %>"
                            class="item-image"
                            onerror="this.style.display='none'; this.nextElementSibling.style.display='grid';"
                        >

                        <div class="image-placeholder" style="display:none;">
                            ✧
                        </div>

                    <% } else { %>

                        <div class="image-placeholder">✧</div>

                    <% } %>

                </div>

                <div class="item-content">

                    <div class="item-card-top">

                        <span class="item-type <%= isFound ? "type-found" : "type-lost" %>">
                            <%= itemType %>
                        </span>

                        <span class="item-status">
                            <%= item.get("status") %>
                        </span>

                    </div>

                    <h3><%= item.get("itemName") %></h3>

                    <p class="item-description">
                        <%= item.get("description") != null
                            ? item.get("description")
                            : "No description provided." %>
                    </p>

                    <div class="item-details">

                        <div class="detail-row">
                            <span class="detail-label">Category</span>
                            <span class="detail-value"><%= item.get("category") %></span>
                        </div>

                        <div class="detail-row">
                            <span class="detail-label">Location</span>
                            <span class="detail-value"><%= item.get("location") %></span>
                        </div>

                        <div class="detail-row">
                            <span class="detail-label">Date</span>
                            <span class="detail-value"><%= item.get("itemDate") %></span>
                        </div>

                        <div class="detail-row">
                            <span class="detail-label">Contact</span>
                            <span class="detail-value contact-value"><%= item.get("contactNumber") %></span>
                        </div>

                        <div class="detail-row">
                            <span class="detail-label">Reported by</span>
                            <span class="detail-value"><%= item.get("reportedBy") %></span>
                        </div>

                    </div>

                    <div class="item-actions">

                        <a class="item-action view-details"
                           href="<%= context %>/item-details?id=<%= itemID %>">
                            View Details →
                        </a>

                        <% if (canClaim) { %>

                            <a class="item-action claim-item"
                               href="<%= context %>/claim?id=<%= itemID %>">
                                Claim This Item
                            </a>

                        <% } else if (isMyItem) { %>

                            <span class="item-action reported-by-you">
                                Reported by You
                            </span>

                        <% } %>

                    </div>

                </div>

            </article>

            <% } %>

        <% } else { %>

            <div class="empty-state">

                <div class="empty-icon">✧</div>

                <h2>No items reported yet</h2>

                <p>
                    There are no lost or found reports available right now.
                    Be the first to help your campus community.
                </p>

                <a href="<%= context %>/report-item.jsp">
                    Report an Item
                </a>

            </div>

        <% } %>

    </section>

    <footer class="page-footer">
        Find it. Claim it. Return it. <span>♥</span>
    </footer>

</div>

</body>
</html>
