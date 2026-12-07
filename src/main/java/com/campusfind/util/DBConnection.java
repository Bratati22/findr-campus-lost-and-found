
package com.campusfind.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    private static final String URL =
        "jdbc:sqlserver://LAPTOP-OVFK4RBC:1433;" +
        "databaseName=CampusFind;" +
        "encrypt=true;" +
        "trustServerCertificate=true;" +
        "integratedSecurity=true;"
        ;

    public static Connection getConnection() throws SQLException {

        try {
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("SQL Server JDBC driver not found.", e);
        }

        return DriverManager.getConnection(URL);
    }
}
