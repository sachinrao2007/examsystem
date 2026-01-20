package com.exam.servlet;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.servlet.*;
import javax.servlet.http.*;

import com.exam.db.DBConnection;

public class ResultsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");
        List<Map<String,Object>> results = new ArrayList<>();

        String sql =
            "SELECT r.result_id, r.exam_id, e.exam_name, r.score, r.max_score, r.taken_at " +
            "FROM exam_results r LEFT JOIN exams e ON r.exam_id = e.exam_id " +
            "WHERE r.user_id = ? ORDER BY r.taken_at DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String,Object> row = new HashMap<>();
                    row.put("examName", rs.getString("exam_name"));
                    row.put("score", rs.getInt("score"));
                    row.put("maxScore", rs.getInt("max_score"));
                    row.put("takenAt", rs.getTimestamp("taken_at"));
                    results.add(row);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            // keep results empty on error
        }

        request.setAttribute("results", results);
        request.getRequestDispatcher("/jsp/results.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doGet(req, resp);
    }
}
