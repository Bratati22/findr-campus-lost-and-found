
package com.campusfind.servlet;

import com.campusfind.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;

@WebServlet("/delete-report")
public class DeleteReportServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String context = request.getContextPath();

        // Check login
        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userID") == null) {
            response.sendRedirect(context + "/login.jsp");
            return;
        }

        int userID = ((Number) session.getAttribute("userID")).intValue();

        // Validate item ID
        int itemID;

        try {
            itemID = Integer.parseInt(request.getParameter("itemID"));
        } catch (Exception e) {
            response.sendRedirect(context + "/my-reports?delete=invalid");
            return;
        }

        Connection con = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            // Check that this report belongs to the logged-in student
            String ownerSql =
                "SELECT ItemID FROM Items WHERE ItemID = ? AND UserID = ?";

            try (PreparedStatement ps = con.prepareStatement(ownerSql)) {
                ps.setInt(1, itemID);
                ps.setInt(2, userID);

                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        con.rollback();
                        response.sendRedirect(
                            context + "/my-reports?delete=unauthorized");
                        return;
                    }
                }
            }

            // Preserve claim history: don't remove reports with claims
            String claimSql =
                "SELECT COUNT(*) FROM Claims WHERE ItemID = ?";

            try (PreparedStatement ps = con.prepareStatement(claimSql)) {
                ps.setInt(1, itemID);

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        con.rollback();
                        response.sendRedirect(
                            context + "/my-reports?delete=hasclaims");
                        return;
                    }
                }
            }

            // Soft-delete the report
            String updateSql =
                "UPDATE Items SET Status = 'deleted' "
                + "WHERE ItemID = ? AND UserID = ? "
                + "AND (Status IS NULL OR LOWER(Status) <> 'deleted')";

            int updated;

            try (PreparedStatement ps = con.prepareStatement(updateSql)) {
                ps.setInt(1, itemID);
                ps.setInt(2, userID);
                updated = ps.executeUpdate();
            }

            if (updated == 1) {
                con.commit();

                response.sendRedirect(
                    context + "/my-reports?delete=success");
            } else {
                con.rollback();

                response.sendRedirect(
                    context + "/my-reports?delete=notfound");
            }

        } catch (Exception e) {

            if (con != null) {
                try {
                    con.rollback();
                } catch (SQLException rollbackError) {
                    rollbackError.printStackTrace();
                }
            }

            e.printStackTrace();

            response.sendRedirect(
                context + "/my-reports?delete=error");

        } finally {

            if (con != null) {
                try {
                    con.setAutoCommit(true);
                    con.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }
}
