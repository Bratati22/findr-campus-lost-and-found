
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Findr | Campus Lost & Found</title>

    <link rel="stylesheet" href="css/home.css?v=999">
</head>

<body>

<div class="page-wrapper">

    <!-- NAVIGATION BAR -->
    <header class="navbar">

        <a href="index.jsp" class="brand">
            <svg viewBox="0 0 40 40" class="brand-icon">
                <circle cx="16" cy="16" r="10"
                        fill="none" stroke="currentColor"
                        stroke-width="4"/>
                <path d="M23.5 23.5 L34 34"
                      fill="none" stroke="currentColor"
                      stroke-width="4" stroke-linecap="round"/>
            </svg>
            <span>Findr</span>
        </a>

        <nav class="nav-links">
            <a href="index.jsp" class="active">Home</a>
            <a href="#contact">Contact</a>
            <a href="#features">Help Centre</a>
            <a href="#guidelines">Pickup Guidelines</a>
        </nav>

        <div class="nav-actions">

            <form action="items" method="get" class="search-box">
                <span class="search-icon">⌕</span>
                <input type="search" name="search"
                       placeholder="Search lost items...">
            </form>

            <a href="login.jsp" class="login-btn">Login</a>

        </div>

    </header>


    <!-- HERO SECTION -->
    <main class="hero">

        <section class="hero-content">

            <div class="eyebrow">
                <span>✦</span>
                CAMPUS LOST & FOUND PLATFORM
            </div>

            <h1>
                Lost Something<br>
                On Campus?
                <span class="yellow-heading">
                    Let's Help You Find It.
                </span>
            </h1>

            <p class="hero-description">
                Searched every corner of campus? Don't stress!
                Post, search, or report lost and found items in minutes.
                Reconnect with what matters.
            </p>

            <div class="hero-buttons">

                <a href="login.jsp?next=report"
                   class="btn btn-outline">
                    <span class="plus-icon">+</span>
                    Report an Item
                </a>

                <a href="items" class="btn btn-yellow">
                    <span class="search-button-icon">⌕</span>
                    Browse Lost Items
                </a>

            </div>

            <div class="hero-note">
                <span class="note-dot"></span>
                Helping campus belongings find their way home.
            </div>

        </section>


        <!-- ILLUSTRATION -->
        <section class="hero-art">

            <div class="art-glow"></div>

            <img src="images/findr-hero.png"
                 alt="Students searching for lost belongings"
                 class="hero-image">

            <div class="floating-tag tag-one">
                <span>✓</span> Find what's lost
            </div>

            <div class="floating-tag tag-two">
                <span>✦</span> Reconnect
            </div>

        </section>

    </main>


    <!-- FEATURE SECTION -->
    <section class="features" id="features">

        <div class="feature-card">
            <div class="feature-icon">⌕</div>
            <div>
                <h3>Search Easily</h3>
                <p>Find items reported<br>on campus.</p>
            </div>
        </div>

        <div class="feature-card">
            <div class="feature-icon">+</div>
            <div>
                <h3>Report an Item</h3>
                <p>Tell us what you've<br>lost or found.</p>
            </div>
        </div>

        <div class="feature-card">
            <div class="feature-icon">♧</div>
            <div>
                <h3>Get Notified</h3>
                <p>Stay updated on<br>matching items.</p>
            </div>
        </div>

        <div class="feature-card">
            <div class="feature-icon">♙</div>
            <div>
                <h3>Reconnect</h3>
                <p>Return belongings to<br>their rightful owners.</p>
            </div>
        </div>

    </section>


    <!-- FOOTER -->
    <footer class="footer" id="contact">

        <div>
            <span class="footer-symbol">ⓘ</span>
            Need help finding something? We're here for you.
        </div>

        <div id="guidelines">
            <strong>Findr</strong> — Reconnect with what matters.
        </div>

    </footer>

</div>

</body>
</html>
