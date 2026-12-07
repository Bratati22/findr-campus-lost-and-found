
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

import org.mindrot.jbcrypt.BCrypt;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        String sql = "SELECT UserID, FullName, Email, PasswordHash, Role "
                   + "FROM Users WHERE Email = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, email);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    String storedHash = rs.getString("PasswordHash");

                    if (BCrypt.checkpw(password, storedHash)) {

                        String role = rs.getString("Role");

                        HttpSession session = request.getSession();

                        session.setAttribute("userID", rs.getInt("UserID"));
                        session.setAttribute("fullName", rs.getString("FullName"));
                        session.setAttribute("email", rs.getString("Email"));
                        session.setAttribute("role", role);

                        // Redirect according to the logged-in user's role.
                        if ("admin".equalsIgnoreCase(role)) {
                            response.sendRedirect(
                                request.getContextPath() + "/admin-dashboard");
                        } else {
                            response.sendRedirect(
                                request.getContextPath() + "/dashboard");
                        }

                        return;
                    }
                }

                request.setAttribute(
                    "errorMessage",
                    "Invalid email or password."
                );

                request.getRequestDispatcher("/login.jsp")
                       .forward(request, response);
            }

        } catch (Exception e) {
            e.printStackTrace();

            request.setAttribute(
                "errorMessage",
                "Login failed due to a server error. Please try again."
            );

            request.getRequestDispatcher("/login.jsp")
                   .forward(request, response);
        }
    }
}
