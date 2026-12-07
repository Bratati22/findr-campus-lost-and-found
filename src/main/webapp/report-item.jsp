
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
if (session.getAttribute("userID") == null) {
    response.sendRedirect("login.jsp");
    return;
}
String context = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Report an Item | Findr</title>
<link rel="stylesheet" href="<%= context %>/css/report.css">

<style>
.verification-section {
    display: none;
    grid-column: 1 / -1;
    background: #faf8f3;
    border: 1px solid #e9dfcd;
    border-radius: 10px;
    padding: 22px;
    margin-top: 8px;
}

.verification-section h3 {
    margin: 0 0 8px;
    color: #29251f;
}

.verification-section .help-text {
    color: #82786e;
    font-size: 13px;
    line-height: 1.6;
    margin-bottom: 18px;
}

.verification-pair {
    padding: 15px 0;
    border-top: 1px solid #e9dfcd;
}

.verification-pair label {
    display: block;
    margin: 10px 0 6px;
    font-size: 13px;
    font-weight: 600;
}

.verification-pair input {
    width: 100%;
    box-sizing: border-box;
}

.verification-note {
    color: #9a7132;
    font-size: 12px;
    margin-top: 12px;
}
</style>
</head>

<body>

<nav class="navbar">
    <div class="logo">findr<span>.</span></div>

    <div class="nav-links">
        <a href="<%= context %>/dashboard">Dashboard</a>
        <a href="<%= context %>/items">Browse Items</a>
        <a href="<%= context %>/my-reports">My Reports</a>
        <a href="<%= context %>/logout">Logout</a>
    </div>
</nav>

<main class="page">

    <div class="heading">
        <div class="tag">THE CAMPUS COMMUNITY</div>
        <h1>Report an Item</h1>
        <p>Help someone reconnect with their missing belongings.</p>
    </div>

    <div class="form-card">

        <div class="section-title">Item Information</div>

        <form action="<%= context %>/report"
              method="post"
              enctype="multipart/form-data">

            <div class="form-grid">

                <div class="form-group">
                    <label>Report Type *</label>
                    <select name="itemType" id="itemType" required>
                        <option value="">Select report type</option>
                        <option value="lost">Lost Item</option>
                        <option value="found">Found Item</option>
                    </select>
                </div>

                <div class="form-group">
                    <label>Item Name *</label>
                    <input type="text"
                           name="itemName"
                           placeholder="e.g. Black Wallet"
                           required>
                </div>

                <div class="form-group">
                    <label>Category *</label>
                    <select name="categoryId" required>
                        <option value="">Select Category</option>
                        <option value="1">Electronics</option>
                        <option value="2">Documents</option>
                        <option value="3">Books & Notes</option>
                        <option value="4">Accessories</option>
                        <option value="5">Wallet & Money</option>
                        <option value="6">Keys</option>
                        <option value="7">Clothing</option>
                        <option value="8">Other</option>
                    </select>
                </div>

                <div class="form-group">
                    <label>Date *</label>
                    <input type="date" name="itemDate" required>
                </div>

                <div class="form-group full">
                    <label>Description *</label>
                    <textarea name="description"
                        placeholder="Describe the item, colour, brand and identifying features..."
                        required></textarea>
                </div>

                <div class="form-group">
                    <label>Location *</label>
                    <input type="text"
                           name="location"
                           placeholder="Where was it lost or found?"
                           required>
                </div>

                <div class="form-group">
                    <label>Contact Number *</label>
                    <input type="tel"
                           name="contactNumber"
                           placeholder="Enter contact number"
                           required>
                </div>

                <!-- Hidden verification questions -->
                <div class="verification-section" id="verificationSection">

                    <h3>✧ Owner Verification Questions</h3>

                    <p class="help-text">
                        Set questions that only the real owner is likely to
                        answer correctly. These questions will be shown to
                        students who claim this found item. Your expected
                        answers will remain private.
                    </p>

                    <div class="verification-pair">
                        <strong>Question 1 *</strong>

                        <label>Question</label>
                        <input type="text"
                               name="verificationQuestion"
                               placeholder="Example: What is the sticker on the back?"
                               required>

                        <label>Expected Answer (private) *</label>
                        <input type="text"
                               name="verificationAnswer"
                               placeholder="Enter the correct answer"
                               required>
                    </div>

                    <div class="verification-pair">
                        <strong>Question 2 *</strong>

                        <label>Question</label>
                        <input type="text"
                               name="verificationQuestion"
                               placeholder="Example: What is written inside the cover?"
                               required>

                        <label>Expected Answer (private) *</label>
                        <input type="text"
                               name="verificationAnswer"
                               placeholder="Enter the correct answer"
                               required>
                    </div>

                    <div class="verification-pair">
                        <strong>Question 3 (Optional)</strong>

                        <label>Question</label>
                        <input type="text"
                               name="verificationQuestion"
                               placeholder="Enter another identifying question">

                        <label>Expected Answer (private)</label>
                        <input type="text"
                               name="verificationAnswer"
                               placeholder="Enter the correct answer">
                    </div>

                    <p class="verification-note">
                        Tip: Avoid questions whose answers are already visible
                        in the item photograph or public description.
                    </p>

                </div>

                <div class="form-group full">
                    <label>Upload Item Image</label>

                    <div class="upload-box">
                        <div class="upload-icon">✧</div>
                        <strong>Upload an item photograph</strong>
                        <p>JPG, PNG or WEBP · Maximum 5 MB</p>

                        <input type="file"
                               name="itemImage"
                               accept="image/png,image/jpeg,image/webp">
                    </div>
                </div>

            </div>

            <button type="submit" class="submit-btn">
                Submit Report →
            </button>

            <div class="note">
                Please provide accurate information to help reunite
                items with their owners.
            </div>

        </form>
    </div>

    <footer class="page-footer">
        Find it. Claim it. Return it. <span>♥</span>
    </footer>

</main>

<script>
const itemType = document.getElementById("itemType");
const verificationSection =
    document.getElementById("verificationSection");

function toggleVerificationQuestions() {
    const isFound = itemType.value === "found";

    verificationSection.style.display = isFound ? "block" : "none";

    verificationSection.querySelectorAll("input").forEach(input => {
        input.required = isFound &&
            !input.closest(".verification-pair")
                  .querySelector("strong")
                  .textContent.includes("Optional");
    });
}

itemType.addEventListener("change", toggleVerificationQuestions);
toggleVerificationQuestions();
</script>

</body>
</html>
