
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

@WebServlet("/admin-items")
public class AdminItemsServlet extends HttpServlet {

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

        List<Map<String, Object>> reports = new ArrayList<>();

        String sql =
            "SELECT i.ItemID, i.ItemName, i.ItemType, " +
            "c.CategoryName, i.Description, i.Location, i.ItemDate, " +
            "i.ContactNumber, i.Status, u.FullName, " +
            "(SELECT TOP 1 ImagePath FROM ItemImages im " +
            " WHERE im.ItemID = i.ItemID ORDER BY im.ImageID) AS ImagePath " +
            "FROM Items i " +
            "LEFT JOIN Categories c ON i.CategoryID = c.CategoryID " +
            "LEFT JOIN Users u ON i.UserID = u.UserID " +
            "ORDER BY i.CreatedAt DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String, Object> item = new HashMap<>();

                item.put("itemID", rs.getInt("ItemID"));
                item.put("itemName", rs.getString("ItemName"));
                item.put("itemType", rs.getString("ItemType"));
                item.put("category", rs.getString("CategoryName"));
                item.put("description", rs.getString("Description"));
                item.put("location", rs.getString("Location"));
                item.put("itemDate", rs.getDate("ItemDate"));
                item.put("contactNumber", rs.getString("ContactNumber"));
                item.put("status", rs.getString("Status"));
                item.put("reportedBy", rs.getString("FullName"));
                item.put("imagePath", rs.getString("ImagePath"));

                reports.add(item);
            }

            request.setAttribute("reports", reports);
            request.getRequestDispatcher("/admin-items.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(
                HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                "Unable to load reports.");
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

        String itemIdText = request.getParameter("itemId");
        String status = request.getParameter("status");

        if (itemIdText == null ||
            !itemIdText.matches("\\d+") ||
            !("active".equalsIgnoreCase(status) ||
              "closed".equalsIgnoreCase(status))) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid report update.");
            return;
        }

        String sql = "UPDATE Items SET Status = ? WHERE ItemID = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, status.toLowerCase());
            ps.setInt(2, Integer.parseInt(itemIdText));
            ps.executeUpdate();

            response.sendRedirect(
                request.getContextPath() + "/admin-items?updated=success");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(
                HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                "Unable to update report.");
        }
    }
}
