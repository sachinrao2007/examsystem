<%@ page import="com.exam.db.DBConnection" %>
<%@ page import="java.sql.*" %>
<%
    try {
        Connection conn = DBConnection.getConnection();
        out.println(" DATABASE CONNECTED SUCCESSFULLY!");
        conn.close();
    } catch (Exception e) {
        out.println(" DATABASE CONNECTION ERROR: " + e.getMessage());
        e.printStackTrace();
    }
%>
