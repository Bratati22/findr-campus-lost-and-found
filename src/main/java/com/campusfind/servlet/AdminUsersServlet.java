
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

@WebServlet("/admin-users")
public class AdminUsersServlet extends HttpServlet {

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

        List<Map<String, Object>> users = new ArrayList<>();
        String search = request.getParameter("search");

        String sql =
            "SELECT UserID, FullName, Email, Phone, Role, CreatedAt " +
            "FROM Users " +
            "WHERE (? IS NULL OR FullName LIKE ? OR Email LIKE ?) " +
            "ORDER BY CreatedAt DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            if (search == null || search.trim().isEmpty()) {
                ps.setNull(1, java.sql.Types.VARCHAR);
                ps.setNull(2, java.sql.Types.VARCHAR);
                ps.setNull(3, java.sql.Types.VARCHAR);
            } else {
                String keyword = "%" + search.trim() + "%";
                ps.setString(1, search.trim());
                ps.setString(2, keyword);
                ps.setString(3, keyword);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> user = new HashMap<>();

                    user.put("userID", rs.getInt("UserID"));
                    user.put("fullName", rs.getString("FullName"));
                    user.put("email", rs.getString("Email"));
                    user.put("phone", rs.getString("Phone"));
                    user.put("role", rs.getString("Role"));
                    user.put("createdAt", rs.getTimestamp("CreatedAt"));

                    users.add(user);
                }
            }

            request.setAttribute("users", users);
            request.setAttribute("search", search == null ? "" : search);

            request.getRequestDispatcher("/admin-users.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(
                HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                "Unable to load users.");
        }
    }
}
