package com.exam.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.http.*;

import com.exam.db.DBConnection;

public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        // accept either "username" (recommended) or "userid" (older code)
        String username = request.getParameter("username");
        if (username == null || username.trim().isEmpty()) {
            username = request.getParameter("userid");
        }
        String password = request.getParameter("password");

        if (username == null || username.trim().isEmpty() || password == null) {
            request.setAttribute("error", "Missing username or password");
            request.getRequestDispatcher("/jsp/login.jsp").forward(request, response);
            return;
        }

        String sql = "SELECT user_id, full_name FROM users WHERE username = ? AND password = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, username);
            ps.setString(2, password); // NOTE: plain-text passwords are insecure in production

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int userId = rs.getInt("user_id");
                    String fullName = rs.getString("full_name");

                    HttpSession session = request.getSession(true);
                    session.setAttribute("userId", userId);
                    session.setAttribute("userName", fullName);

                    response.sendRedirect(request.getContextPath() + "/dashboard");
                    return;
                } else {
                    request.setAttribute("error", "Invalid username or password");
                    request.getRequestDispatcher("/jsp/login.jsp").forward(request, response);
                    return;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException(e);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/jsp/login.jsp").forward(request, response);
    }
}
