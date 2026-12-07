
package com.campusfind.servlet;

import com.campusfind.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/my-reports")
public class MyReportsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,HttpServletResponse response)
            throws ServletException,IOException {

        HttpSession session=request.getSession(false);
        if(session==null || session.getAttribute("userID")==null) {
            response.sendRedirect(request.getContextPath()+"/login.jsp");
            return;
        }

        int userID=((Number)session.getAttribute("userID")).intValue();
        List<Map<String,Object>> reports=new ArrayList<>();

        String sql =
            "SELECT i.ItemID,i.ItemName,i.ItemType,i.Description,i.Location," +
            "i.ItemDate,i.Status,c.CategoryName," +
            "(SELECT TOP 1 ImagePath FROM ItemImages " +
            "WHERE ItemID=i.ItemID ORDER BY ImageID) AS ImagePath " +
            "FROM Items i JOIN Categories c ON i.CategoryID=c.CategoryID " +
            "WHERE i.UserID=? AND LOWER(ISNULL(i.Status,''))='active' " +
            "ORDER BY i.CreatedAt DESC";

        try(Connection con=DBConnection.getConnection();
            PreparedStatement ps=con.prepareStatement(sql)) {

            ps.setInt(1,userID);

            try(ResultSet rs=ps.executeQuery()) {
                while(rs.next()) {
                    Map<String,Object> r=new HashMap<>();
                    r.put("itemID",rs.getInt("ItemID"));
                    r.put("itemName",rs.getString("ItemName"));
                    r.put("itemType",rs.getString("ItemType"));
                    r.put("description",rs.getString("Description"));
                    r.put("location",rs.getString("Location"));
                    r.put("itemDate",rs.getDate("ItemDate"));
                    r.put("status",rs.getString("Status"));
                    r.put("category",rs.getString("CategoryName"));
                    r.put("imagePath",rs.getString("ImagePath"));
                    reports.add(r);
                }
            }

            request.setAttribute("reports",reports);
            request.getRequestDispatcher("/my-reports.jsp").forward(request,response);

        } catch(Exception e) {
            throw new ServletException("Unable to load your reports.",e);
        }
    }
}
