
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Findr | Sign In</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Arial, sans-serif;
        }

        body {
            background: #f8f7f3;
            min-height: 100vh;
        }

        .login-page {
            display: grid;
            grid-template-columns: 44% 56%;
            min-height: 100vh;
            position: relative;
            overflow: hidden;
        }

        /* LEFT BLACK PANEL */

        .login-left {
            background: #080808;
            color: #fff;
            padding: 45px 10%;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            position: relative;
            overflow: hidden;
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 10px;
            color: white;
            font-size: 25px;
            font-weight: 800;
            text-decoration: none;
        }

        .brand-icon {
            width: 27px;
            height: 27px;
            color: #c6a45c;
        }

        .welcome-content {
            position: relative;
            z-index: 3;
            margin-top: 30px;
        }

        .star {
            color: #c6a45c;
            font-size: 34px;
            margin-bottom: 25px;
        }

        .eyebrow {
            color: #c6a45c;
            font-size: 11px;
            letter-spacing: 3px;
            font-weight: 700;
            margin-bottom: 18px;
        }

        .welcome-content h1 {
            font-size: clamp(42px, 5vw, 62px);
            line-height: 1.08;
            margin-bottom: 24px;
            font-weight: 800;
        }

        .welcome-content h1 span {
            color: #c6a45c;
            font-family: Georgia, serif;
            font-style: italic;
        }

        .welcome-content p {
            color: #c8c8c8;
            max-width: 340px;
            font-size: 14px;
            line-height: 1.9;
        }

        .gold-line {
            width: 55px;
            height: 3px;
            background: #c6a45c;
            margin: 28px 0 18px;
        }

        .quote {
            color: #c6a45c;
            font-family: Georgia, serif;
            font-style: italic;
            font-size: 14px;
        }

        .left-footer {
            color: #858585;
            font-size: 10px;
            letter-spacing: 1.5px;
            position: relative;
            z-index: 3;
        }

        /* DECORATIVE CIRCLES */

        .circle-one,
        .circle-two {
            position: absolute;
            border: 1px solid rgba(198,164,92,.13);
            border-radius: 50%;
            pointer-events: none;
        }

        .circle-one {
            width: 360px;
            height: 360px;
            right: -140px;
            top: 25%;
        }

        .circle-two {
            width: 250px;
            height: 250px;
            right: -40px;
            top: 32%;
        }

        /* CURVED WAVE */

        .wave-divider {
            position: absolute;
            left: calc(44% - 1px);
            top: 0;
            height: 100%;
            width: 180px;
            z-index: 5;
            pointer-events: none;
        }

        .wave-divider svg {
            width: 100%;
            height: 100%;
            display: block;
        }

        /* RIGHT PANEL */

        .login-right {
            background: #f8f7f3;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 45px 65px;
            position: relative;
        }

        .login-content {
            width: 100%;
            max-width: 420px;
            position: relative;
            z-index: 6;
        }

        .login-card {
            background: #fff;
            padding: 43px 36px;
            border-radius: 20px;
            border: 1px solid #e9e3d8;
            box-shadow: 0 14px 40px rgba(0,0,0,.08);
        }

        .form-eyebrow {
            color: #a88a4b;
            font-size: 10px;
            letter-spacing: 2px;
            font-weight: 700;
            margin-bottom: 15px;
        }

        .login-card h2 {
            color: #171717;
            font-size: 31px;
            margin-bottom: 8px;
        }

        .subtitle {
            color: #858585;
            font-size: 13px;
            margin-bottom: 35px;
        }

        .error-message {
            background: #f8e8e5;
            color: #a13c30;
            border: 1px solid #eac7c0;
            border-radius: 7px;
            padding: 12px;
            margin-bottom: 20px;
            font-size: 13px;
        }

        .success-message {
            background: #e9f1e7;
            color: #42633d;
            border-radius: 7px;
            padding: 12px;
            margin-bottom: 20px;
            font-size: 13px;
        }

        .form-group {
            margin-bottom: 24px;
        }

        .form-group label {
            display: block;
            color: #242424;
            font-size: 13px;
            font-weight: 650;
            margin-bottom: 10px;
        }

        .form-control {
            width: 100%;
            padding: 14px 13px;
            border: 1px solid #dedbd3;
            border-radius: 7px;
            background: #fcfbf8;
            color: #222;
            font-size: 14px;
            outline: none;
            transition: .2s;
        }

        .form-control:focus {
            border-color: #b79a5c;
            box-shadow: 0 0 0 3px rgba(183,154,92,.12);
        }

        .password-wrapper {
            position: relative;
        }

        .password-wrapper input {
            padding-right: 65px;
        }

        .show-password {
            position: absolute;
            right: 12px;
            top: 50%;
            transform: translateY(-50%);
            border: none;
            background: transparent;
            color: #a17c35;
            cursor: pointer;
            font-size: 12px;
            font-weight: 700;
        }

        .forgot-password {
            display: block;
            text-align: right;
            margin-top: -10px;
            margin-bottom: 28px;
            color: #a17c35;
            font-size: 12px;
            text-decoration: none;
        }

        .forgot-password:hover,
        .form-footer a:hover {
            text-decoration: underline;
        }

        .sign-in-btn {
            width: 100%;
            padding: 15px;
            border: none;
            border-radius: 30px;
            background: #090909;
            color: white;
            font-size: 14px;
            font-weight: 700;
            cursor: pointer;
            transition: .25s;
            box-shadow: 0 6px 15px rgba(0,0,0,.13);
        }

        .sign-in-btn:hover {
            background: #a88a4b;
            color: #080808;
            transform: translateY(-2px);
        }

        .form-footer {
            text-align: center;
            margin-top: 27px;
            font-size: 13px;
            color: #777;
        }

        .form-footer a {
            color: #a17c35;
            font-weight: 700;
            text-decoration: none;
            margin-left: 5px;
        }

        .back-home {
            display: block;
            text-align: center;
            margin-top: 24px;
            color: #777;
            font-size: 12px;
            text-decoration: none;
        }

        .back-home:hover {
            color: #a17c35;
        }

        .copyright {
            text-align: center;
            color: #aaa;
            font-size: 10px;
            margin-top: 22px;
        }

        /* RESPONSIVE */

        @media (max-width: 900px) {
            .login-page {
                grid-template-columns: 1fr;
            }

            .login-left {
                min-height: 370px;
                padding: 30px 8%;
            }

            .welcome-content h1 {
                font-size: 42px;
            }

            .wave-divider {
                display: none;
            }

            .login-right {
                padding: 45px 20px;
            }
        }

        @media (max-width: 480px) {
            .login-left {
                min-height: 330px;
            }

            .login-card {
                padding: 30px 23px;
            }
        }

        .role-select {
    width: 100%;
    padding: 14px 13px;
    border: 1px solid #dedbd3;
    border-radius: 7px;
    background: #fcfbf8;
    color: #222;
    font-size: 14px;
    outline: none;
    cursor: pointer;
}

