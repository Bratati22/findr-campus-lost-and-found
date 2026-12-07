
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>

<%
    HttpSession currentSession = request.getSession(false);

    if (currentSession == null ||
        currentSession.getAttribute("userID") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String context = request.getContextPath();

    Integer itemID = (Integer) request.getAttribute("itemID");
    String itemName = (String) request.getAttribute("itemName");
    String description = (String) request.getAttribute("description");
    String location = (String) request.getAttribute("location");
    java.sql.Date itemDate = (java.sql.Date) request.getAttribute("itemDate");

    List<Map<String, Object>> verificationQuestions =
        (List<Map<String, Object>>) request.getAttribute("verificationQuestions");

    String submitted = request.getParameter("submitted");
    String duplicate = request.getParameter("duplicate");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Claim Item | Findr</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }

        body {
            min-height: 100vh;
            background: #f5f6fb;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 25px;
            color: #25243a;
        }

        .container {
            width: 100%;
            max-width: 600px;
            background: white;
            padding: 35px;
            border-radius: 16px;
            box-shadow: 0 8px 30px rgba(0, 0, 0, 0.07);
        }

        .brand {
            font-size: 25px;
            font-weight: bold;
            color: #292344;
            margin-bottom: 25px;
        }

        .brand span {
            color: #7657d5;
        }

        h2 {
            margin-bottom: 10px;
            font-size: 25px;
        }

        .subtitle {
            color: #777;
            font-size: 14px;
            margin-bottom: 25px;
            line-height: 1.5;
        }

        .item-details {
            background: #f7f5ff;
            border: 1px solid #e8e1ff;
            padding: 20px;
            border-radius: 12px;
            margin-bottom: 25px;
        }

        .item-details h3 {
            margin-bottom: 12px;
            color: #5540a5;
        }

        .detail {
            margin: 9px 0;
            font-size: 14px;
            line-height: 1.5;
        }

        .detail strong {
            color: #38334d;
        }

        label {
            display: block;
            font-weight: 600;
            margin-bottom: 9px;
        }

        textarea, .answer-input {
            width: 100%;
            padding: 13px;
            border: 1px solid #d9d6e5;
            border-radius: 9px;
            outline: none;
            font-size: 14px;
            margin-bottom: 20px;
        }

        textarea {
            min-height: 130px;
            resize: vertical;
        }

        textarea:focus, .answer-input:focus {
            border-color: #7657d5;
        }

        .hint {
            color: #777;
            font-size: 12px;
            margin-top: -12px;
            margin-bottom: 20px;
        }

        .verification-box {
            background: #faf9ff;
            border: 1px solid #e8e1ff;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 25px;
        }

        .verification-box h3 {
            color: #5540a5;
            margin-bottom: 8px;
            font-size: 17px;
        }

        .verification-help {
            font-size: 13px;
            color: #777;
            line-height: 1.5;
            margin-bottom: 20px;
        }

        .question {
            border-top: 1px solid #e8e1ff;
            padding-top: 16px;
            margin-top: 16px;
        }

        .question label {
            font-size: 14px;
            line-height: 1.5;
        }

        .answer-input {
            margin-top: 8px;
            margin-bottom: 0;
        }

        .message {
            padding: 12px;
            border-radius: 8px;
            margin-bottom: 18px;
            font-size: 14px;
        }

        .success {
            background: #e8f8ee;
            color: #237344;
        }

        .warning {
            background: #fff4df;
            color: #8a5b10;
        }

        .buttons {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
        }

        button, .back-btn {
            padding: 13px 20px;
            border-radius: 8px;
            border: none;
            cursor: pointer;
            font-size: 14px;
            font-weight: 600;
            text-decoration: none;
            text-align: center;
        }

        button {
            background: #7657d5;
            color: white;
            flex: 1;
        }

        button:hover {
            background: #6243c0;
        }

        .back-btn {
            background: #eeeaf8;
            color: #5540a5;
        }

        @media(max-width: 500px) {
            .container {
                padding: 23px;
            }

            .buttons {
                flex-direction: column;
            }
        }
    </style>
</head>

<body>

<div class="container">

    <div class="brand">⌕ findr<span>.</span></div>

    <h2>Claim This Item</h2>

    <p class="subtitle">
        Provide details to help the item reporter verify that this item belongs to you.
    </p>

    <% if ("true".equals(submitted)) { %>
        <div class="message success">
            Your claim has been submitted successfully!
        </div>
    <% } %>

    <% if ("true".equals(duplicate)) { %>
        <div class="message warning">
            You already have a pending claim for this item.
        </div>
    <% } %>

    <% if (itemID != null) { %>

        <div class="item-details">
            <h3><%= itemName %></h3>

            <p class="detail">
                <strong>Description:</strong>
                <%= description == null ? "Not provided" : description %>
            </p>

            <p class="detail">
                <strong>Location:</strong>
                <%= location == null ? "Not provided" : location %>
            </p>

            <p class="detail">
                <strong>Date:</strong>
                <%= itemDate == null ? "Not provided" : itemDate %>
            </p>
        </div>

        <% if (!"true".equals(submitted) &&
               !"true".equals(duplicate)) { %>

            <form action="<%= context %>/claim" method="post">

                <input type="hidden" name="itemId"
                       value="<%= itemID %>">

                <% if (verificationQuestions != null &&
                       !verificationQuestions.isEmpty()) { %>

                    <div class="verification-box">

                        <h3>✧ Owner Verification</h3>

                        <p class="verification-help">
                            The finder has provided these questions to
                            verify ownership. Answer them as accurately
                            as possible.
                        </p>

                        <% for (Map<String, Object> question :
                                verificationQuestions) { %>

                            <div class="question">

                                <label>
                                    <%= question.get("questionText") %>
                                </label>

                                <input type="hidden"
                                       name="verificationQuestionId"
                                       value="<%= question.get("questionID") %>">

                                <input type="text"
                                       class="answer-input"
                                       name="verificationAnswer"
                                       placeholder="Enter your answer"
                                       maxlength="500"
                                       required>

                            </div>

                        <% } %>

                    </div>

                <% } %>

                <label for="claimMessage">
                    Why do you believe this item belongs to you?
                </label>

                <textarea
                    id="claimMessage"
                    name="claimMessage"
                    placeholder="Describe identifying details, ownership evidence, or anything that can help verify your claim..."
                    required maxlength="2000"></textarea>

                <p class="hint">
                    Do not include passwords or other sensitive information.
                </p>

                <div class="buttons">
                    <button type="submit">Submit Claim</button>

                    <a class="back-btn"
                       href="<%= context %>/items">
                        Go Back
                    </a>
                </div>

            </form>

        <% } else { %>

            <a class="back-btn" href="<%= context %>/items">
                Back to Items
            </a>

        <% } %>

    <% } else { %>

        <p class="message warning">
            Item information is unavailable. Please open the claim page from Browse Items.
        </p>

        <a class="back-btn" href="<%= context %>/items">
            Browse Items
        </a>

    <% } %>

</div>

</body>
</html>
