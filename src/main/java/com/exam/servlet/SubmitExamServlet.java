package com.exam.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import com.exam.db.DBConnection;

@WebServlet("/SubmitExamServlet")
public class SubmitExamServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        Connection conn = null;
        PreparedStatement ps = null;
        
        try {
            Integer userId = (Integer) request.getSession().getAttribute("userId");
            if (userId == null) {
                response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Not logged in");
                return;
            }
            
            int examId = Integer.parseInt(request.getParameter("exam_id"));
            int score = Integer.parseInt(request.getParameter("score"));
            int total = Integer.parseInt(request.getParameter("total"));
            int percentage = Integer.parseInt(request.getParameter("percentage"));
            String passed = request.getParameter("passed");
            
            conn = DBConnection.getConnection();
            conn.setAutoCommit(true);
            
            // Check if exam_results table exists, if not create it
            String createTableSql = "CREATE TABLE IF NOT EXISTS exam_results (" +
                "result_id INT PRIMARY KEY AUTO_INCREMENT, " +
                "user_id INT NOT NULL, " +
                "exam_id INT NOT NULL, " +
                "score INT NOT NULL, " +
                "total_questions INT NOT NULL, " +
                "percentage INT NOT NULL, " +
                "passed VARCHAR(10), " +
                "submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
                "FOREIGN KEY (user_id) REFERENCES users(user_id), " +
                "FOREIGN KEY (exam_id) REFERENCES exams(exam_id)" +
                ")";
            ps = conn.prepareStatement(createTableSql);
            ps.executeUpdate();
            ps.close();
            
            // Insert exam result
            String insertSql = "INSERT INTO exam_results (user_id, exam_id, score, total_questions, percentage, passed) " +
                "VALUES (?, ?, ?, ?, ?, ?)";
            ps = conn.prepareStatement(insertSql);
            ps.setInt(1, userId);
            ps.setInt(2, examId);
            ps.setInt(3, score);
            ps.setInt(4, total);
            ps.setInt(5, percentage);
            ps.setString(6, passed);
            
            int rows = ps.executeUpdate();
            
            System.out.println("[SubmitExamServlet] Exam result saved. User: " + userId + ", Exam: " + examId + ", Score: " + score + "/" + total);
            
            if (rows > 0) {
                response.setContentType("application/json");
                response.getWriter().write("{\"status\":\"success\",\"message\":\"Exam submitted successfully\"}");
            } else {
                response.setContentType("application/json");
                response.getWriter().write("{\"status\":\"error\",\"message\":\"Failed to save exam result\"}");
            }
            
        } catch (NumberFormatException e) {
            System.err.println("[SubmitExamServlet] Invalid parameter: " + e.getMessage());
            e.printStackTrace();
            response.setContentType("application/json");
            response.getWriter().write("{\"status\":\"error\",\"message\":\"Invalid parameters\"}");
        } catch (Exception e) {
            System.err.println("[SubmitExamServlet] Error: " + e.getMessage());
            e.printStackTrace();
            response.setContentType("application/json");
            response.getWriter().write("{\"status\":\"error\",\"message\":\"" + e.getMessage() + "\"}");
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
