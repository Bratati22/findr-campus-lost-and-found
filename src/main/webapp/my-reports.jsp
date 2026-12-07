
<%@ page import="java.util.List,java.util.Map" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
if (session.getAttribute("userID") == null) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
}

List<Map<String, Object>> reports =
    (List<Map<String, Object>>) request.getAttribute("reports");

String context = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>My Reports | Findr</title>

    <link rel="stylesheet" href="<%= context %>/css/items.css">

    <style>
        * { box-sizing: border-box; }

        body {
            margin: 0;
            background: #f7f6f2;
            color: #171512;
            font-family: Arial, sans-serif;
        }

        .my-reports-page {
            max-width: 1440px;
            margin: auto;
            padding: 42px 34px;
            min-height: 100vh;
        }

        .reports-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
            margin-bottom: 30px;
        }

        .eyebrow {
            color: #b58a42;
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 3px;
            margin-bottom: 12px;
        }

        .reports-header h1 {
            font-family: Georgia, serif;
            font-size: clamp(30px, 4vw, 44px);
            margin: 0 0 10px;
            font-weight: 500;
        }

        .page-description {
            color: #888078;
            font-size: 14px;
            line-height: 1.6;
            margin: 0;
        }

        .back-link {
            display: inline-block;
            background: #171512;
            color: white;
            text-decoration: none;
            padding: 13px 20px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 600;
            white-space: nowrap;
        }

        .back-link:hover { background: #a77d37; }

        .reports-toolbar {
            background: #eeece5;
            border: 1px solid #e6e1d6;
            border-radius: 11px;
            padding: 15px 18px;
            color: #82786b;
            font-size: 12px;
            margin-bottom: 22px;
        }

        .reports-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 22px;
        }

        .report-card {
            background: white;
            border: 1px solid #ebe7df;
            border-radius: 14px;
            overflow: hidden;
            box-shadow: 0 8px 22px rgba(0, 0, 0, 0.045);
            transition: transform 0.2s ease, box-shadow 0.2s ease;
        }

        .report-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 12px 26px rgba(0, 0, 0, 0.08);
        }

        .report-image-wrap {
            width: 100%;
            height: 220px;
            background: #eae6dc;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
        }

        .report-image {
            width: 100%;
            height: 100%;
            object-fit: contain;
            object-position: center;
            display: block;
        }

        .image-placeholder {
            color: #b58a42;
            font-size: 36px;
        }

        .report-content { padding: 19px; }

        .report-card-top {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 10px;
            margin-bottom: 15px;
        }

        .report-type, .report-status {
            display: inline-block;
            padding: 6px 11px;
            border-radius: 20px;
            font-size: 10px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .type-lost { background: #f8eae8; color: #a84638; }
        .type-found { background: #eaf2ec; color: #3d7952; }

        .report-status {
            background: #f2f0eb;
            color: #766d60;
        }

        .report-card h3 {
            font-family: Georgia, serif;
            font-size: 21px;
            font-weight: 600;
            margin: 0 0 12px;
        }

        .report-description {
            color: #82786e;
            font-size: 13px;
            line-height: 1.6;
            margin-bottom: 17px;
            overflow-wrap: anywhere;
        }

        .report-details {
            border-top: 1px solid #eeeae3;
            padding-top: 12px;
        }

        .detail-row {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 12px;
            padding: 6px 0;
            font-size: 12px;
        }

        .detail-label { color: #9a8f81; flex-shrink: 0; }

        .detail-value {
            color: #29251f;
            text-align: right;
            overflow-wrap: anywhere;
        }

        /* Delete button */

        .delete-form {
            margin-top: 20px;
            padding-top: 16px;
            border-top: 1px solid #eeeae3;
        }

        .delete-button {
            width: 100%;
            border: 1px solid #e6c9c5;
            background: #fff4f2;
            color: #ad4439;
            padding: 12px 16px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            transition: 0.2s;
        }

        .delete-button:hover {
            background: #ad4439;
            color: white;
            border-color: #ad4439;
        }

        .delete-note {
            color: #999085;
            font-size: 10px;
            text-align: center;
            margin: 9px 0 0;
        }

        .empty-state {
            grid-column: 1 / -1;
            background: white;
            border: 1px solid #ebe7df;
            border-radius: 14px;
            padding: 65px 20px;
            text-align: center;
        }

        .empty-icon {
            color: #b58a42;
            font-size: 42px;
            margin-bottom: 15px;
        }

        .empty-state h2 {
            font-family: Georgia, serif;
            font-size: 25px;
            font-weight: 500;
        }

        .empty-state p {
            color: #888078;
            font-size: 14px;
        }

        .report-button {
            display: inline-block;
            margin-top: 15px;
            background: #171512;
            color: white;
            padding: 12px 20px;
            border-radius: 7px;
            text-decoration: none;
            font-size: 12px;
        }

        .page-footer {
            text-align: center;
            color: #a49a8c;
            font-size: 11px;
            margin-top: 42px;
        }

        .page-footer span { color: #b58a42; }

        @media (max-width: 950px) {
            .reports-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 600px) {
            .my-reports-page { padding: 28px 16px; }

            .reports-header {
                flex-direction: column;
                align-items: flex-start;
            }

            .reports-grid { grid-template-columns: 1fr; }
            .report-image-wrap { height: 210px; }
        }
    </style>
</head>

<body>

<div class="my-reports-page">

    <header class="reports-header">
        <div>
            <p class="eyebrow">THE CAMPUS COMMUNITY</p>
            <h1>My Reports</h1>
            <p class="page-description">
                Keep track of all the lost and found items you have reported.
            </p>
        </div>

        <a href="<%= context %>/dashboard" class="back-link">
            ← Back to Dashboard
        </a>
    </header>

    <div class="reports-toolbar">
        Showing <strong><%= reports != null ? reports.size() : 0 %></strong>
        of your reported items
    </div>

    <section class="reports-grid">

        <% if (reports != null && !reports.isEmpty()) { %>

            <% for (Map<String, Object> report : reports) {

                String imagePath = (String) report.get("imagePath");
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

                String itemType = String.valueOf(report.get("itemType"));
                String status = String.valueOf(report.get("status"));
                Object itemID = report.get("itemID");
            %>

            <article class="report-card">

                <div class="report-image-wrap">
                    <% if (!imageUrl.isEmpty()) { %>
                        <img
                            src="<%= imageUrl %>"
                            alt="Reported item"
                            class="report-image"
                            onerror="this.style.display='none'; this.nextElementSibling.style.display='block';"
                        >
                        <div class="image-placeholder" style="display:none;">✧</div>
                    <% } else { %>
                        <div class="image-placeholder">✧</div>
                    <% } %>
                </div>

                <div class="report-content">

                    <div class="report-card-top">
                        <span class="report-type <%= "lost".equalsIgnoreCase(itemType) ? "type-lost" : "type-found" %>">
                            <%= itemType %>
                        </span>

                        <span class="report-status"><%= status %></span>
                    </div>

                    <h3><%= report.get("itemName") %></h3>

                    <p class="report-description">
                        <%= report.get("description") != null
                            ? report.get("description")
                            : "No description provided." %>
                    </p>

                    <div class="report-details">

                        <div class="detail-row">
                            <span class="detail-label">Category</span>
                            <span class="detail-value"><%= report.get("category") %></span>
                        </div>

                        <div class="detail-row">
                            <span class="detail-label">Location</span>
                            <span class="detail-value"><%= report.get("location") %></span>
                        </div>

                        <div class="detail-row">
                            <span class="detail-label">Date</span>
                            <span class="detail-value"><%= report.get("itemDate") %></span>
                        </div>

                    </div>

                    <!-- Delete Report -->

                    <form class="delete-form"
                          action="<%= context %>/delete-report"
                          method="post"
                          onsubmit="return confirm('Are you sure you want to delete this report? This action cannot be undone.');">

                        <input type="hidden"
                               name="itemID"
                               value="<%= itemID %>">

                        <button type="submit" class="delete-button">
                            ✕ Delete Report
                        </button>

                        <p class="delete-note">
                            This removes your report from the listings.
                        </p>

                    </form>

                </div>

            </article>

            <% } %>

        <% } else { %>

            <div class="empty-state">
                <div class="empty-icon">✧</div>
                <h2>No reports yet</h2>
                <p>
                    You haven't reported any lost or found items.
                    Start helping your campus community.
                </p>

                <a href="<%= context %>/report-item.jsp"
                   class="report-button">
                    Report an Item →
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
