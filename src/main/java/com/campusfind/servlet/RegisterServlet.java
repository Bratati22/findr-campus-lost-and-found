
package com.campusfind.servlet;

import com.campusfind.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

import org.mindrot.jbcrypt.BCrypt;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");

        if (fullName == null || email == null ||
            phone == null || password == null ||
            fullName.isBlank() || email.isBlank() ||
            phone.isBlank() || password.isBlank()) {

            request.setAttribute(
                "errorMessage",
                "Please fill in all required fields."
            );

            request.getRequestDispatcher("/register.jsp")
                   .forward(request, response);
            return;
        }

        fullName = fullName.trim();
        email = email.trim();
        phone = phone.trim();

        if (fullName.length() > 100 ||
            email.length() > 150 ||
            phone.length() > 15 ||
            password.length() > 72) {

            request.setAttribute(
                "errorMessage",
                "Please check your input lengths. Password must not exceed 72 characters."
            );

            request.getRequestDispatcher("/register.jsp")
                   .forward(request, response);
            return;
        }

        // Public registration always creates a student account.
        // Never accept the role from a form or request parameter.
        String sql =
            "INSERT INTO dbo.Users " +
            "(FullName, Email, Phone, PasswordHash, Role) " +
            "VALUES (?, ?, ?, ?, 'student')";

        try {
            String hashedPassword =
                BCrypt.hashpw(password, BCrypt.gensalt());

            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setString(1, fullName);
                ps.setString(2, email);
                ps.setString(3, phone);
                ps.setString(4, hashedPassword);

                int rows = ps.executeUpdate();

                if (rows == 1) {
                    response.sendRedirect(
                        request.getContextPath() +
                        "/login.jsp?registered=success"
                    );
                    return;
                }
            }

            request.setAttribute(
                "errorMessage",
                "Registration could not be completed. Please try again."
            );

        } catch (SQLException e) {
            e.printStackTrace();

            // SQL Server duplicate key errors.
            if (e.getErrorCode() == 2601 ||
                e.getErrorCode() == 2627) {

                request.setAttribute(
                    "errorMessage",
                    "This email address is already registered."
                );
            } else {
                request.setAttribute(
                    "errorMessage",
                    "A database error occurred during registration. Please try again."
                );
            }

        } catch (Exception e) {
            e.printStackTrace();

            request.setAttribute(
                "errorMessage",
                "Registration failed due to a server error. Please try again."
            );
        }

        request.getRequestDispatcher("/register.jsp")
               .forward(request, response);
    }
}
