
package com.campusfind.servlet;

import com.campusfind.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/confirm-handover")
public class ConfirmHandoverServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String ctx = request.getContextPath();

        if (session == null || session.getAttribute("userID") == null ||
            !"student".equalsIgnoreCase(String.valueOf(session.getAttribute("role")))) {
            response.sendRedirect(ctx + "/login.jsp");
            return;
        }

        String claimText = request.getParameter("claimID");
        if (claimText == null || !claimText.matches("\\d+")) {
            response.sendError(400, "Invalid claim ID.");
            return;
        }

        int claimID = Integer.parseInt(claimText);
        int userID = ((Number) session.getAttribute("userID")).intValue();
        String redirect = "/my-claims";

        try (Connection con = DBConnection.getConnection()) {
            con.setAutoCommit(false);

            try {
                int claimantID, finderID;
                boolean disputed, claimantConfirmed, finderConfirmed;
                String status;

                String sql =
                    "SELECT c.ClaimStatus,c.IsDisputed,c.ClaimantID," +
                    "c.ClaimantConfirmed,c.FinderConfirmed,i.UserID AS FinderID " +
                    "FROM Claims c WITH (UPDLOCK,HOLDLOCK) " +
                    "JOIN Items i ON c.ItemID=i.ItemID WHERE c.ClaimID=?";

                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, claimID);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            con.rollback();
                            response.sendError(404, "Claim not found.");
                            return;
                        }
                        status = rs.getString("ClaimStatus");
                        disputed = rs.getBoolean("IsDisputed");
                        claimantID = rs.getInt("ClaimantID");
                        finderID = rs.getInt("FinderID");
                        claimantConfirmed = rs.getBoolean("ClaimantConfirmed");
                        finderConfirmed = rs.getBoolean("FinderConfirmed");
                    }
                }

                if (userID == finderID) {
                    redirect = "/finder-claims";
                } else if (userID != claimantID) {
                    con.rollback();
                    response.sendError(403, "You are not part of this claim.");
                    return;
                }

                if (!"approved".equalsIgnoreCase(status) || disputed) {
                    con.rollback();
                    response.sendRedirect(ctx + redirect + "?handover=invalid");
                    return;
                }

                String update = userID == claimantID
                    ? "UPDATE Claims SET ClaimantConfirmed=1 WHERE ClaimID=? AND ClaimStatus='approved' AND IsDisputed=0"
                    : "UPDATE Claims SET FinderConfirmed=1 WHERE ClaimID=? AND ClaimStatus='approved' AND IsDisputed=0";

                try (PreparedStatement ps = con.prepareStatement(update)) {
                    ps.setInt(1, claimID);
                    if (ps.executeUpdate() != 1) {
                        con.rollback();
                        response.sendRedirect(ctx + redirect + "?handover=invalid");
                        return;
                    }
                }

                if (userID == claimantID) claimantConfirmed = true;
                if (userID == finderID) finderConfirmed = true;

                if (claimantConfirmed && finderConfirmed) {
                    String awaiting =
                        "UPDATE Claims SET ClaimStatus='awaiting_admin'," +
                        "HandoverCompletedAt=COALESCE(HandoverCompletedAt,SYSDATETIME()) " +
                        "WHERE ClaimID=? AND ClaimantConfirmed=1 " +
                        "AND FinderConfirmed=1 AND ClaimStatus='approved'";

                    try (PreparedStatement ps = con.prepareStatement(awaiting)) {
                        ps.setInt(1, claimID);
                        ps.executeUpdate();
                    }
                }

                con.commit();

            } catch (Exception e) {
                con.rollback();
                throw e;
            } finally {
                con.setAutoCommit(true);
            }

        } catch (Exception e) {
            throw new ServletException("Unable to confirm handover.", e);
        }

        response.sendRedirect(ctx + redirect + "?handover=success");
    }
}
