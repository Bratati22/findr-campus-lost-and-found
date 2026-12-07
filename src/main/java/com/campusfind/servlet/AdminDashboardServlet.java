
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

@WebServlet("/admin-dashboard")
public class AdminDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userID") == null ||
            !"admin".equalsIgnoreCase(
                String.valueOf(session.getAttribute("role")))) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp");
            return;
        }

        String sql =
            "SELECT " +
            "(SELECT COUNT(*) FROM Users WHERE Role = 'student') AS totalStudents, " +
            "(SELECT COUNT(*) FROM Users WHERE Role = 'admin') AS totalAdmins, " +
            "(SELECT COUNT(*) FROM Items WHERE LOWER(ISNULL(Status, '')) = 'active') AS totalItems, " +
            "(SELECT COUNT(*) FROM Claims) AS totalClaims, " +
            "(SELECT COUNT(*) FROM Claims WHERE IsDisputed = 1) AS disputedClaims";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                request.setAttribute("totalStudents", rs.getInt("totalStudents"));
                request.setAttribute("totalAdmins", rs.getInt("totalAdmins"));
                request.setAttribute("totalItems", rs.getInt("totalItems"));
                request.setAttribute("totalClaims", rs.getInt("totalClaims"));
                request.setAttribute("disputedClaims",
                                     rs.getInt("disputedClaims"));
            }

            request.getRequestDispatcher("/admin-dashboard.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(
                HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                "Unable to load admin dashboard.");
        }
    }
}
