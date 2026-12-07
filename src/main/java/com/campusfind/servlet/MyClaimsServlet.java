
package com.campusfind.servlet;

import com.campusfind.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/my-claims")
public class MyClaimsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userID") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int userID = (Integer) session.getAttribute("userID");
        List<Map<String, Object>> claims = new ArrayList<>();

        String sql =
            "SELECT c.ClaimID, c.ItemID, c.ClaimMessage, c.ClaimStatus, " +
            "c.IsDisputed, c.CreatedAt, c.ClaimantConfirmed, " +
            "c.FinderConfirmed, c.HandoverCompletedAt, " +
            "i.ItemName, i.ItemType, i.Location, i.ItemDate " +
            "FROM Claims c " +
            "JOIN Items i ON c.ItemID = i.ItemID " +
            "WHERE c.ClaimantID = ? " +
            "ORDER BY c.CreatedAt DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userID);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> claim = new HashMap<>();

                    claim.put("claimID", rs.getInt("ClaimID"));
                    claim.put("itemID", rs.getInt("ItemID"));
                    claim.put("claimMessage", rs.getString("ClaimMessage"));
                    claim.put("claimStatus", rs.getString("ClaimStatus"));
                    claim.put("isDisputed", rs.getBoolean("IsDisputed"));
                    claim.put("createdAt", rs.getTimestamp("CreatedAt"));

                    claim.put("claimantConfirmed",
                            rs.getBoolean("ClaimantConfirmed"));
                    claim.put("finderConfirmed",
                            rs.getBoolean("FinderConfirmed"));
                    claim.put("handoverCompletedAt",
                            rs.getTimestamp("HandoverCompletedAt"));

                    claim.put("itemName", rs.getString("ItemName"));
                    claim.put("itemType", rs.getString("ItemType"));
                    claim.put("location", rs.getString("Location"));
                    claim.put("itemDate", rs.getDate("ItemDate"));

                    claims.add(claim);
                }
            }

        } catch (Exception e) {
            throw new ServletException("Unable to load your claims.", e);
        }

        request.setAttribute("claims", claims);
        request.getRequestDispatcher("/my-claims.jsp")
               .forward(request, response);
    }
}
