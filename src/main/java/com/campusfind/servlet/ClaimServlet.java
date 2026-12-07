
package com.campusfind.servlet;

import com.campusfind.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.mindrot.jbcrypt.BCrypt;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

@WebServlet("/claim")
public class ClaimServlet extends HttpServlet {

    private boolean isStudent(HttpSession session) {
        return session != null
                && session.getAttribute("userID") != null
                && "student".equalsIgnoreCase(
                    String.valueOf(session.getAttribute("role")));
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userID") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        if (!isStudent(session)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String itemId = request.getParameter("id");

        if (itemId == null || !itemId.matches("\\d+")) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid item ID.");
            return;
        }

        int id = Integer.parseInt(itemId);
        int studentId = (Integer) session.getAttribute("userID");

        String itemSql =
                "SELECT ItemID, UserID, ItemName, ItemType, "
                + "Description, Location, ItemDate "
                + "FROM Items "
                + "WHERE ItemID = ? AND ItemType = 'found' "
                + "AND Status = 'active'";

        String questionSql =
                "SELECT VerificationQuestionID, QuestionText "
                + "FROM ItemVerificationQuestions "
                + "WHERE ItemID = ? "
                + "ORDER BY VerificationQuestionID";

        try (Connection con = DBConnection.getConnection()) {

            try (PreparedStatement ps = con.prepareStatement(itemSql)) {

                ps.setInt(1, id);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        response.sendError(
                                HttpServletResponse.SC_NOT_FOUND,
                                "This item is unavailable for claiming.");
                        return;
                    }

                    int ownerId = rs.getInt("UserID");

                    if (ownerId == studentId) {
                        response.sendError(
                                HttpServletResponse.SC_FORBIDDEN,
                                "You cannot claim an item you reported.");
                        return;
                    }

                    request.setAttribute("itemID", rs.getInt("ItemID"));
                    request.setAttribute("itemName", rs.getString("ItemName"));
                    request.setAttribute("description",
                            rs.getString("Description"));
                    request.setAttribute("location", rs.getString("Location"));
                    request.setAttribute("itemDate", rs.getDate("ItemDate"));
                }
            }

            List<Map<String, Object>> questions = new ArrayList<>();

            try (PreparedStatement ps = con.prepareStatement(questionSql)) {

                ps.setInt(1, id);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {
                        Map<String, Object> question = new HashMap<>();

                        question.put("questionID",
                                rs.getInt("VerificationQuestionID"));

                        question.put("questionText",
                                rs.getString("QuestionText"));

                        questions.add(question);
                    }
                }
            }

            request.setAttribute("verificationQuestions", questions);

            request.getRequestDispatcher("/claim.jsp")
                    .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to load claim form.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userID") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        if (!isStudent(session)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String itemId = request.getParameter("itemId");
        String claimMessage = request.getParameter("claimMessage");

        if (itemId == null || !itemId.matches("\\d+")
                || claimMessage == null
                || claimMessage.trim().isEmpty()
                || claimMessage.trim().length() > 2000) {

            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    "Please provide valid claim details.");
            return;
        }

        int id = Integer.parseInt(itemId);
        int studentId = (Integer) session.getAttribute("userID");

        String[] questionIds =
                request.getParameterValues("verificationQuestionId");

        String[] submittedAnswers =
                request.getParameterValues("verificationAnswer");

        Connection con = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            // Lock the item while validating and creating the claim.
            String itemSql =
                    "SELECT UserID FROM Items WITH (UPDLOCK, HOLDLOCK) "
                    + "WHERE ItemID = ? AND ItemType = 'found' "
                    + "AND Status = 'active'";

            int ownerId;

            try (PreparedStatement ps = con.prepareStatement(itemSql)) {

                ps.setInt(1, id);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        con.rollback();
                        response.sendError(
                                HttpServletResponse.SC_NOT_FOUND,
                                "Item not found or no longer available.");
                        return;
                    }

                    ownerId = rs.getInt("UserID");
                }
            }

            if (ownerId == studentId) {
                con.rollback();
                response.sendError(
                        HttpServletResponse.SC_FORBIDDEN,
                        "You cannot claim your own item.");
                return;
            }

            // Prevent another claim if this item already has
            // an approved or completed claim.
            String approvedSql =
                    "SELECT COUNT(*) FROM Claims "
                    + "WHERE ItemID = ? "
                    + "AND ClaimStatus IN ('approved', 'completed')";

            try (PreparedStatement ps =
                         con.prepareStatement(approvedSql)) {

                ps.setInt(1, id);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next() && rs.getInt(1) > 0) {
                        con.rollback();

                        response.sendError(
                                HttpServletResponse.SC_CONFLICT,
                                "This item already has an approved claim.");
                        return;
                    }
                }
            }

            // Prevent duplicate pending claims by the same student.
            String duplicateSql =
                    "SELECT COUNT(*) FROM Claims "
                    + "WHERE ItemID = ? AND ClaimantID = ? "
                    + "AND ClaimStatus = 'pending'";

            try (PreparedStatement ps =
                         con.prepareStatement(duplicateSql)) {

                ps.setInt(1, id);
                ps.setInt(2, studentId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next() && rs.getInt(1) > 0) {
                        con.rollback();

                        response.sendRedirect(
                                request.getContextPath()
                                + "/claim?id=" + id + "&duplicate=true");
                        return;
                    }
                }
            }

            // Load the expected verification question IDs and hashes.
            Map<Integer, String> expectedAnswers = new HashMap<>();

            String verificationSql =
                    "SELECT VerificationQuestionID, AnswerHash "
                    + "FROM ItemVerificationQuestions "
                    + "WHERE ItemID = ?";

            try (PreparedStatement ps =
                         con.prepareStatement(verificationSql)) {

                ps.setInt(1, id);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {
                        expectedAnswers.put(
                                rs.getInt("VerificationQuestionID"),
                                rs.getString("AnswerHash"));
                    }
                }
            }

            // Ensure the submitted questions match this item's questions.
            if (expectedAnswers.size() > 0) {

                if (questionIds == null
                        || submittedAnswers == null
                        || questionIds.length != expectedAnswers.size()
                        || submittedAnswers.length != expectedAnswers.size()) {

                    con.rollback();

                    response.sendError(
                            HttpServletResponse.SC_BAD_REQUEST,
                            "Please answer all verification questions.");
                    return;
                }

            } else if ((questionIds != null && questionIds.length > 0)
                    || (submittedAnswers != null
                    && submittedAnswers.length > 0)) {

                con.rollback();

                response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST,
                        "Invalid verification questions.");
                return;
            }

            List<Integer> verifiedQuestionIds = new ArrayList<>();
            List<String> verifiedAnswers = new ArrayList<>();
            List<Boolean> correctness = new ArrayList<>();

            Set<Integer> receivedIds = new HashSet<>();

            if (expectedAnswers.size() > 0) {

                for (int i = 0; i < questionIds.length; i++) {

                    if (questionIds[i] == null
                            || !questionIds[i].matches("\\d+")
                            || submittedAnswers[i] == null
                            || submittedAnswers[i].trim().isEmpty()
                            || submittedAnswers[i].trim().length() > 500) {

                        con.rollback();

                        response.sendError(
                                HttpServletResponse.SC_BAD_REQUEST,
                                "Please provide valid answers to all questions.");
                        return;
                    }

                    int questionId = Integer.parseInt(questionIds[i]);

                    if (!expectedAnswers.containsKey(questionId)
                            || !receivedIds.add(questionId)) {

                        con.rollback();

                        response.sendError(
                                HttpServletResponse.SC_BAD_REQUEST,
                                "Invalid verification question.");
                        return;
                    }

                    String answer = submittedAnswers[i].trim();
                    String answerHash = expectedAnswers.get(questionId);

                    boolean isCorrect = false;

                    try {
                        isCorrect = BCrypt.checkpw(answer, answerHash);
                    } catch (IllegalArgumentException ex) {
                        throw new ServletException(
                                "Invalid stored verification answer hash.", ex);
                    }

                    verifiedQuestionIds.add(questionId);
                    verifiedAnswers.add(answer);
                    correctness.add(isCorrect);
                }

                if (receivedIds.size() != expectedAnswers.size()) {
                    con.rollback();

                    response.sendError(
                            HttpServletResponse.SC_BAD_REQUEST,
                            "Please answer every verification question.");
                    return;
                }
            }

            // Create the claim first to obtain its generated ClaimID.
            String insertClaimSql =
                    "INSERT INTO Claims "
                    + "(ItemID, ClaimantID, ClaimMessage, ClaimStatus, "
                    + "CreatedAt, IsDisputed) "
                    + "VALUES (?, ?, ?, 'pending', SYSDATETIME(), 0)";

            int claimId;

            try (PreparedStatement ps = con.prepareStatement(
                    insertClaimSql, Statement.RETURN_GENERATED_KEYS)) {

                ps.setInt(1, id);
                ps.setInt(2, studentId);
                ps.setString(3, claimMessage.trim());

                ps.executeUpdate();

                try (ResultSet keys = ps.getGeneratedKeys()) {

                    if (!keys.next()) {
                        throw new ServletException(
                                "Unable to generate claim ID.");
                    }

                    claimId = keys.getInt(1);
                }
            }

            // Save submitted answers and their correctness.
            String insertAnswerSql =
                    "INSERT INTO ClaimVerificationAnswers "
                    + "(ClaimID, VerificationQuestionID, SubmittedAnswer, "
                    + "IsCorrect, CreatedAt) "
                    + "VALUES (?, ?, ?, ?, SYSDATETIME())";

            try (PreparedStatement ps =
                         con.prepareStatement(insertAnswerSql)) {

                for (int i = 0; i < verifiedQuestionIds.size(); i++) {

                    ps.setInt(1, claimId);
                    ps.setInt(2, verifiedQuestionIds.get(i));
                    ps.setString(3, verifiedAnswers.get(i));
                    ps.setBoolean(4, correctness.get(i));

                    ps.addBatch();
                }

                if (!verifiedQuestionIds.isEmpty()) {
                    ps.executeBatch();
                }
            }

            con.commit();

            response.sendRedirect(
                    request.getContextPath()
                    + "/claim?id=" + id + "&submitted=true");

        } catch (Exception e) {

            if (con != null) {
                try {
                    con.rollback();
                } catch (Exception rollbackError) {
                    rollbackError.printStackTrace();
                }
            }

            e.printStackTrace();

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to submit your claim.");

        } finally {

            if (con != null) {
                try {
                    con.setAutoCommit(true);
                    con.close();
                } catch (Exception closeError) {
                    closeError.printStackTrace();
                }
            }
        }
    }
}
