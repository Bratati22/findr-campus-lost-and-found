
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

@WebServlet("/admin-disputes")
public class AdminDisputesServlet extends HttpServlet {

    private boolean isAdmin(HttpServletRequest request) {
        HttpSession session = request.getSession(false);

        return session != null
                && session.getAttribute("userID") != null
                && "admin".equalsIgnoreCase(
                    String.valueOf(session.getAttribute("role")));
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdmin(request)) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        List<Map<String, Object>> disputes = new ArrayList<>();

        String sql =
            "SELECT c.ClaimID, c.ItemID, c.ClaimMessage, " +
            "c.ClaimStatus, c.CreatedAt, c.AdminDecision, " +
            "c.AdminNotes, c.IsDisputed, i.ItemName, " +
            "i.ItemType, u.FullName AS ClaimantName " +
            "FROM Claims c " +
            "INNER JOIN Items i ON c.ItemID = i.ItemID " +
            "INNER JOIN Users u ON c.ClaimantID = u.UserID " +
            "WHERE c.IsDisputed = 1 " +
            "ORDER BY c.CreatedAt DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String, Object> dispute = new HashMap<>();

                dispute.put("claimID", rs.getInt("ClaimID"));
                dispute.put("itemID", rs.getInt("ItemID"));
                dispute.put("claimMessage", rs.getString("ClaimMessage"));
                dispute.put("claimStatus", rs.getString("ClaimStatus"));
                dispute.put("createdAt", rs.getTimestamp("CreatedAt"));
                dispute.put("adminDecision", rs.getString("AdminDecision"));
                dispute.put("adminNotes", rs.getString("AdminNotes"));
                dispute.put("itemName", rs.getString("ItemName"));
                dispute.put("itemType", rs.getString("ItemType"));
                dispute.put("claimantName", rs.getString("ClaimantName"));

                disputes.add(dispute);
            }

            request.setAttribute("disputes", disputes);
            request.getRequestDispatcher("/admin-disputes.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(
                HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                "Unable to load disputed claims.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdmin(request)) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String claimIdText = request.getParameter("claimId");
        String decision = request.getParameter("decision");
        String notes = request.getParameter("adminNotes");

        if (claimIdText == null
                || !claimIdText.matches("\\d+")
                || decision == null
                || !("approved".equalsIgnoreCase(decision)
                     || "rejected".equalsIgnoreCase(decision))) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid dispute resolution.");
            return;
        }

        HttpSession session = request.getSession(false);
        Object adminObject = session.getAttribute("userID");

        if (!(adminObject instanceof Number)) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int adminID = ((Number) adminObject).intValue();
        int claimID;

        try {
            claimID = Integer.parseInt(claimIdText);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                               "Invalid claim ID.");
            return;
        }

        String result = "notfound";

        try (Connection con = DBConnection.getConnection()) {

            con.setAutoCommit(false);

            try {
                int itemID = -1;

                // Lock the item and disputed claim while resolving.
                String lockSql =
                    "SELECT c.ItemID " +
                    "FROM Items i WITH (UPDLOCK, HOLDLOCK) " +
                    "INNER JOIN Claims c WITH (UPDLOCK, HOLDLOCK) " +
                    "ON i.ItemID = c.ItemID " +
                    "WHERE c.ClaimID = ? AND c.IsDisputed = 1";

                try (PreparedStatement ps = con.prepareStatement(lockSql)) {
                    ps.setInt(1, claimID);

                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            itemID = rs.getInt("ItemID");
                        }
                    }
                }

                if (itemID == -1) {
                    con.rollback();
                    result = "notfound";

                } else {

                    String finalDecision = decision.toLowerCase();

                    // An admin must not approve a second claim for the same item.
                    if ("approved".equals(finalDecision)) {

                        String conflictSql =
                            "SELECT COUNT(*) " +
                            "FROM Claims WITH (UPDLOCK, HOLDLOCK) " +
                            "WHERE ItemID = ? " +
                            "AND ClaimID <> ? " +
                            "AND ClaimStatus IN ('approved', 'completed')";

                        int existingApprovedClaims = 0;

                        try (PreparedStatement ps =
                                 con.prepareStatement(conflictSql)) {

                            ps.setInt(1, itemID);
                            ps.setInt(2, claimID);

                            try (ResultSet rs = ps.executeQuery()) {
                                if (rs.next()) {
                                    existingApprovedClaims = rs.getInt(1);
                                }
                            }
                        }

                        if (existingApprovedClaims > 0) {
                            con.rollback();
                            result = "conflict";

                        } else {
                            result = resolveClaim(
                                con, claimID, adminID,
                                finalDecision, notes);
                        }

                    } else {
                        result = resolveClaim(
                            con, claimID, adminID,
                            finalDecision, notes);
                    }
                }

                if (!"conflict".equals(result)
                        && !"notfound".equals(result)) {
                    con.commit();
                }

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
                "Unable to resolve dispute.");
            return;
        }

        response.sendRedirect(
            request.getContextPath()
            + "/admin-disputes?updated=" + result);
    }

    private String resolveClaim(Connection con,
                                int claimID,
                                int adminID,
                                String decision,
                                String notes) throws Exception {

        String sql =
            "UPDATE Claims SET ClaimStatus = ?, " +
            "AdminDecision = ?, AdminNotes = ?, " +
            "ReviewedByAdminID = ?, " +
            "AdminReviewedAt = SYSDATETIME(), " +
            "IsDisputed = 0 " +
            "WHERE ClaimID = ? AND IsDisputed = 1";

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, decision);
            ps.setString(2, decision);
            ps.setString(3, notes == null ? "" : notes.trim());
            ps.setInt(4, adminID);
            ps.setInt(5, claimID);

            return ps.executeUpdate() > 0 ? "success" : "notfound";
        }
    }
}
