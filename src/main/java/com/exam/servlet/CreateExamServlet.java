package com.exam.servlet;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.exam.db.DBConnection;

@WebServlet("/createExam")
public class CreateExamServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Check if admin is logged in
        Integer adminId = (Integer) request.getSession().getAttribute("adminId");
        if (adminId == null) {
            response.sendRedirect("admin/admin-login.jsp");
            return;
        }

        String examName = request.getParameter("examName");
        String examDescription = request.getParameter("examDescription");
        int totalQuestions = Integer.parseInt(request.getParameter("totalQuestions"));
        int durationMinutes = Integer.parseInt(request.getParameter("durationMinutes"));
        int passingScore = Integer.parseInt(request.getParameter("passingScore"));

        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();

            // Include is_published = 0 (not published by default)
            String sql = "INSERT INTO exams (exam_name, exam_description, total_questions, " +
                        "duration_minutes, passing_score, is_published, created_by) " +
                        "VALUES (?, ?, ?, ?, ?, 0, ?)";
            ps = conn.prepareStatement(sql);
            ps.setString(1, examName);
            ps.setString(2, examDescription);
            ps.setInt(3, totalQuestions);
            ps.setInt(4, durationMinutes);
            ps.setInt(5, passingScore);
            ps.setInt(6, adminId);

            int result = ps.executeUpdate();

            if (result > 0) {
                response.sendRedirect("admin/admin-dashboard.jsp?success=Exam+created+successfully");
            } else {
                response.sendRedirect("admin/create-exam.jsp?error=Failed+to+create+exam");
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect("admin/create-exam.jsp?error=Database+error");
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
