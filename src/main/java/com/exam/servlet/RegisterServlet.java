package com.exam.servlet;

import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import com.exam.db.*;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        
        String username = request.getParameter("username");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String fullName = request.getParameter("fullName");
        
        // Validation
        if (username == null || username.trim().isEmpty() || 
            email == null || email.trim().isEmpty() ||
            password == null || password.trim().isEmpty() ||
            fullName == null || fullName.trim().isEmpty()) {
            response.sendRedirect("jsp/register.jsp?error=All fields are required");
            return;
        }
        
        if (!password.equals(confirmPassword)) {
            response.sendRedirect("jsp/register.jsp?error=Passwords do not match");
            return;
        }
        
        Connection conn = null;
        PreparedStatement ps = null;
        
        try {
            conn = DBConnection.getConnection();
            
            String sql = "INSERT INTO users (username, email, password, full_name) VALUES (?, ?, ?, ?)";
            ps = conn.prepareStatement(sql);
            ps.setString(1, username.trim());
            ps.setString(2, email.trim());
            ps.setString(3, password);
            ps.setString(4, fullName.trim());
            
            int result = ps.executeUpdate();
            
            if (result > 0) {
                response.sendRedirect("jsp/login.jsp?success=Registration successful. Please login.");
            } else {
                response.sendRedirect("jsp/register.jsp?error=Registration failed");
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            if (e.getMessage().contains("Duplicate entry")) {
                response.sendRedirect("jsp/register.jsp?error=Username or email already exists");
            } else {
                response.sendRedirect("jsp/register.jsp?error=Database error occurred");
            }
        } finally {
            try {
                if (ps != null) ps.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}