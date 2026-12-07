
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
import java.util.*;

@WebServlet("/item-details")
public class ItemDetailsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userID") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String itemId = request.getParameter("id");

        if (itemId == null || !itemId.matches("\\d+")) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid item ID.");
            return;
        }

        String itemSql =
                "SELECT i.ItemID, i.UserID, i.ItemName, i.ItemType, "
                + "i.Description, i.Location, i.ItemDate, "
                + "i.ContactNumber, i.Status, c.CategoryName, "
                + "u.FullName, "
                + "(SELECT TOP 1 ImagePath FROM ItemImages "
                + "WHERE ItemID = i.ItemID ORDER BY ImageID) AS ImagePath "
                + "FROM Items i "
                + "JOIN Categories c ON i.CategoryID = c.CategoryID "
                + "JOIN Users u ON i.UserID = u.UserID "
                + "WHERE i.ItemID = ? "
                + "AND LOWER(ISNULL(i.Status, '')) = 'active'";

        String matchSql =
                "SELECT i.ItemID, i.ItemName, i.ItemType, "
                + "i.Description, i.Location, c.CategoryName, "
                + "u.FullName, "
                + "(SELECT TOP 1 ImagePath FROM ItemImages "
                + "WHERE ItemID = i.ItemID ORDER BY ImageID) AS ImagePath "
                + "FROM Items i "
                + "JOIN Categories c ON i.CategoryID = c.CategoryID "
                + "JOIN Users u ON i.UserID = u.UserID "
                + "WHERE i.ItemID <> ? "
                + "AND LOWER(i.ItemType) = ? "
                + "AND LOWER(i.Status) = 'active'";

        try (Connection con = DBConnection.getConnection()) {

            Map<String, Object> item = new HashMap<>();

            try (PreparedStatement ps = con.prepareStatement(itemSql)) {

                ps.setInt(1, Integer.parseInt(itemId));

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        response.sendError(HttpServletResponse.SC_NOT_FOUND,
                                "Item not found.");
                        return;
                    }

                    item.put("itemID", rs.getInt("ItemID"));
                    item.put("userID", rs.getInt("UserID"));
                    item.put("itemName", rs.getString("ItemName"));
                    item.put("itemType", rs.getString("ItemType"));
                    item.put("description", rs.getString("Description"));
                    item.put("location", rs.getString("Location"));
                    item.put("itemDate", rs.getDate("ItemDate"));
                    item.put("contactNumber", rs.getString("ContactNumber"));
                    item.put("status", rs.getString("Status"));
                    item.put("category", rs.getString("CategoryName"));
                    item.put("reportedBy", rs.getString("FullName"));
                    item.put("imagePath", rs.getString("ImagePath"));
                }
            }

            List<Map<String, Object>> matches = new ArrayList<>();

            String currentType = safe(item.get("itemType"));
            String oppositeType;

            if (currentType.equalsIgnoreCase("lost")) {
                oppositeType = "found";
            } else if (currentType.equalsIgnoreCase("found")) {
                oppositeType = "lost";
            } else {
                oppositeType = "";
            }

            // Generate suggestions only for active lost/found reports.
            if (!oppositeType.isEmpty()
                    && "active".equalsIgnoreCase(safe(item.get("status")))) {

                try (PreparedStatement ps = con.prepareStatement(matchSql)) {

                    ps.setInt(1, Integer.parseInt(itemId));
                    ps.setString(2, oppositeType);

                    try (ResultSet rs = ps.executeQuery()) {

                        while (rs.next()) {

                            Map<String, Object> candidate = new HashMap<>();

                            candidate.put("itemID", rs.getInt("ItemID"));
                            candidate.put("itemName", rs.getString("ItemName"));
                            candidate.put("itemType", rs.getString("ItemType"));
                            candidate.put("description", rs.getString("Description"));
                            candidate.put("location", rs.getString("Location"));
                            candidate.put("category", rs.getString("CategoryName"));
                            candidate.put("reportedBy", rs.getString("FullName"));
                            candidate.put("imagePath", rs.getString("ImagePath"));

                            int score = calculateMatchScore(item, candidate);

                            if (score >= 30) {
                                candidate.put("matchScore", score);
                                matches.add(candidate);
                            }
                        }
                    }
                }
            }

            // Highest matching scores appear first.
            matches.sort((a, b) ->
                    Integer.compare(
                            (Integer) b.get("matchScore"),
                            (Integer) a.get("matchScore")
                    )
            );

            // Display no more than five suggestions.
            if (matches.size() > 5) {
                matches = new ArrayList<>(matches.subList(0, 5));
            }

            request.setAttribute("item", item);
            request.setAttribute("potentialMatches", matches);

            request.getRequestDispatcher("/item-details.jsp")
                    .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to load item details and potential matches."
            );
        }
    }

    private int calculateMatchScore(
            Map<String, Object> item,
            Map<String, Object> candidate) {

        String itemText = safe(item.get("itemName")) + " "
                + safe(item.get("description"));

        String candidateText = safe(candidate.get("itemName")) + " "
                + safe(candidate.get("description"));

        double descriptionScore =
                calculateTextSimilarity(itemText, candidateText);

        String itemCategory = safe(item.get("category"));
        String candidateCategory = safe(candidate.get("category"));

        double categoryScore =
                itemCategory.equalsIgnoreCase(candidateCategory) ? 1.0 : 0.0;

        double locationScore = calculateLocationSimilarity(
                safe(item.get("location")),
                safe(candidate.get("location"))
        );

        double totalScore =
                (descriptionScore * 50)
                + (categoryScore * 30)
                + (locationScore * 20);

        return (int) Math.round(totalScore);
    }

    private double calculateTextSimilarity(String text1, String text2) {

        Set<String> words1 = getWords(text1);
        Set<String> words2 = getWords(text2);

        if (words1.isEmpty() || words2.isEmpty()) {
            return 0.0;
        }

        Set<String> common = new HashSet<>(words1);
        common.retainAll(words2);

        Set<String> all = new HashSet<>(words1);
        all.addAll(words2);

        return (double) common.size() / all.size();
    }

    private Set<String> getWords(String text) {

        Set<String> words = new HashSet<>();

        String[] parts = text.toLowerCase(Locale.ROOT)
                .replaceAll("[^a-z0-9\\s]", " ")
                .split("\\s+");

        Set<String> ignoredWords = Set.of(
                "the", "a", "an", "and", "or", "is", "was",
                "with", "my", "in", "on", "at", "of", "to",
                "for", "it", "this", "that"
        );

        for (String word : parts) {
            if (word.length() > 1 && !ignoredWords.contains(word)) {
                words.add(word);
            }
        }

        return words;
    }

    private double calculateLocationSimilarity(
            String location1, String location2) {

        String loc1 = location1.toLowerCase(Locale.ROOT).trim();
        String loc2 = location2.toLowerCase(Locale.ROOT).trim();

        if (loc1.isEmpty() || loc2.isEmpty()) {
            return 0.0;
        }

        if (loc1.equals(loc2)) {
            return 1.0;
        }

        if (loc1.contains(loc2) || loc2.contains(loc1)) {
            return 0.7;
        }

        Set<String> words1 = getWords(loc1);
        Set<String> words2 = getWords(loc2);

        if (words1.isEmpty() || words2.isEmpty()) {
            return 0.0;
        }

        Set<String> common = new HashSet<>(words1);
        common.retainAll(words2);

        Set<String> all = new HashSet<>(words1);
        all.addAll(words2);

        return 0.5 * ((double) common.size() / all.size());
    }

    private String safe(Object value) {
        return value == null ? "" : value.toString();
    }
}
