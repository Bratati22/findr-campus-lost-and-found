
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List,java.util.Map" %>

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
    if (session.getAttribute("userID") == null ||
        !"admin".equalsIgnoreCase(
            String.valueOf(session.getAttribute("role")))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String context = request.getContextPath();

    List<Map<String, Object>> reports =
        (List<Map<String, Object>>) request.getAttribute("reports");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Findr | Manage Reports</title>

    <link rel="stylesheet" href="<%= context %>/css/admin-dashboard.css">
    <link rel="stylesheet" href="<%= context %>/css/admin-items.css">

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

    <nav>
        <a href="<%= context %>/admin-dashboard">Dashboard</a>
        <a class="active" href="<%= context %>/admin-items">Manage Reports</a>
        <a href="<%= context %>/admin-claims">Manage Claims</a>
        <a href="<%= context %>/admin-disputes">Disputed Claims</a>
        <a href="<%= context %>/admin-users">Manage Students</a>
    </nav>

    <div class="sidebar-bottom">
        <a href="<%= context %>/logout">Logout</a>
    </div>

</aside>

<main class="main">

    <div class="topbar">
        <span>Workspace / Manage Reports</span>
        <span class="admin-tag">ADMINISTRATOR</span>
    </div>

    <section class="page-heading">
        <p class="eyebrow">CAMPUS MANAGEMENT</p>
        <h1>Manage <span>Reports.</span></h1>
        <p>Review and manage all lost and found reports submitted by students.</p>
    </section>

    <% if ("success".equals(request.getParameter("updated"))) { %>
        <div class="success-message">
            Report status updated successfully.
        </div>
    <% } %>

    <section class="reports-section">

        <div class="section-heading">
            <div>
                <h2>All Reports</h2>
                <p>Review submitted items and update their status.</p>
            </div>

            <span class="report-count">
                <%= reports == null ? 0 : reports.size() %> Reports
            </span>
        </div>

        <% if (reports == null || reports.isEmpty()) { %>

            <div class="empty-state">
                <h3>No reports found</h3>
                <p>Student-submitted reports will appear here.</p>
            </div>

        <% } else { %>

            <div class="table-wrapper">
                <table>
                    <thead>
                        <tr>
                            <th>ITEM</th>
                            <th>TYPE</th>
                            <th>CATEGORY</th>
                            <th>LOCATION</th>
                            <th>REPORTED BY</th>
                            <th>DATE</th>
                            <th>STATUS</th>
                            <th>ACTION</th>
                        </tr>
                    </thead>

                    <tbody>

                    <% for (Map<String, Object> item : reports) {
                        String imagePath = (String) item.get("imagePath");
                        String status = String.valueOf(item.get("status"));
                    %>

                        <tr>
                            <td>
                                <div class="item-cell">

                                    <% if (imagePath != null && !imagePath.isBlank()) { %>
                                        <img
                                            src="<%= context %>/<%= safe(imagePath) %>"
                                            alt="Item">
                                    <% } else { %>
                                        <div class="image-placeholder">F</div>
                                    <% } %>

                                    <div>
                                        <strong><%= safe(item.get("itemName")) %></strong>
                                        <small>#<%= safe(item.get("itemID")) %></small>
                                    </div>

                                </div>
                            </td>

                            <td>
                                <span class="type-badge">
                                    <%= safe(item.get("itemType")) %>
                                </span>
                            </td>

                            <td><%= safe(item.get("category")) %></td>
                            <td><%= safe(item.get("location")) %></td>
                            <td><%= safe(item.get("reportedBy")) %></td>
                            <td><%= safe(item.get("itemDate")) %></td>

                            <td>
                                <span class="status-badge <%= "closed".equalsIgnoreCase(status) ? "closed" : "active" %>">
                                    <%= safe(status) %>
                                </span>
                            </td>

                            <td>
                                <form action="<%= context %>/admin-items"
                                      method="post"
                                      class="status-form">

                                    <input type="hidden"
                                           name="itemId"
                                           value="<%= safe(item.get("itemID")) %>">

                                    <select name="status">
                                        <option value="active"
                                            <%= "active".equalsIgnoreCase(status) ? "selected" : "" %>>
                                            Active
                                        </option>

                                        <option value="closed"
                                            <%= "closed".equalsIgnoreCase(status) ? "selected" : "" %>>
                                            Closed
                                        </option>
                                    </select>

                                    <button type="submit">Update</button>
                                </form>
                            </td>
                        </tr>

                        <tr class="details-row">
                            <td colspan="8">
                                <strong>Description:</strong>
                                <%= safe(item.get("description")) %>

                                <span class="contact-detail">
                                    Contact: <%= safe(item.get("contactNumber")) %>
                                </span>
                            </td>
                        </tr>

                    <% } %>

                    </tbody>
                </table>
            </div>

        <% } %>

    </section>

</main>

</body>
</html>
