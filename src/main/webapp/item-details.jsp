
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>

<%
    if (session.getAttribute("userID") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    Map<String, Object> item =
        (Map<String, Object>) request.getAttribute("item");

    List<Map<String, Object>> potentialMatches =
        (List<Map<String, Object>>) request.getAttribute("potentialMatches");

    if (potentialMatches == null) {
        potentialMatches = new ArrayList<>();
    }

    String context = request.getContextPath();

    if (item == null) {
        response.sendRedirect(context + "/items");
        return;
    }

    String itemType = String.valueOf(item.get("itemType"));
    String imagePath = (String) item.get("imagePath");

    String imageUrl = "";

    if (imagePath != null && !imagePath.trim().isEmpty()) {
        imagePath = imagePath.trim();

        if (imagePath.startsWith("http://")
                || imagePath.startsWith("https://")) {
            imageUrl = imagePath;
        } else {
            imageUrl = context + "/" + imagePath.replaceFirst("^/+", "");
        }
    }

    int loggedInUserID = (Integer) session.getAttribute("userID");
    int reporterID = ((Number) item.get("userID")).intValue();

    boolean isMyItem = loggedInUserID == reporterID;
    boolean isFound = "found".equalsIgnoreCase(itemType);

    boolean canClaim = isFound && !isMyItem
            && "active".equalsIgnoreCase(String.valueOf(item.get("status")));
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Item Details | Findr</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }

        body {
            background: #f6f5f1;
            color: #25231f;
            min-height: 100vh;
            padding: 40px 20px;
        }

        .container {
            max-width: 950px;
            margin: auto;
        }

        .back-link {
            display: inline-block;
            color: #6c5730;
            text-decoration: none;
            margin-bottom: 25px;
            font-size: 14px;
            font-weight: 600;
        }

        .details-card {
            display: grid;
            grid-template-columns: 1fr 1fr;
            background: white;
            border-radius: 16px;
            overflow: hidden;
            border: 1px solid #e8e3d9;
            box-shadow: 0 8px 25px rgba(0,0,0,.05);
        }

        .image-section {
            background: #eeeae1;
            min-height: 400px;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 25px;
        }

        .image-section img {
            width: 100%;
            height: 400px;
            object-fit: contain;
        }

        .no-image {
            font-size: 60px;
            color: #b4aa98;
        }

        .content-section {
            padding: 35px;
        }

        .badges {
            display: flex;
            gap: 10px;
            margin-bottom: 20px;
        }

        .badge {
            padding: 7px 13px;
            border-radius: 20px;
            font-size: 11px;
            text-transform: uppercase;
            font-weight: bold;
        }

        .found {
            background: #eaf3ec;
            color: #477451;
        }

        .lost {
            background: #f8eae6;
            color: #a34f40;
        }

        .status {
            background: #f1eee7;
            color: #746b5c;
        }

        h1 {
            font-family: Georgia, serif;
            font-size: 32px;
            margin-bottom: 15px;
        }

        .description {
            color: #77716a;
            font-size: 14px;
            line-height: 1.7;
            margin-bottom: 25px;
        }

        .info-row {
            display: flex;
            justify-content: space-between;
            gap: 15px;
            padding: 13px 0;
            border-bottom: 1px solid #eeeae3;
            font-size: 13px;
        }

        .info-label {
            color: #898177;
        }

        .info-value {
            text-align: right;
            font-weight: 600;
            overflow-wrap: anywhere;
        }

        .actions {
            margin-top: 28px;
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        .btn {
            display: inline-block;
            padding: 13px 20px;
            border-radius: 8px;
            text-decoration: none;
            text-align: center;
            font-size: 13px;
            font-weight: bold;
        }

        .claim-btn {
            background: #d2aa50;
            color: #171613;
        }

        .back-btn {
            background: #eeeae1;
            color: #514a3f;
        }

        .own-item {
            margin-top: 15px;
            color: #77716a;
            font-size: 13px;
        }

        /* Potential Matches */

        .matches-section {
            margin-top: 40px;
        }

        .matches-heading {
            margin-bottom: 20px;
        }

        .matches-heading h2 {
            font-family: Georgia, serif;
            font-size: 27px;
            margin-bottom: 8px;
        }

        .matches-heading p {
            color: #77716a;
            font-size: 14px;
            line-height: 1.6;
        }

        .match-card {
            background: white;
            border: 1px solid #e8e3d9;
            border-radius: 13px;
            padding: 20px;
            margin-bottom: 16px;
            display: grid;
            grid-template-columns: 125px 1fr;
            gap: 22px;
            box-shadow: 0 5px 18px rgba(0,0,0,.04);
        }

        .match-image {
            width: 125px;
            height: 125px;
            background: #eeeae1;
            border-radius: 10px;
            display: flex;
            justify-content: center;
            align-items: center;
            overflow: hidden;
            color: #b4aa98;
            font-size: 35px;
        }

        .match-image img {
            width: 100%;
            height: 100%;
            object-fit: contain;
        }

        .match-content {
            min-width: 0;
        }

        .match-top {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            margin-bottom: 12px;
        }

        .match-top h3 {
            font-size: 19px;
            overflow-wrap: anywhere;
        }

        .match-score {
            background: #eaf3ec;
            color: #477451;
            padding: 8px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
            white-space: nowrap;
        }

        .match-info {
            color: #77716a;
            font-size: 13px;
            line-height: 1.8;
            margin-bottom: 13px;
        }

        .match-type {
            display: inline-block;
            padding: 5px 10px;
            border-radius: 15px;
            background: #f1eee7;
            color: #746b5c;
            font-size: 10px;
            font-weight: bold;
            text-transform: uppercase;
            margin-bottom: 10px;
        }

        .view-match {
            display: inline-block;
            background: #d2aa50;
            color: #171613;
            padding: 10px 16px;
            border-radius: 7px;
            text-decoration: none;
            font-size: 12px;
            font-weight: bold;
        }

        .no-matches {
            background: white;
            border: 1px solid #e8e3d9;
            border-radius: 13px;
            padding: 35px 20px;
            text-align: center;
            color: #77716a;
            line-height: 1.7;
        }

        .no-matches h3 {
            color: #25231f;
            margin-bottom: 8px;
        }

        @media(max-width: 700px) {
            .details-card {
                grid-template-columns: 1fr;
            }

            .image-section {
                min-height: 280px;
            }

            .image-section img {
                height: 280px;
            }

            .content-section {
                padding: 25px;
            }

            .match-card {
                grid-template-columns: 1fr;
            }

            .match-image {
                width: 100%;
                height: 200px;
            }

            .match-top {
                align-items: flex-start;
                flex-direction: column;
            }
        }
    </style>
</head>

<body>

<div class="container">

    <a href="<%= context %>/items" class="back-link">
        ← Back to Browse Items
    </a>

    <!-- Main Item Details -->

    <div class="details-card">

        <div class="image-section">

            <% if (!imageUrl.isEmpty()) { %>

                <img src="<%= imageUrl %>"
                     alt="<%= item.get("itemName") %>"
                     onerror="this.style.display='none'; this.nextElementSibling.style.display='block';">

                <div class="no-image" style="display:none;">✧</div>

            <% } else { %>

                <div class="no-image">✧</div>

            <% } %>

        </div>

        <div class="content-section">

            <div class="badges">

                <span class="badge <%= isFound ? "found" : "lost" %>">
                    <%= itemType %>
                </span>

                <span class="badge status">
                    <%= item.get("status") %>
                </span>

            </div>

            <h1><%= item.get("itemName") %></h1>

            <p class="description">
                <%= item.get("description") != null
                    ? item.get("description")
                    : "No description provided." %>
            </p>

            <div class="info-row">
                <span class="info-label">Category</span>
                <span class="info-value"><%= item.get("category") %></span>
            </div>

            <div class="info-row">
                <span class="info-label">Location</span>
                <span class="info-value"><%= item.get("location") %></span>
            </div>

            <div class="info-row">
                <span class="info-label">Date</span>
                <span class="info-value"><%= item.get("itemDate") %></span>
            </div>

            <div class="info-row">
                <span class="info-label">Contact</span>
                <span class="info-value"><%= item.get("contactNumber") %></span>
            </div>

            <div class="info-row">
                <span class="info-label">Reported by</span>
                <span class="info-value"><%= item.get("reportedBy") %></span>
            </div>

            <div class="actions">

                <% if (canClaim) { %>

                    <a href="<%= context %>/claim?id=<%= item.get("itemID") %>"
                       class="btn claim-btn">
                        Claim This Item
                    </a>

                <% } %>

                <a href="<%= context %>/items" class="btn back-btn">
                    Back to Items
                </a>

            </div>

            <% if (isMyItem) { %>
                <p class="own-item">This is an item you reported.</p>
            <% } %>

        </div>

    </div>

    <!-- Potential Matches Section -->

    <section class="matches-section">

        <div class="matches-heading">
            <h2>✧ Potential Matches</h2>
            <p>
                Findr has compared this report with other reports
                using item descriptions, categories and locations.
            </p>
        </div>

        <% if (potentialMatches.isEmpty()) { %>

            <div class="no-matches">
                <h3>No Potential Matches Found</h3>
                <p>
                    We couldn't find any sufficiently similar reports right now.
                    New suggestions may appear when another student reports
                    a matching item.
                </p>
            </div>

        <% } else { %>

            <% for (Map<String, Object> match : potentialMatches) {

                String matchImagePath = (String) match.get("imagePath");
                String matchImageUrl = "";

                if (matchImagePath != null
                        && !matchImagePath.trim().isEmpty()) {

                    matchImagePath = matchImagePath.trim();

                    if (matchImagePath.startsWith("http://")
                            || matchImagePath.startsWith("https://")) {
                        matchImageUrl = matchImagePath;
                    } else {
                        matchImageUrl = context + "/"
                                + matchImagePath.replaceFirst("^/+", "");
                    }
                }
            %>

                <div class="match-card">

                    <div class="match-image">

                        <% if (!matchImageUrl.isEmpty()) { %>

                            <img src="<%= matchImageUrl %>"
                                 alt="<%= match.get("itemName") %>"
                                 onerror="this.style.display='none'; this.parentElement.innerHTML='✧';">

                        <% } else { %>

                            ✧

                        <% } %>

                    </div>

                    <div class="match-content">

                        <div class="match-top">

                            <h3><%= match.get("itemName") %></h3>

                            <span class="match-score">
                                <%= match.get("matchScore") %>% Match
                            </span>

                        </div>

                        <span class="match-type">
                            <%= match.get("itemType") %>
                        </span>

                        <div class="match-info">
                            <strong>Category:</strong>
                            <%= match.get("category") %>
                            <br>

                            <strong>Location:</strong>
                            <%= match.get("location") %>
                            <br>

                            <strong>Description:</strong>
                            <%= match.get("description") != null
                                ? match.get("description")
                                : "No description provided." %>
                        </div>

                        <a class="view-match"
                           href="<%= context %>/item-details?id=<%= match.get("itemID") %>">
                            View Match
                        </a>

                    </div>

                </div>

            <% } %>

        <% } %>

    </section>

</div>

</body>
</html>
