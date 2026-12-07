
package com.campusfind.servlet;

import com.campusfind.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/admin-claims")
public class AdminClaimsServlet extends HttpServlet {

    private boolean isAdmin(HttpServletRequest request) {
        HttpSession s = request.getSession(false);
        return s != null && s.getAttribute("userID") != null &&
            "admin".equalsIgnoreCase(String.valueOf(s.getAttribute("role")));
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdmin(request)) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        List<Map<String,Object>> claims = new ArrayList<>();

        String sql =
            "SELECT c.ClaimID,c.ItemID,c.ClaimantID,c.ClaimMessage," +
            "c.ClaimStatus,c.CreatedAt,c.IsDisputed,c.AdminDecision,c.AdminNotes," +
            "c.ClaimantConfirmed,c.FinderConfirmed,c.HandoverCompletedAt," +
            "i.ItemName,i.ItemType,i.Status AS ItemStatus," +
            "claimant.FullName AS ClaimantName,finder.FullName AS FinderName " +
            "FROM Claims c JOIN Items i ON c.ItemID=i.ItemID " +
            "JOIN Users claimant ON c.ClaimantID=claimant.UserID " +
            "JOIN Users finder ON i.UserID=finder.UserID " +
            "ORDER BY c.CreatedAt DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String,Object> c = new HashMap<>();
                c.put("claimID",rs.getInt("ClaimID"));
                c.put("itemID",rs.getInt("ItemID"));
                c.put("claimMessage",rs.getString("ClaimMessage"));
                c.put("claimStatus",rs.getString("ClaimStatus"));
                c.put("createdAt",rs.getTimestamp("CreatedAt"));
                c.put("isDisputed",rs.getBoolean("IsDisputed"));
                c.put("adminDecision",rs.getString("AdminDecision"));
                c.put("adminNotes",rs.getString("AdminNotes"));
                c.put("claimantConfirmed",rs.getBoolean("ClaimantConfirmed"));
                c.put("finderConfirmed",rs.getBoolean("FinderConfirmed"));
                c.put("handoverCompletedAt",rs.getTimestamp("HandoverCompletedAt"));
                c.put("itemName",rs.getString("ItemName"));
                c.put("itemType",rs.getString("ItemType"));
                c.put("itemStatus",rs.getString("ItemStatus"));
                c.put("claimantName",rs.getString("ClaimantName"));
                c.put("finderName",rs.getString("FinderName"));
                claims.add(c);
            }

            request.setAttribute("claims",claims);
            request.getRequestDispatcher("/admin-claims.jsp").forward(request,response);

        } catch (Exception e) {
            throw new ServletException("Unable to load claims.",e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdmin(request)) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String idText = request.getParameter("claimID");
        if (idText == null || !idText.matches("\\d+")) {
            response.sendError(400,"Invalid claim ID.");
            return;
        }

        int claimID = Integer.parseInt(idText);
        Object admin = request.getSession(false).getAttribute("userID");
        int adminID = ((Number)admin).intValue();

        String result = "notready";

        try (Connection con = DBConnection.getConnection()) {
            con.setAutoCommit(false);

            try {
                int itemID = -1;

                String lock =
                    "SELECT c.ItemID FROM Claims c WITH (UPDLOCK,HOLDLOCK) " +
                    "JOIN Items i WITH (UPDLOCK,HOLDLOCK) ON c.ItemID=i.ItemID " +
                    "WHERE c.ClaimID=? AND c.ClaimStatus='awaiting_admin' " +
                    "AND c.IsDisputed=0 AND c.ClaimantConfirmed=1 " +
                    "AND c.FinderConfirmed=1 AND i.Status='active'";

                try (PreparedStatement ps=con.prepareStatement(lock)) {
                    ps.setInt(1,claimID);
                    try (ResultSet rs=ps.executeQuery()) {
                        if (rs.next()) itemID=rs.getInt("ItemID");
                    }
                }

                if (itemID != -1) {
                    String closeClaim =
                        "UPDATE Claims SET ClaimStatus='completed'," +
                        "AdminDecision='completed',ReviewedByAdminID=?," +
                        "AdminReviewedAt=SYSDATETIME() " +
                        "WHERE ClaimID=? AND ClaimStatus='awaiting_admin' " +
                        "AND IsDisputed=0 AND ClaimantConfirmed=1 AND FinderConfirmed=1";

                    try (PreparedStatement ps=con.prepareStatement(closeClaim)) {
                        ps.setInt(1,adminID);
                        ps.setInt(2,claimID);

                        if (ps.executeUpdate()==1) {
                            String closeItem =
                                "UPDATE Items SET Status='closed' " +
                                "WHERE ItemID=? AND Status='active'";

                            try (PreparedStatement ps2=con.prepareStatement(closeItem)) {
                                ps2.setInt(1,itemID);
                                if (ps2.executeUpdate()==1) {
                                    con.commit();
                                    result="success";
                                } else {
                                    con.rollback();
                                    result="notready";
                                }
                            }
                        } else {
                            con.rollback();
                        }
                    }
                } else {
                    con.rollback();
                }

            } catch (Exception e) {
                con.rollback();
                throw e;
            } finally {
                con.setAutoCommit(true);
            }

        } catch (Exception e) {
            throw new ServletException("Unable to close claim.",e);
        }

        response.sendRedirect(request.getContextPath() +
            "/admin-claims?closure=" + result);
    }
}
