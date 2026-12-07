
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Findr | Create Account</title>

    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/css/register.css">
</head>

<body>

<div class="auth-wrapper">

    <!-- LEFT BRAND PANEL -->
    <section class="brand-panel">

        <div class="logo">
            <span>⌕</span> Findr
        </div>

        <div class="circle"></div>
        <div class="circle second"></div>

        <div class="brand-content">

            <div class="star">✦</div>

            <div class="eyebrow">
                ONE CAMPUS. ONE COMMUNITY.
            </div>

            <h1>
                Be Part of<br>
                Something<br>
                <em>Meaningful.</em>
            </h1>

            <p>
                Join your campus community and help lost belongings
                find their way home. Every connection makes a difference.
            </p>

            <div class="gold-line"></div>

            <div class="quote">
                "A little help can bring something precious back."
            </div>

        </div>

        <div class="brand-footer">
            FINDR — RECONNECT WITH WHAT MATTERS.
        </div>

    </section>


    <!-- RIGHT REGISTRATION PANEL -->
    <section class="form-panel">

        <div>

            <div class="form-card">

                <div class="form-tag">
                    YOUR CAMPUS, CONNECTED
                </div>

                <h2>Create Account</h2>

                <p class="subtitle">
                    Register to get started with Findr.
                </p>


                <!-- ERROR MESSAGE -->
                <% if (request.getAttribute("errorMessage") != null) { %>

                    <div class="message error">
                        <%= request.getAttribute("errorMessage") %>
                    </div>

                <% } %>


                <!-- REGISTRATION FORM -->
                <form action="<%= request.getContextPath() %>/register"
                      method="post"
                      id="registerForm">

                    <div class="form-group">

                        <label for="name">Full Name</label>

                        <input
                            type="text"
                            id="name"
                            name="fullName"
                            placeholder="Enter your full name"
                            required>

                    </div>


                    <div class="form-group">

                        <label for="email">Email Address</label>

                        <input
                            type="email"
                            id="email"
                            name="email"
                            placeholder="Enter your email"
                            required>

                    </div>


                    <div class="form-group">

                        <label for="phone">Phone Number</label>

                        <input
                            type="tel"
                            id="phone"
                            name="phone"
                            placeholder="Enter your 10-digit phone number"
                            pattern="[0-9]{10}"
                            maxlength="10"
                            required>

                    </div>


                    <div class="form-row">

                        <div class="form-group">

                            <label for="password">Password</label>

                            <input
                                type="password"
                                id="password"
                                name="password"
                                placeholder="Create password"
                                minlength="6"
                                required>

                        </div>


                        <div class="form-group">

                            <label for="confirmPassword">
                                Confirm Password
                            </label>

                            <input
                                type="password"
                                id="confirmPassword"
                                placeholder="Confirm password"
                                minlength="6"
                                required>

                        </div>

                    </div>


                    <button type="submit" class="submit-btn">
                        Create Account &nbsp; →
                    </button>

                </form>


                <div class="form-bottom">
                    Already registered?

                    <a href="<%= request.getContextPath() %>/login.jsp">
                        Sign In
                    </a>
                </div>


                <a class="home-link"
                   href="<%= request.getContextPath() %>/index.jsp">
                    ← Back to Home
                </a>

            </div>


            <div class="copyright">
                © 2026 Findr | Campus Lost & Found
            </div>

        </div>

    </section>

</div>


<!-- PASSWORD VALIDATION -->
<script>

    const registerForm = document.getElementById("registerForm");

    const password = document.getElementById("password");

    const confirmPassword =
        document.getElementById("confirmPassword");

    registerForm.addEventListener("submit", function(event) {

        if (password.value !== confirmPassword.value) {

            event.preventDefault();

            alert("Passwords do not match. Please try again.");

            confirmPassword.focus();

        }

    });

</script>

</body>
</html>
