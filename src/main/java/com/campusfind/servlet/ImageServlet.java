
package com.campusfind.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;

@WebServlet("/uploads/*")
public class ImageServlet extends HttpServlet {

    private static final Path UPLOAD_DIRECTORY =
        Paths.get("D:/CampusFindUploads");

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        String fileName = request.getPathInfo();

        if (fileName == null || fileName.length() <= 1) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        fileName = fileName.substring(1);

        // Only allow simple image filenames
        if (!fileName.matches("[a-fA-F0-9-]+\\.(jpg|png|webp)")) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        Path image = UPLOAD_DIRECTORY.resolve(fileName).normalize();

        if (!Files.exists(image) || !Files.isRegularFile(image)) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String contentType = Files.probeContentType(image);

        if (contentType == null ||
            !(contentType.equals("image/jpeg") ||
              contentType.equals("image/png") ||
              contentType.equals("image/webp"))) {
            response.sendError(HttpServletResponse.SC_UNSUPPORTED_MEDIA_TYPE);
            return;
        }

        response.setContentType(contentType);
        response.setContentLengthLong(Files.size(image));
        response.setHeader("Cache-Control", "public, max-age=86400");

        try (var input = Files.newInputStream(image);
             var output = response.getOutputStream()) {
            input.transferTo(output);
        }
    }
}
