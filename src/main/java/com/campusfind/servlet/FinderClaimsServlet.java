
package com.campusfind.servlet;

import com.campusfind.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/finder-claims")
public class FinderClaimsServlet extends HttpServlet {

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

        if (!isStudent(session)) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        int finderID = (Integer) session.getAttribute("userID");

        List<Map<String, Object>> claims = new ArrayList<>();

        String sql =
                "SELECT c.ClaimID, c.ItemID, c.ClaimantID, "
                + "c.ClaimMessage, c.ClaimStatus, c.CreatedAt, "
                + "c.IsDisputed, c.ClaimantConfirmed, "
                + "c.FinderConfirmed, c.HandoverCompletedAt, "
                + "i.ItemName, i.ItemType, "
                + "u.FullName AS ClaimantName "
                + "FROM Claims c "
                + "INNER JOIN Items i ON c.ItemID = i.ItemID "
                + "INNER JOIN Users u ON c.ClaimantID = u.UserID "
                + "WHERE i.UserID = ? "
                + "ORDER BY c.CreatedAt DESC";

        String answersSql =
                "SELECT q.QuestionText, a.SubmittedAnswer, a.IsCorrect "
                + "FROM ClaimVerificationAnswers a "
                + "INNER JOIN ItemVerificationQuestions q "
                + "ON a.VerificationQuestionID = q.VerificationQuestionID "
                + "WHERE a.ClaimID = ? "
                + "ORDER BY a.AnswerID";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, finderID);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> claim = new HashMap<>();

                    int claimID = rs.getInt("ClaimID");

                    claim.put("claimID", claimID);
                    claim.put("itemID", rs.getInt("ItemID"));
                    claim.put("claimantID", rs.getInt("ClaimantID"));
                    claim.put("claimMessage", rs.getString("ClaimMessage"));
                    claim.put("claimStatus", rs.getString("ClaimStatus"));
                    claim.put("createdAt", rs.getTimestamp("CreatedAt"));

                    claim.put("isDisputed", rs.getBoolean("IsDisputed"));

                    claim.put("claimantConfirmed",
                            rs.getBoolean("ClaimantConfirmed"));

                    claim.put("finderConfirmed",
                            rs.getBoolean("FinderConfirmed"));

                    claim.put("handoverCompletedAt",
                            rs.getTimestamp("HandoverCompletedAt"));

                    claim.put("itemName", rs.getString("ItemName"));
                    claim.put("itemType", rs.getString("ItemType"));
                    claim.put("claimantName",
                            rs.getString("ClaimantName"));

                    // Load verification answers for this claim.
                    List<Map<String, Object>> answers =
                            new ArrayList<>();

                    try (PreparedStatement answerPS =
                                 con.prepareStatement(answersSql)) {

                        answerPS.setInt(1, claimID);

                        try (ResultSet answerRS =
                                     answerPS.executeQuery()) {

                            while (answerRS.next()) {

                                Map<String, Object> answer =
                                        new HashMap<>();

                                answer.put("questionText",
                                        answerRS.getString("QuestionText"));

                                answer.put("submittedAnswer",
                                        answerRS.getString("SubmittedAnswer"));

                                answer.put("isCorrect",
                                        answerRS.getBoolean("IsCorrect"));

                                answers.add(answer);
                            }
                        }
                    }

                    claim.put("verificationAnswers", answers);

                    claims.add(claim);
                }
            }

            request.setAttribute("claims", claims);

            request.getRequestDispatcher("/finder-claims.jsp")
                    .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to load incoming claims.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (!isStudent(session)) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        String claimIDText = request.getParameter("claimID");
        String decision = request.getParameter("decision");

        if (claimIDText == null
                || !claimIDText.matches("\\d+")
                || decision == null
                || !("approved".equalsIgnoreCase(decision)
                || "rejected".equalsIgnoreCase(decision))) {

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid claim decision.");
            return;
        }

        int claimID = Integer.parseInt(claimIDText);
        int finderID = (Integer) session.getAttribute("userID");

        String normalizedDecision = decision.toLowerCase();

        try (Connection con = DBConnection.getConnection()) {

            con.setAutoCommit(false);

            try {
                // Lock the claim and item to prevent conflicting decisions.
                String lockSql =
                        "SELECT c.ItemID, c.ClaimStatus, c.IsDisputed "
                        + "FROM Claims c WITH (UPDLOCK, HOLDLOCK) "
                        + "INNER JOIN Items i WITH (UPDLOCK, HOLDLOCK) "
                        + "ON c.ItemID = i.ItemID "
                        + "WHERE c.ClaimID = ? AND i.UserID = ? "
                        + "AND i.ItemType = 'found' "
                        + "AND i.Status = 'active'";

                int itemID;

                try (PreparedStatement ps =
                             con.prepareStatement(lockSql)) {

                    ps.setInt(1, claimID);
                    ps.setInt(2, finderID);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (!rs.next()) {
                            con.rollback();

                            response.sendError(
                                    HttpServletResponse.SC_NOT_FOUND,
                                    "Claim not found or access denied.");
                            return;
                        }

                        itemID = rs.getInt("ItemID");

                        if (!"pending".equalsIgnoreCase(
                                rs.getString("ClaimStatus"))
                                || rs.getBoolean("IsDisputed")) {

                            con.rollback();

                            response.sendRedirect(
                                    request.getContextPath()
                                    + "/finder-claims?result=notupdated");
                            return;
                        }
                    }
                }

                // Do not approve another claim for an item
                // that already has an approved or completed claim.
                if ("approved".equals(normalizedDecision)) {

                    String existingSql =
                            "SELECT COUNT(*) FROM Claims "
                            + "WHERE ItemID = ? AND ClaimID <> ? "
                            + "AND ClaimStatus IN ('approved', 'completed')";

                    try (PreparedStatement ps =
                                 con.prepareStatement(existingSql)) {

                        ps.setInt(1, itemID);
                        ps.setInt(2, claimID);

                        try (ResultSet rs = ps.executeQuery()) {

                            if (rs.next() && rs.getInt(1) > 0) {
                                con.rollback();

                                response.sendRedirect(
                                        request.getContextPath()
                                        + "/finder-claims?result=notupdated");
                                return;
                            }
                        }
                    }
                }

                String updateSql =
                        "UPDATE Claims SET ClaimStatus = ? "
                        + "WHERE ClaimID = ? "
                        + "AND ClaimStatus = 'pending' "
                        + "AND IsDisputed = 0";

                try (PreparedStatement ps =
                             con.prepareStatement(updateSql)) {

                    ps.setString(1, normalizedDecision);
                    ps.setInt(2, claimID);

                    if (ps.executeUpdate() != 1) {
                        con.rollback();

                        response.sendRedirect(
                                request.getContextPath()
                                + "/finder-claims?result=notupdated");
                        return;
                    }
                }

                con.commit();

                response.sendRedirect(
                        request.getContextPath()
                        + "/finder-claims?result=updated");

            } catch (Exception e) {
                con.rollback();
                throw e;
            } finally {
                con.setAutoCommit(true);
            }

        } catch (Exception e) {
            e.printStackTrace();

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to update claim.");
        }
    }
}
