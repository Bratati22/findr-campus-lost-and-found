
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List,java.util.Map" %>

<%!
    public String safeUser(Object value) {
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

    List<Map<String, Object>> users =
        (List<Map<String, Object>>) request.getAttribute("users");

    String search = (String) request.getAttribute("search");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Findr | Manage Students</title>

    <link rel="stylesheet" href="<%= context %>/css/admin-dashboard.css">
    <link rel="stylesheet" href="<%= context %>/css/admin-users.css">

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
    <a href="<%= context %>/admin-disputes">Disputed Claims</a>
    <a class="active" href="<%= context %>/admin-users">Manage Students</a>

    <div class="sidebar-bottom">
        <a href="<%= context %>/logout">Logout</a>
    </div>

</aside>

<main class="main">

    <div class="topbar">
        <span>Workspace / Manage Students</span>
        <span class="admin-tag">ADMINISTRATOR</span>
    </div>

    <section class="users-heading">
        <p class="eyebrow">CAMPUS MANAGEMENT</p>
        <h1>Manage <span>Users.</span></h1>
        <p>View registered students and administrator accounts.</p>
    </section>

    <section class="users-panel">

        <div class="users-panel-heading">
            <div>
                <h2>Registered Accounts</h2>
                <p>Search and review Findr accounts.</p>
            </div>

            <span class="user-count">
                <%= users == null ? 0 : users.size() %> Accounts
            </span>
        </div>

        <form action="<%= context %>/admin-users"
              method="get"
              class="search-form">

            <input type="text"
                   name="search"
                   placeholder="Search by name or email..."
                   value="<%= safeUser(search) %>">

            <button type="submit">Search</button>

            <% if (search != null && !search.trim().isEmpty()) { %>
                <a href="<%= context %>/admin-users" class="clear-search">
                    Clear
                </a>
            <% } %>

        </form>

        <% if (users == null || users.isEmpty()) { %>

            <div class="empty-state">
                <h3>No accounts found</h3>
                <p>Try another search term.</p>
            </div>

        <% } else { %>

            <div class="users-table-wrapper">

                <table>
                    <thead>
                        <tr>
                            <th>USER</th>
                            <th>EMAIL</th>
                            <th>PHONE</th>
                            <th>ROLE</th>
                            <th>REGISTERED ON</th>
                        </tr>
                    </thead>

                    <tbody>

                    <% for (Map<String, Object> user : users) {
                        String role = String.valueOf(user.get("role"));
                        String fullName = safeUser(user.get("fullName"));
                        String initial = fullName.isEmpty()
                            ? "U" : fullName.substring(0, 1).toUpperCase();
                    %>

                        <tr>

                            <td>
                                <div class="user-name">

                                    <div class="avatar">
                                        <%= initial %>
                                    </div>

                                    <div>
                                        <strong><%= fullName %></strong>
                                        <small>
                                            #<%= safeUser(user.get("userID")) %>
                                        </small>
                                    </div>

                                </div>
                            </td>

                            <td><%= safeUser(user.get("email")) %></td>

                            <td><%= safeUser(user.get("phone")) %></td>

                            <td>
                                <span class="role-badge <%= "admin".equalsIgnoreCase(role) ? "admin-role" : "student-role" %>">
                                    <%= safeUser(role) %>
                                </span>
                            </td>

                            <td><%= safeUser(user.get("createdAt")) %></td>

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
