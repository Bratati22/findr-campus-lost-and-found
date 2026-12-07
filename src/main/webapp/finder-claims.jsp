
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%!
    public String safeFinder(Object value) {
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

    if (session.getAttribute("userID") == null) {
        response.sendRedirect(context + "/login.jsp");
        return;
    }

    List<Map<String, Object>> claims =
        (List<Map<String, Object>>) request.getAttribute("claims");

    if (claims == null) claims = new ArrayList<>();

    SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM yyyy");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Incoming Claims | Findr</title>

    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&family=Playfair+Display:wght@600;700&display=swap" rel="stylesheet">

    <style>
        * { box-sizing:border-box; margin:0; padding:0; }

        body {
            font-family:'DM Sans',sans-serif;
            background:#f6f5f1;
            color:#292720;
        }

        header {
            background:#25241f;
            padding:18px 7%;
            display:flex;
            justify-content:space-between;
            align-items:center;
        }

        .logo {
            color:white;
            text-decoration:none;
            font-size:25px;
            font-weight:800;
        }

        .logo span { color:#d2aa50; }

        nav { display:flex; gap:24px; flex-wrap:wrap; }

        nav a {
            color:#d4d0c5;
            text-decoration:none;
            font-size:13px;
            font-weight:600;
        }

        nav a:hover, nav a.active { color:#d2aa50; }

        main {
            max-width:1100px;
            margin:auto;
            padding:48px 24px 70px;
        }

        .eyebrow {
            color:#a4833e;
            font-size:11px;
            font-weight:800;
            letter-spacing:2px;
            margin-bottom:12px;
        }

        h1 {
            font-family:'Playfair Display',serif;
            font-size:38px;
            margin-bottom:10px;
        }

        h1 span { color:#b18a3c; }

        .intro {
            color:#817c71;
            font-size:14px;
            margin-bottom:30px;
            line-height:1.6;
        }

        .feedback {
            padding:14px 18px;
            border-radius:8px;
            margin-bottom:20px;
            font-size:13px;
        }

        .success { background:#e5f2e7; color:#39764b; }
        .error { background:#f9e8e5; color:#ac5044; }

        .claim {
            background:white;
            border:1px solid #e9e4d9;
            border-radius:13px;
            padding:24px;
            margin-bottom:18px;
            box-shadow:0 5px 20px rgba(0,0,0,.035);
        }

        .top {
            display:flex;
            justify-content:space-between;
            gap:15px;
            align-items:flex-start;
            padding-bottom:17px;
            border-bottom:1px solid #eeeae2;
        }

        .label {
            color:#a4833e;
            font-size:10px;
            font-weight:800;
            letter-spacing:1.5px;
            margin-bottom:8px;
            text-transform:uppercase;
        }

        h2 {
            font-family:'Playfair Display',serif;
            font-size:22px;
        }

        .id {
            color:#999285;
            font-size:11px;
            margin-top:7px;
        }

        .status {
            padding:8px 13px;
            border-radius:25px;
            font-size:11px;
            font-weight:800;
            text-transform:capitalize;
            white-space:nowrap;
        }

        .pending { background:#fff2d9; color:#a36d16; }
        .approved { background:#e5f2e7; color:#39764b; }
        .rejected { background:#f9e8e5; color:#ac5044; }
        .disputed { background:#f2e8fb; color:#8051a5; }
        .completed { background:#e5f2e7; color:#39764b; }

        .details {
            display:grid;
            grid-template-columns:repeat(3,1fr);
            gap:18px;
            padding:20px 0;
        }

        .detail-label {
            display:block;
            color:#999285;
            font-size:11px;
            margin-bottom:7px;
        }

        .detail-value {
            font-size:13px;
            font-weight:700;
            overflow-wrap:anywhere;
        }

        .message {
            background:#f8f7f3;
            border-left:3px solid #d2aa50;
            padding:16px;
            border-radius:0 8px 8px 0;
            font-size:13px;
            color:#666157;
            line-height:1.7;
            overflow-wrap:anywhere;
        }

        /* Verification answers */
        .verification {
            margin-top:18px;
            padding:19px;
            background:#fbf8ef;
            border:1px solid #eee3c9;
            border-radius:9px;
        }

        .verification-heading {
            font-size:15px;
            font-weight:800;
            margin-bottom:5px;
            color:#292720;
        }

        .verification-note {
            color:#817c71;
            font-size:12px;
            line-height:1.5;
            margin-bottom:15px;
        }

        .answer-card {
            background:white;
            border:1px solid #eeeae2;
            border-radius:8px;
            padding:13px 15px;
            margin-top:10px;
        }

        .question {
            font-size:12px;
            font-weight:800;
            color:#8b713d;
            margin-bottom:7px;
        }

        .answer {
            font-size:13px;
            color:#514d44;
            line-height:1.6;
            overflow-wrap:anywhere;
        }

        .answer-result {
            display:inline-block;
            margin-top:9px;
            padding:5px 9px;
            border-radius:20px;
            font-size:10px;
            font-weight:800;
        }

        .correct {
            background:#e5f2e7;
            color:#39764b;
        }

        .incorrect {
            background:#f9e8e5;
            color:#ac5044;
        }

        .no-answers {
            font-size:12px;
            color:#817c71;
        }

        .actions {
            display:flex;
            gap:10px;
            margin-top:18px;
            flex-wrap:wrap;
        }

        button {
            padding:11px 18px;
            border:0;
            border-radius:7px;
            font-weight:700;
            cursor:pointer;
            font-family:inherit;
        }

        .approve { background:#39764b; color:white; }
        .reject { background:#ac5044; color:white; }
        .approve:hover { background:#2d603c; }
        .reject:hover { background:#914237; }

        .handover {
            margin-top:18px;
            padding:17px;
            background:#eef6ef;
            border:1px solid #d5e8d8;
            border-radius:9px;
            color:#39764b;
            font-size:13px;
            line-height:1.8;
        }

        .handover strong {
            display:block;
            margin-bottom:7px;
            font-size:14px;
        }

        .confirm {
            margin-top:12px;
            background:#39764b;
            color:white;
        }

        .empty {
            background:white;
            padding:55px 20px;
            border:1px solid #e9e4d9;
            border-radius:13px;
            text-align:center;
        }

        .empty p {
            color:#817c71;
            font-size:13px;
            margin-top:10px;
        }

        @media(max-width:650px) {
            header { flex-direction:column; gap:17px; }
            nav { justify-content:center; gap:14px; }
            main { padding:35px 16px; }
            h1 { font-size:32px; }
            .details { grid-template-columns:1fr 1fr; }
            .top { flex-direction:column; }
        }
    </style>
</head>

<body>

<header>
    <a href="<%= context %>/dashboard" class="logo">
        Findr<span>.</span>
    </a>

    <nav>
        <a href="<%= context %>/dashboard">Dashboard</a>
        <a href="<%= context %>/items">Browse Items</a>
        <a href="<%= context %>/my-claims">My Claims</a>
        <a href="<%= context %>/finder-claims" class="active">Incoming Claims</a>
        <a href="<%= context %>/logout">Logout</a>
    </nav>
</header>

<main>
    <p class="eyebrow">YOUR REPORTED ITEMS</p>
    <h1>Incoming <span>Claims.</span></h1>
    <p class="intro">
        Review claims submitted by students for the items you reported as found.
        Check their verification answers before approving or rejecting a claim.
        After handover, confirm that you have given the item to the claimant.
    </p>

    <% if ("updated".equals(request.getParameter("result"))) { %>
        <div class="feedback success">The claim decision has been saved.</div>
    <% } else if ("notupdated".equals(request.getParameter("result"))) { %>
        <div class="feedback error">
            The claim could not be updated. It may already have a decision, or another claim may have been approved.
        </div>
    <% } %>

    <% if ("success".equals(request.getParameter("handover"))) { %>
        <div class="feedback success">
            Your handover confirmation has been recorded. The claim is completed once both students confirm.
        </div>
    <% } else if ("invalid".equals(request.getParameter("handover"))) { %>
        <div class="feedback error">
            This claim is not currently eligible for handover confirmation.
        </div>
    <% } %>

    <% if (claims.isEmpty()) { %>
        <div class="empty">
            <h2>No Incoming Claims</h2>
            <p>You haven't received any claims for your found items yet.</p>
        </div>
    <% } else { %>

        <% for (Map<String, Object> claim : claims) {

            String status = String.valueOf(claim.get("claimStatus"));
            boolean disputed = Boolean.TRUE.equals(claim.get("isDisputed"));
            boolean claimantConfirmed =
                Boolean.TRUE.equals(claim.get("claimantConfirmed"));
            boolean finderConfirmed =
                Boolean.TRUE.equals(claim.get("finderConfirmed"));

            String statusClass = "pending";
            if (disputed) statusClass = "disputed";
            else if ("approved".equalsIgnoreCase(status)) statusClass = "approved";
            else if ("rejected".equalsIgnoreCase(status)) statusClass = "rejected";
            else if ("completed".equalsIgnoreCase(status)) statusClass = "completed";

            String displayStatus = disputed ? "Disputed" : status;

            Object created = claim.get("createdAt");
            String createdText = created instanceof Date
                ? dateFormat.format((Date) created) : "Not available";

            List<Map<String, Object>> verificationAnswers =
                (List<Map<String, Object>>) claim.get("verificationAnswers");
        %>

            <article class="claim">

                <div class="top">
                    <div>
                        <p class="label">Claimed Item</p>
                        <h2><%= safeFinder(claim.get("itemName")) %></h2>
                        <p class="id">
                            Claim #<%= safeFinder(claim.get("claimID")) %>
                        </p>
                    </div>

                    <span class="status <%= statusClass %>">
                        <%= safeFinder(displayStatus) %>
                    </span>
                </div>

                <div class="details">
                    <div>
                        <span class="detail-label">Claimant</span>
                        <span class="detail-value">
                            <%= safeFinder(claim.get("claimantName")) %>
                        </span>
                    </div>

                    <div>
                        <span class="detail-label">Submitted On</span>
                        <span class="detail-value"><%= createdText %></span>
                    </div>

                    <div>
                        <span class="detail-label">Item ID</span>
                        <span class="detail-value">
                            <%= safeFinder(claim.get("itemID")) %>
                        </span>
                    </div>
                </div>

                <div class="message">
                    <span class="label">Claimant's Explanation</span>
                    <%= safeFinder(claim.get("claimMessage")) %>
                </div>

                <!-- Verification answers visible to the finder -->
                <div class="verification">
                    <p class="verification-heading">Verification Answers</p>
                    <p class="verification-note">
                        Compare the claimant's answers with what you know about the item.
                        The result indicates whether each answer matched your saved answer.
                    </p>

                    <% if (verificationAnswers == null || verificationAnswers.isEmpty()) { %>
                        <p class="no-answers">
                            No verification answers were submitted for this claim.
                        </p>
                    <% } else { %>

                        <% for (Map<String, Object> answer : verificationAnswers) {
                            boolean answerCorrect =
                                Boolean.TRUE.equals(answer.get("isCorrect"));
                        %>

                            <div class="answer-card">
                                <p class="question">
                                    <%= safeFinder(answer.get("questionText")) %>
                                </p>

                                <p class="answer">
                                    <%= safeFinder(answer.get("submittedAnswer")) %>
                                </p>

                                <span class="answer-result <%= answerCorrect ? "correct" : "incorrect" %>">
                                    <%= answerCorrect ? "Answer matched" : "Answer did not match" %>
                                </span>
                            </div>

                        <% } %>

                    <% } %>
                </div>

                <% if ("pending".equalsIgnoreCase(status) && !disputed) { %>

                    <div class="actions">
                        <form action="<%= context %>/finder-claims" method="post"
                              onsubmit="return confirm('Approve this claim?');">
                            <input type="hidden" name="claimID"
                                   value="<%= safeFinder(claim.get("claimID")) %>">
                            <input type="hidden" name="decision" value="approved">
                            <button class="approve" type="submit">Approve Claim</button>
                        </form>

                        <form action="<%= context %>/finder-claims" method="post"
                              onsubmit="return confirm('Reject this claim?');">
                            <input type="hidden" name="claimID"
                                   value="<%= safeFinder(claim.get("claimID")) %>">
                            <input type="hidden" name="decision" value="rejected">
                            <button class="reject" type="submit">Reject Claim</button>
                        </form>
                    </div>

                <% } else if ("approved".equalsIgnoreCase(status) && !disputed) { %>

                    <div class="handover">
                        <strong>Handover Progress</strong>

                        Claimant confirmation:
                        <%= claimantConfirmed ? "Confirmed" : "Awaiting claimant" %><br>

                        Your confirmation:
                        <%= finderConfirmed ? "Confirmed" : "Not confirmed yet" %>

                        <% if (!finderConfirmed) { %>
                            <form action="<%= context %>/confirm-handover"
                                  method="post"
                                  onsubmit="return confirm('Confirm that you have physically handed over this item?');">
                                <input type="hidden" name="claimID"
                                       value="<%= safeFinder(claim.get("claimID")) %>">
                                <button class="confirm" type="submit">
                                    Confirm Handover Completed
                                </button>
                            </form>
                        <% } %>
                    </div>

                <% } else if ("completed".equalsIgnoreCase(status)) { %>

                    <div class="handover">
                        <strong>Handover Completed</strong>
                        Both students have confirmed that the item was handed over.
                    </div>

                <% } else if (disputed) { %>

                    <div class="handover">
                        This claim is disputed and is waiting for admin review.
                    </div>

                <% } %>

            </article>

        <% } %>

    <% } %>
</main>

</body>
</html>
