
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    if (session.getAttribute("userID") == null ||
        !"admin".equalsIgnoreCase(String.valueOf(session.getAttribute("role")))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String adminName = (String) session.getAttribute("fullName");
    if (adminName == null || adminName.trim().isEmpty()) {
        adminName = "Administrator";
    }

    String firstName = adminName.trim().split("\\s+")[0];

    int totalStudents = request.getAttribute("totalStudents") != null
        ? ((Number) request.getAttribute("totalStudents")).intValue() : 0;

    int totalAdmins = request.getAttribute("totalAdmins") != null
        ? ((Number) request.getAttribute("totalAdmins")).intValue() : 0;

    int totalItems = request.getAttribute("totalItems") != null
        ? ((Number) request.getAttribute("totalItems")).intValue() : 0;

    int totalClaims = request.getAttribute("totalClaims") != null
        ? ((Number) request.getAttribute("totalClaims")).intValue() : 0;

    int disputedClaims = request.getAttribute("disputedClaims") != null
        ? ((Number) request.getAttribute("disputedClaims")).intValue() : 0;

    String context = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Findr | Admin Dashboard</title>

    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Playfair+Display:wght@600;700&display=swap" rel="stylesheet">

    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'DM Sans', sans-serif;
            background: #f8f7f3;
            color: #171613;
        }

        .sidebar {
            width: 220px;
            height: 100vh;
            background: #10100f;
            color: white;
            position: fixed;
            top: 0;
            left: 0;
            padding: 30px 21px;
            display: flex;
            flex-direction: column;
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 9px;
            color: white;
            text-decoration: none;
            font-size: 25px;
            font-weight: 700;
            margin-bottom: 65px;
            white-space: nowrap;
        }

        .logo svg {
            width: 25px;
            height: 25px;
            flex-shrink: 0;
            stroke: #d2aa50;
            stroke-width: 2.8;
            fill: none;
        }

        .logo span {
            color: white;
        }

        .logo .gold-dot {
            color: #d2aa50;
        }

        .menu-label,
        .eyebrow {
            font-size: 10px;
            letter-spacing: 2px;
            font-weight: 700;
            color: #b58a3d;
            margin-bottom: 20px;
        }

        .sidebar a.nav-link {
            display: block;
            text-decoration: none;
            color: #ddd8cc;
            padding: 14px 12px;
            margin-bottom: 8px;
            border-radius: 9px;
            font-size: 13px;
            transition: .2s;
        }

        .sidebar a.nav-link:hover,
        .sidebar a.nav-link.active {
            background: #302b20;
            color: #e3bd68;
        }

        .sidebar-bottom {
            margin-top: auto;
            border-top: 1px solid #38352e;
            padding-top: 15px;
        }

        .main {
            margin-left: 220px;
            padding: 30px 42px;
            min-height: 100vh;
        }

        .topbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid #e6e1d8;
            padding-bottom: 20px;
            color: #77736d;
            font-size: 12px;
        }

        .admin-tag {
            background: #eee7d8;
            color: #946c26;
            padding: 9px 14px;
            border-radius: 20px;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: 1px;
        }

        .welcome {
            margin: 35px 0 28px;
        }

        .welcome .eyebrow {
            margin-bottom: 12px;
        }

        .welcome h1 {
            font-family: 'Playfair Display', serif;
            font-size: 34px;
            margin-bottom: 9px;
        }

        .welcome h1 span {
            color: #b58a3d;
        }

        .welcome-description {
            color: #858078;
            font-size: 13px;
        }

        .stats {
            display: grid;
            grid-template-columns: repeat(5, minmax(0, 1fr));
            gap: 15px;
        }

        .stat-card {
            background: white;
            border: 1px solid #e8e3da;
            border-radius: 13px;
            padding: 20px 18px;
            min-height: 135px;
            transition: .2s;
        }

        .stat-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 22px rgba(0,0,0,.04);
        }

        .stat-card p {
            font-size: 9px;
            letter-spacing: 1.1px;
            color: #8b8170;
            font-weight: 700;
            line-height: 1.5;
        }

        .stat-card h2 {
            font-family: 'Playfair Display', serif;
            font-size: 34px;
            margin-top: 18px;
        }

        .stat-card.disputed h2 {
            color: #b36b4b;
        }

        .analytics-heading {
            margin: 40px 0 18px;
        }

        .analytics-heading .eyebrow {
            margin-bottom: 9px;
        }

        .analytics-heading h2 {
            font-family: 'Playfair Display', serif;
            font-size: 25px;
        }

        .charts-grid {
            display: grid;
            grid-template-columns: 1.6fr 1fr;
            gap: 20px;
        }

        .chart-card {
            background: white;
            border: 1px solid #e8e3da;
            border-radius: 14px;
            padding: 24px;
            min-width: 0;
        }

        .chart-card h3 {
            font-family: 'Playfair Display', serif;
            font-size: 19px;
            margin-bottom: 7px;
        }

        .chart-card > p {
            color: #8b8170;
            font-size: 12px;
            margin-bottom: 22px;
        }

        .chart-container {
            position: relative;
            height: 260px;
        }

        .insight-section {
            margin-top: 25px;
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
        }

        .insight-card {
            background: white;
            border: 1px solid #e8e3da;
            border-radius: 14px;
            padding: 23px;
        }

        .insight-card.dark {
            background: #171613;
            color: white;
            border-color: #171613;
        }

        .insight-card .eyebrow {
            margin-bottom: 13px;
        }

        .insight-card h3 {
            font-family: 'Playfair Display', serif;
            font-size: 21px;
            margin-bottom: 10px;
        }

        .insight-card p.description {
            color: #8b8170;
            font-size: 12px;
            line-height: 1.7;
        }

        .insight-card.dark p.description {
            color: #c7c0b4;
        }

        .insight-link {
            display: inline-block;
            margin-top: 22px;
            background: #d2aa50;
            color: #171613;
            padding: 11px 16px;
            border-radius: 7px;
            text-decoration: none;
            font-size: 11px;
            font-weight: 700;
        }

        .insight-link:hover {
            background: #e2bd6e;
        }

        .quick-links {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            margin-top: 18px;
        }

        .quick-links a {
            color: #946c26;
            background: #f5f0e6;
            text-decoration: none;
            border-radius: 7px;
            padding: 10px 13px;
            font-size: 11px;
            font-weight: 600;
        }

        .quick-links a:hover {
            background: #eee4d0;
        }

        .footer {
            margin-top: 30px;
            padding: 18px 0;
            border-top: 1px solid #e6e1d8;
            display: flex;
            justify-content: space-between;
            color: #9a8b71;
            font-size: 10px;
        }

        @media(max-width: 1100px) {
            .stats {
                grid-template-columns: repeat(3, 1fr);
            }

            .charts-grid {
                grid-template-columns: 1fr;
            }
        }

        @media(max-width: 750px) {
            .sidebar {
                width: 180px;
                padding: 25px 14px;
            }

            .main {
                margin-left: 180px;
                padding: 25px 20px;
            }

            .stats {
                grid-template-columns: repeat(2, 1fr);
            }

            .insight-section {
                grid-template-columns: 1fr;
            }

            .welcome h1 {
                font-size: 27px;
            }
        }

        @media(max-width: 520px) {
            .sidebar {
                width: 65px;
                padding: 20px 8px;
            }

            .logo {
                font-size: 0;
                justify-content: center;
                margin-bottom: 45px;
            }

            .logo svg {
                width: 27px;
                height: 27px;
            }

            .menu-label {
                font-size: 0;
            }

            .sidebar a.nav-link {
                font-size: 0;
                text-align: center;
                padding: 13px 4px;
            }

            .main {
                margin-left: 65px;
                padding: 20px 13px;
            }

            .stats {
                grid-template-columns: 1fr 1fr;
                gap: 9px;
            }

            .stat-card {
                padding: 15px 12px;
            }

            .stat-card h2 {
                font-size: 27px;
            }

            .topbar {
                font-size: 10px;
            }

            .welcome h1 {
                font-size: 23px;
            }

            .chart-card {
                padding: 16px;
            }

            .chart-container {
                height: 220px;
            }

            .footer {
                flex-direction: column;
                gap: 8px;
            }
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
        <a class="nav-link active" href="<%= context %>/admin-dashboard">Dashboard</a>
        <a class="nav-link" href="<%= context %>/admin-items">Manage Reports</a>
        <a class="nav-link" href="<%= context %>/admin-claims">Manage Claims</a>
        <a class="nav-link" href="<%= context %>/admin-disputes">Disputed Claims</a>
        <a class="nav-link" href="<%= context %>/admin-users">Manage Students</a>
    </nav>

    <div class="sidebar-bottom">
        <a class="nav-link" href="<%= context %>/logout">Logout</a>
    </div>

</aside>

<main class="main">

    <header class="topbar">
        <span>Workspace / Admin Dashboard</span>
        <span class="admin-tag">ADMINISTRATOR</span>
    </header>

    <section class="welcome">
        <p class="eyebrow">CAMPUS MANAGEMENT</p>

        <h1>
            Welcome back, <span><%= firstName %>.</span>
        </h1>

        <p class="welcome-description">
            Here's what's happening across your campus community.
        </p>
    </section>

    <section class="stats">

        <article class="stat-card">
            <p>TOTAL STUDENTS</p>
            <h2><%= totalStudents %></h2>
        </article>

        <article class="stat-card">
            <p>TOTAL ADMINS</p>
            <h2><%= totalAdmins %></h2>
        </article>

        <article class="stat-card">
            <p>TOTAL ITEM REPORTS</p>
            <h2><%= totalItems %></h2>
        </article>

        <article class="stat-card">
            <p>TOTAL CLAIMS</p>
            <h2><%= totalClaims %></h2>
        </article>

        <article class="stat-card disputed">
            <p>DISPUTED CLAIMS</p>
            <h2><%= disputedClaims %></h2>
        </article>

    </section>

    <section class="analytics-heading">
        <p class="eyebrow">CAMPUS INSIGHTS</p>
        <h2>Analytics overview</h2>
    </section>

    <section class="charts-grid">

        <article class="chart-card">
            <h3>Campus activity</h3>
            <p>Overview of registered users and platform activity.</p>

            <div class="chart-container">
                <canvas id="activityChart"></canvas>
            </div>
        </article>

        <article class="chart-card">
            <h3>Report breakdown</h3>
            <p>Distribution of reports and claims on Findr.</p>

            <div class="chart-container">
                <canvas id="breakdownChart"></canvas>
            </div>
        </article>

    </section>

    

    <footer class="footer">
        <span>✦ FINDR — CAMPUS LOST &amp; FOUND</span>
        <span>Find it. Claim it. Return it.</span>
    </footer>

</main>

<!-- Chart values are placed in HTML attributes so JavaScript receives plain numbers. -->
<div id="chartData"
     data-students="<%= totalStudents %>"
     data-admins="<%= totalAdmins %>"
     data-items="<%= totalItems %>"
     data-claims="<%= totalClaims %>"
     data-disputes="<%= disputedClaims %>"
     hidden>
</div>

<script>
    const chartData = document.getElementById("chartData");

    const students = Number(chartData.dataset.students);
    const admins = Number(chartData.dataset.admins);
    const items = Number(chartData.dataset.items);
    const claims = Number(chartData.dataset.claims);
    const disputes = Number(chartData.dataset.disputes);

    Chart.defaults.font.family = "'DM Sans', sans-serif";
    Chart.defaults.color = "#858078";

    new Chart(document.getElementById("activityChart"), {
        type: "bar",

        data: {
            labels: [
                "Students",
                "Admins",
                "Item Reports",
                "Claims",
                "Disputes"
            ],

            datasets: [{
                label: "Total",
                data: [
                    students,
                    admins,
                    items,
                    claims,
                    disputes
                ],
                backgroundColor: [
                    "#d4ad60",
                    "#b99551",
                    "#24221e",
                    "#91a68c",
                    "#c4775b"
                ],
                borderRadius: 7,
                barThickness: 32
            }]
        },

        options: {
            responsive: true,
            maintainAspectRatio: false,

            plugins: {
                legend: {
                    display: false
                }
            },

            scales: {
                y: {
                    beginAtZero: true,
                    ticks: {
                        precision: 0
                    },
                    grid: {
                        color: "#eeeae2"
                    }
                },

                x: {
                    grid: {
                        display: false
                    }
                }
            }
        }
    });

    new Chart(document.getElementById("breakdownChart"), {
        type: "doughnut",

        data: {
            labels: [
                "Item Reports",
                "Claims",
                "Disputed Claims"
            ],

            datasets: [{
                data: [
                    items,
                    claims,
                    disputes
                ],

                backgroundColor: [
                    "#d4ad60",
                    "#91a68c",
                    "#c4775b"
                ],

                borderWidth: 3,
                borderColor: "#ffffff",
                hoverOffset: 7
            }]
        },

        options: {
            responsive: true,
            maintainAspectRatio: false,
            cutout: "68%",

            plugins: {
                legend: {
                    position: "bottom",
                    labels: {
                        usePointStyle: true,
                        padding: 18
                    }
                }
            }
        }
    });
</script>

</body>
</html>
