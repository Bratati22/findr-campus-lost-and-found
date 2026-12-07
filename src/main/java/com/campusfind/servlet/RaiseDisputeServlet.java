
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

@WebServlet("/raise-dispute")
public class RaiseDisputeServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userID") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int userID = (Integer) session.getAttribute("userID");

        String claimIDText = request.getParameter("claimID");

        try {
            int claimID = Integer.parseInt(claimIDText);

            try (Connection con = DBConnection.getConnection()) {

                String checkSql =
                    "SELECT ClaimStatus, IsDisputed FROM Claims " +
                    "WHERE ClaimID = ? AND ClaimantID = ?";

                try (PreparedStatement checkPs =
                         con.prepareStatement(checkSql)) {

                    checkPs.setInt(1, claimID);
                    checkPs.setInt(2, userID);

                    try (ResultSet rs = checkPs.executeQuery()) {

                        if (!rs.next()) {
                            response.sendRedirect(
                                request.getContextPath() +
                                "/my-claims?dispute=notfound");
                            return;
                        }

                        String status = rs.getString("ClaimStatus");
                        boolean alreadyDisputed =
                            rs.getBoolean("IsDisputed");

                        if (!"rejected".equalsIgnoreCase(status)) {
                            response.sendRedirect(
                                request.getContextPath() +
                                "/my-claims?dispute=invalid");
                            return;
                        }

                        if (alreadyDisputed) {
                            response.sendRedirect(
                                request.getContextPath() +
                                "/my-claims?dispute=already");
                            return;
                        }
                    }
                }

                String updateSql =
                    "UPDATE Claims SET IsDisputed = 1 " +
                    "WHERE ClaimID = ? AND ClaimantID = ? " +
                    "AND LOWER(ClaimStatus) = 'rejected' " +
                    "AND IsDisputed = 0";

                try (PreparedStatement updatePs =
                         con.prepareStatement(updateSql)) {

                    updatePs.setInt(1, claimID);
                    updatePs.setInt(2, userID);

                    int updated = updatePs.executeUpdate();

                    if (updated == 1) {
                        response.sendRedirect(
                            request.getContextPath() +
                            "/my-claims?dispute=success");
                    } else {
                        response.sendRedirect(
                            request.getContextPath() +
                            "/my-claims?dispute=already");
                    }
                }
            }

        } catch (NumberFormatException e) {
            response.sendRedirect(
                request.getContextPath() + "/my-claims?dispute=invalid");
        } catch (Exception e) {
            throw new ServletException("Unable to raise dispute.", e);
        }
    }
}