.role-select:focus {
    border-color: #b79a5c;
    box-shadow: 0 0 0 3px rgba(183,154,92,.12);
}
    </style>
</head>

<body>

<div class="login-page">

    <!-- LEFT BLACK SECTION -->

    <section class="login-left">

        <div class="circle-one"></div>
        <div class="circle-two"></div>

        <a href="index.jsp" class="brand">
            <svg class="brand-icon" viewBox="0 0 40 40">
                <circle cx="16" cy="16" r="10"
                        fill="none" stroke="currentColor" stroke-width="4"/>
                <path d="M23.5 23.5 L34 34"
                      fill="none" stroke="currentColor"
                      stroke-width="4" stroke-linecap="round"/>
            </svg>
            Findr
        </a>

        <div class="welcome-content">
            <div class="star">✦</div>

            <div class="eyebrow">CAMPUS LOST & FOUND</div>

            <h1>
                Welcome<br>
                Back!<br>
                <span>Let's Find It.</span>
            </h1>

            <p>
                Every lost item has a story.
                Let's help you bring it back home.
                Sign in and reconnect with what matters.
            </p>

            <div class="gold-line"></div>

            <div class="quote">
                "Lost something? Don't lose hope."
            </div>
        </div>

        <div class="left-footer">
            FINDR — RECONNECT WITH WHAT MATTERS.
        </div>

    </section>

    <!-- CURVED WHITE WAVE -->

    <div class="wave-divider">
        <svg viewBox="0 0 180 800" preserveAspectRatio="none">
            <path d="
                M70 0
                C145 120 145 245 85 365
                C25 485 30 650 90 800
                L180 800
                L180 0
                Z"
                fill="#f8f7f3"/>
        </svg>
    </div>

    <!-- RIGHT LOGIN SECTION -->

    <section class="login-right">

        <div class="login-content">

            <div class="login-card">

                <div class="form-eyebrow">
                    YOUR CAMPUS, CONNECTED
                </div>

                <h2>Sign in</h2>

                <p class="subtitle">
                    Please enter your credentials to continue.
                </p>

                <% if (request.getAttribute("errorMessage") != null) { %>
                    <div class="error-message">
                        <%= request.getAttribute("errorMessage") %>
                    </div>
                <% } %>

                <% if ("success".equals(request.getParameter("registered"))) { %>
                    <div class="success-message">
                        Registration successful! You can now sign in.
                    </div>
                <% } %>

                <form action="<%= request.getContextPath() %>/login" method="post">

                    <div class="form-group">
    <label for="role">Select Your Role</label>

    <select
        id="role"
        name="role"
        class="role-select"
        required>

        <option value="student" selected>Student</option>
        <option value="admin">Admin</option>

    </select>
</div>

                    <div class="form-group">
                        <label for="email">Email Address</label>

                        <input
                            type="email"
                            id="email"
                            name="email"
                            class="form-control"
                            placeholder="Enter your email address"
                            required>
                    </div>

                    <div class="form-group">
                        <label for="password">Password</label>

                        <div class="password-wrapper">
                            <input
                                type="password"
                                id="password"
                                name="password"
                                class="form-control"
                                placeholder="Enter your password"
                                required>

                            <button
                                type="button"
                                class="show-password"
                                onclick="togglePassword()"
                                id="toggleText">
                                Show
                            </button>
                        </div>
                    </div>

                    <a href="#" class="forgot-password">
                        Forgot Password?
                    </a>

                    <button type="submit" class="sign-in-btn">
                        Sign In &nbsp; →
                    </button>

                </form>

                <div class="form-footer">
                    Don't have an account?
                    <a href="register.jsp">Register Now</a>
                </div>

                <a href="index.jsp" class="back-home">
                    ← Back to Home
                </a>

            </div>

            <div class="copyright">
                © 2026 Findr | Campus Lost & Found
            </div>

        </div>

    </section>

</div>

<script>
    function togglePassword() {
        const password = document.getElementById("password");
        const toggleText = document.getElementById("toggleText");

        if (password.type === "password") {
            password.type = "text";
            toggleText.textContent = "Hide";
        } else {
            password.type = "password";
            toggleText.textContent = "Show";
        }
    }
</script>

</body>
</html>
