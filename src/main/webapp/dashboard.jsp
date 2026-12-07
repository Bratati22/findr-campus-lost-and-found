
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List,java.util.Map" %>

<%
    if (session.getAttribute("userID") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    Object total = request.getAttribute("totalItems");
    Object lost = request.getAttribute("lostItems");
    Object found = request.getAttribute("foundItems");

    List<Map<String, Object>> recentItems =
        (List<Map<String, Object>>) request.getAttribute("recentItems");

    String fullName = (String) session.getAttribute("fullName");
    if (fullName == null || fullName.trim().isEmpty()) {
        fullName = "Student";
    }

    String firstName = fullName.trim().split("\\s+")[0];
    String context = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard | Findr.</title>

    <link rel="stylesheet" href="<%= context %>/css/dashboard.css">
    <link rel="stylesheet" href="<%= context %>/css/brand.css">
</head>

<body>

<div class="dashboard-layout">

    <aside class="sidebar">

        <%@ include file="/WEB-INF/jspf/brand.jspf" %>

        <div class="nav-label">MENU</div>

        <nav class="sidebar-nav">

            <a class="nav-link active" href="<%= context %>/dashboard">
                <span class="nav-icon">⌂</span> Dashboard
            </a>

            <a class="nav-link" href="<%= context %>/report-item.jsp">
                <span class="nav-icon">＋</span> Report an Item
            </a>

            <a class="nav-link" href="<%= context %>/items">
                <span class="nav-icon">⌕</span> Browse Items
            </a>

            <a class="nav-link" href="<%= context %>/my-reports">
                <span class="nav-icon">▤</span> My Reports
            </a>

            <a class="nav-link" href="<%= context %>/my-claims">
    <span class="nav-icon">✓</span> My Claims
</a>
        </nav>

        <div class="sidebar-bottom">

            <div class="help-card">
                <span class="help-icon">✦</span>
                <strong>Need a little help?</strong>
                <p>Every small detail can help reunite someone with their belongings.</p>
            </div>

            <a class="nav-link logout-link"
               href="<%= context %>/logout">
                <span class="nav-icon">↪</span> Logout
            </a>

            <div class="sidebar-footer">
                FIND IT. CLAIM IT. RETURN IT.
            </div>

        </div>

    </aside>

    <main class="main-content">

        <header class="topbar">
            <div class="breadcrumb">
                Workspace <span>/</span> <strong>Dashboard</strong>
            </div>

            <div class="topbar-right">
                <span class="campus-label">
                    <span class="status-dot"></span>
                    Campus community
                </span>

                <div class="avatar">
                    <%= firstName.substring(0, 1).toUpperCase() %>
                </div>
            </div>
        </header>

        <section class="welcome-row">

            <div>
                <p class="eyebrow">YOUR CAMPUS, CONNECTED</p>

                <h1>
                    Good to see you, <span><%= firstName %>.</span>
                </h1>

                <p class="welcome-subtitle">
                    Let's help something lost find its way home.
                </p>
            </div>

        </section>

        <section class="search-panel">

            <div class="search-copy">
                <span class="search-symbol">⌕</span>

                <div>
                    <strong>Looking for something?</strong>
                    <p>Search through items reported by your campus community.</p>
                </div>
            </div>

            <form class="search-form"
                  action="<%= context %>/items"
                  method="get">

                <input type="search"
                       name="q"
                       placeholder="Search item, category or location..."
                       aria-label="Search items">

                <button type="submit">Search</button>
            </form>

        </section>

        <section class="section-heading">
            <div>
                <p class="eyebrow">AT A GLANCE</p>
                <h2>Campus overview</h2>
            </div>

            <span class="updated-label">Live report totals</span>
        </section>

        <section class="stats-grid">

            <article class="stat-card">
                <div class="stat-top">
                    <span class="stat-icon">▤</span>
                    <span class="stat-caption">ALL REPORTS</span>
                </div>

                <div class="stat-number">
                    <%= total != null ? total : 0 %>
                </div>

                <p>Total items reported on campus</p>
            </article>

            <article class="stat-card lost-card">
                <div class="stat-top">
                    <span class="stat-icon">⌕</span>
                    <span class="stat-caption">LOST ITEMS</span>
                </div>

                <div class="stat-number">
                    <%= lost != null ? lost : 0 %>
                </div>

                <p>Items waiting to be found</p>
            </article>

            <article class="stat-card found-card">
                <div class="stat-top">
                    <span class="stat-icon">✧</span>
                    <span class="stat-caption">FOUND ITEMS</span>
                </div>

                <div class="stat-number">
                    <%= found != null ? found : 0 %>
                </div>

                <p>Items reported by helpful students</p>
            </article>

        </section>

        <section class="recent-section">

            <div class="section-heading recent-heading">
                <div>
                    <p class="eyebrow">WHAT'S HAPPENING</p>
                    <h2>Recently reported items</h2>
                </div>

                <a class="text-link" href="<%= context %>/items">
                    View all items →
                </a>
            </div>

            <div class="table-card">
                <div class="table-scroll">

                    <table>
                        <thead>
                            <tr>
                                <th>ITEM</th>
                                <th>TYPE</th>
                                <th>LOCATION</th>
                                <th>DATE</th>
                                <th>STATUS</th>
                            </tr>
                        </thead>

                        <tbody>

                        <% if (recentItems != null && !recentItems.isEmpty()) {
                               for (Map<String, Object> item : recentItems) {
                                   String type = String.valueOf(item.get("itemType"));
                                   String status = String.valueOf(item.get("status"));
                        %>

                            <tr>
                                <td class="item-name">
                                    <span class="item-bullet"></span>
                                    <%= item.get("itemName") %>
                                </td>

                                <td>
                                    <span class="type-pill <%= "lost".equalsIgnoreCase(type) ? "type-lost" : "type-found" %>">
                                        <%= type %>
                                    </span>
                                </td>

                                <td>
                                    <%= item.get("location") != null ? item.get("location") : "—" %>
                                </td>

                                <td>
                                    <%= item.get("itemDate") != null ? item.get("itemDate") : "—" %>
                                </td>

                                <td>
                                    <span class="status-pill"><%= status %></span>
                                </td>
                            </tr>

                        <%     }
                           } else { %>

                            <tr>
                                <td colspan="5" class="empty-state">
                                    <span>✧</span>
                                    <strong>No reports yet</strong>
                                    <p>Be the first to report a lost or found item on campus.</p>
                                </td>
                            </tr>

                        <% } %>

                        </tbody>
                    </table>

                </div>
            </div>

        </section>

        <footer class="page-footer">
            Made for our campus community <span>♥</span>
        </footer>

    </main>

</div>

<% if ("success".equals(request.getParameter("login"))) { %>
<script>
    window.addEventListener("DOMContentLoaded", function () {
        alert("Login successful! Welcome to Findr.");

        const url = new URL(window.location.href);
        url.searchParams.delete("login");

        window.history.replaceState({}, document.title, url.pathname);
    });
</script>
<% } %>

</body>
</html>
