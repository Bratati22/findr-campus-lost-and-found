
package com.campusfind.servlet;

import com.campusfind.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import org.mindrot.jbcrypt.BCrypt;

import java.io.IOException;
import java.nio.file.*;
import java.sql.*;
import java.util.UUID;

@WebServlet("/report")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 5 * 1024 * 1024,
    maxRequestSize = 6 * 1024 * 1024
)
public class ReportServlet extends HttpServlet {

    private static final Path UPLOAD_DIRECTORY =
        Paths.get("D:/CampusFindUploads");

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userID") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        if (!"student".equalsIgnoreCase(
                String.valueOf(session.getAttribute("role")))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        request.setCharacterEncoding("UTF-8");

        int userID = (Integer) session.getAttribute("userID");

        String itemName = request.getParameter("itemName");
        String itemType = request.getParameter("itemType");
        String description = request.getParameter("description");
        String location = request.getParameter("location");
        String itemDate = request.getParameter("itemDate");
        String contactNumber = request.getParameter("contactNumber");
        String categoryId = request.getParameter("categoryId");

        if (itemName == null || itemName.trim().isEmpty()
                || itemType == null
                || (!itemType.equals("lost") && !itemType.equals("found"))
                || description == null || description.trim().isEmpty()
                || location == null || location.trim().isEmpty()
                || itemDate == null || categoryId == null
                || !categoryId.matches("\\d+")) {

            response.sendError(400, "Please complete all required fields.");
            return;
        }

        String[] questions =
            request.getParameterValues("verificationQuestion");

        String[] answers =
            request.getParameterValues("verificationAnswer");

        if ("found".equals(itemType)) {

            if (questions == null || answers == null
                    || questions.length != answers.length
                    || questions.length < 2 || questions.length > 3) {

                response.sendError(400,
                    "Please provide 2 or 3 verification questions and answers.");
                return;
            }

            for (int i = 0; i < questions.length; i++) {
                if (questions[i] == null || questions[i].trim().isEmpty()
                        || answers[i] == null || answers[i].trim().isEmpty()) {

                    response.sendError(400,
                        "Every verification question needs an expected answer.");
                    return;
                }
            }
        }

        String imagePath = null;
        Path savedImage = null;

        try {
            Part imagePart = request.getPart("itemImage");

            if (imagePart != null && imagePart.getSize() > 0) {

                String contentType = imagePart.getContentType();
                String extension;

                if ("image/jpeg".equals(contentType)) {
                    extension = ".jpg";
                } else if ("image/png".equals(contentType)) {
                    extension = ".png";
                } else if ("image/webp".equals(contentType)) {
                    extension = ".webp";
                } else {
                    response.sendError(400,
                        "Only JPG, PNG and WEBP images are allowed.");
                    return;
                }

                Files.createDirectories(UPLOAD_DIRECTORY);

                String fileName = UUID.randomUUID() + extension;
                savedImage = UPLOAD_DIRECTORY.resolve(fileName);

                Files.copy(imagePart.getInputStream(), savedImage,
                           StandardCopyOption.REPLACE_EXISTING);

                imagePath = "uploads/" + fileName;
            }

            String itemSql =
                "INSERT INTO Items " +
                "(UserID, CategoryID, ItemName, ItemType, Description, " +
                "Location, ItemDate, ContactNumber, Status) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'active')";

            try (Connection con = DBConnection.getConnection()) {

                con.setAutoCommit(false);

                try {
                    int itemID;

                    try (PreparedStatement ps = con.prepareStatement(
                            itemSql, Statement.RETURN_GENERATED_KEYS)) {

                        ps.setInt(1, userID);
                        ps.setInt(2, Integer.parseInt(categoryId));
                        ps.setString(3, itemName.trim());
                        ps.setString(4, itemType);
                        ps.setString(5, description.trim());
                        ps.setString(6, location.trim());
                        ps.setDate(7, Date.valueOf(itemDate));
                        ps.setString(8, contactNumber);

                        ps.executeUpdate();

                        try (ResultSet keys = ps.getGeneratedKeys()) {
                            if (!keys.next()) {
                                throw new SQLException(
                                    "Unable to retrieve the new item ID.");
                            }
                            itemID = keys.getInt(1);
                        }
                    }

                    if (imagePath != null) {
                        String imageSql =
                            "INSERT INTO ItemImages (ItemID, ImagePath) " +
                            "VALUES (?, ?)";

                        try (PreparedStatement ps =
                                con.prepareStatement(imageSql)) {
                            ps.setInt(1, itemID);
                            ps.setString(2, imagePath);
                            ps.executeUpdate();
                        }
                    }

                    if ("found".equals(itemType)) {
                        String questionSql =
                            "INSERT INTO ItemVerificationQuestions " +
                            "(ItemID, QuestionText, AnswerHash, CreatedAt) " +
                            "VALUES (?, ?, ?, SYSDATETIME())";

                        try (PreparedStatement ps =
                                con.prepareStatement(questionSql)) {

                            for (int i = 0; i < questions.length; i++) {

                                String answerHash = BCrypt.hashpw(
                                    answers[i].trim(),
                                    BCrypt.gensalt(12)
                                );

                                ps.setInt(1, itemID);
                                ps.setString(2, questions[i].trim());
                                ps.setString(3, answerHash);
                                ps.addBatch();
                            }

                            ps.executeBatch();
                        }
                    }

                    con.commit();

                } catch (Exception e) {
                    con.rollback();
                    throw e;

                } finally {
                    con.setAutoCommit(true);
                }
            }

            response.sendRedirect(
                request.getContextPath() + "/items?report=success");

        } catch (Exception e) {
            if (savedImage != null) {
                try {
                    Files.deleteIfExists(savedImage);
                } catch (IOException ignored) {
                }
            }

            e.printStackTrace();

            response.sendError(
                HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                "Unable to submit the report. Check the form fields and database."
            );
        }
    }
}
