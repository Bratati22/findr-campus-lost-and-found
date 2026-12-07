
package com.campusfind.servlet;

import com.campusfind.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/items")
public class ItemsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,HttpServletResponse response)
            throws ServletException,IOException {

        List<Map<String,Object>> items=new ArrayList<>();

        String sql =
            "SELECT i.ItemID,i.UserID,i.ItemName,i.ItemType,i.Description," +
            "i.Location,i.ItemDate,i.ContactNumber,i.Status,c.CategoryName," +
            "u.FullName,(SELECT TOP 1 ImagePath FROM ItemImages " +
            "WHERE ItemID=i.ItemID ORDER BY ImageID) AS ImagePath " +
            "FROM Items i JOIN Categories c ON i.CategoryID=c.CategoryID " +
            "JOIN Users u ON i.UserID=u.UserID " +
            "WHERE LOWER(ISNULL(i.Status,''))='active' " +
            "ORDER BY i.CreatedAt DESC";

        try(Connection con=DBConnection.getConnection();
            PreparedStatement ps=con.prepareStatement(sql);
            ResultSet rs=ps.executeQuery()) {

            while(rs.next()) {
                Map<String,Object> item=new HashMap<>();
                item.put("itemID",rs.getInt("ItemID"));
                item.put("userID",rs.getInt("UserID"));
                item.put("itemName",rs.getString("ItemName"));
                item.put("itemType",rs.getString("ItemType"));
                item.put("description",rs.getString("Description"));
                item.put("location",rs.getString("Location"));
                item.put("itemDate",rs.getDate("ItemDate"));
                item.put("contactNumber",rs.getString("ContactNumber"));
                item.put("status",rs.getString("Status"));
                item.put("category",rs.getString("CategoryName"));
                item.put("reportedBy",rs.getString("FullName"));
                item.put("imagePath",rs.getString("ImagePath"));
                items.add(item);
            }

            request.setAttribute("items",items);
            request.getRequestDispatcher("/items.jsp").forward(request,response);

        } catch(Exception e) {
            throw new ServletException("Unable to load active items.",e);
        }
    }
}
