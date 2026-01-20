package com.exam.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.exam.db.DBConnection;

@WebServlet("/AvailableExams") // dashboard should link to /AvailableExams
public class ExamServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static final String SQL =
        "SELECT exam_id, exam_name, exam_description, total_questions, duration_minutes, passing_score " +
        "FROM exams WHERE is_published = 1 ORDER BY exam_name ASC";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        // allow listing even if session null? keep login required:
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        List<Map<String, Object>> exams = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Map<String,Object> row = new HashMap<>();
                row.put("examId", rs.getInt("exam_id"));
                row.put("examName", rs.getString("exam_name"));
                row.put("examDescription", rs.getString("exam_description"));
                row.put("totalQuestions", rs.getInt("total_questions"));
                row.put("durationMinutes", rs.getInt("duration_minutes"));
                row.put("passingScore", rs.getInt("passing_score"));
                exams.add(row);
            }

            request.setAttribute("exams", exams);
            // forward to exam.jsp which will render the list (or start if examId param present)
            request.getRequestDispatcher("/jsp/exam.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/jsp/dashboard.jsp?error=Unable+to+load+exams");
        }
    }
}
