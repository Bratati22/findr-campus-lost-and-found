
package com.campusfind.servlet;

import com.campusfind.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,HttpServletResponse response)
            throws ServletException,IOException {

        HttpSession session=request.getSession(false);
        if(session==null || session.getAttribute("userID")==null) {
            response.sendRedirect(request.getContextPath()+"/login.jsp");
            return;
        }

        String countSql =
            "SELECT COUNT(*) AS TotalItems," +
            "SUM(CASE WHEN ItemType='lost' THEN 1 ELSE 0 END) AS LostItems," +
            "SUM(CASE WHEN ItemType='found' THEN 1 ELSE 0 END) AS FoundItems " +
            "FROM Items WHERE LOWER(ISNULL(Status,''))='active'";

        String recentSql =
            "SELECT TOP 5 ItemName,ItemType,Location,ItemDate,Status " +
            "FROM Items WHERE LOWER(ISNULL(Status,''))='active' " +
            "ORDER BY CreatedAt DESC";

        try(Connection con=DBConnection.getConnection()) {

            try(PreparedStatement ps=con.prepareStatement(countSql);
                ResultSet rs=ps.executeQuery()) {
                if(rs.next()) {
                    request.setAttribute("totalItems",rs.getInt("TotalItems"));
                    request.setAttribute("lostItems",rs.getInt("LostItems"));
                    request.setAttribute("foundItems",rs.getInt("FoundItems"));
                }
            }

            List<Map<String,Object>> recent=new ArrayList<>();

            try(PreparedStatement ps=con.prepareStatement(recentSql);
                ResultSet rs=ps.executeQuery()) {
                while(rs.next()) {
                    Map<String,Object> item=new HashMap<>();
                    item.put("itemName",rs.getString("ItemName"));
                    item.put("itemType",rs.getString("ItemType"));
                    item.put("location",rs.getString("Location"));
                    item.put("itemDate",rs.getDate("ItemDate"));
                    item.put("status",rs.getString("Status"));
                    recent.add(item);
                }
            }

            request.setAttribute("recentItems",recent);
            request.getRequestDispatcher("/dashboard.jsp").forward(request,response);

        } catch(Exception e) {
            throw new ServletException("Unable to load dashboard.",e);
        }
    }
}
