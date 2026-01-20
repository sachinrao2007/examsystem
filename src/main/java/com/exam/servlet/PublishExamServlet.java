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

@WebServlet("/PublishExamServlet")
public class PublishExamServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            int examId = Integer.parseInt(request.getParameter("exam_id"));
            conn = DBConnection.getConnection();
            
            // CRITICAL: Enable autocommit to ensure changes are persisted
            conn.setAutoCommit(true);
            
            String sql = "UPDATE exams SET is_published = 1 WHERE exam_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, examId);
            int rows = pstmt.executeUpdate();
            
            // Optional: Explicitly commit (already auto-committed above)
            if (!conn.getAutoCommit()) {
                conn.commit();
            }
            
            System.out.println("[PublishExamServlet] Exam " + examId + " published successfully. Rows affected: " + rows);
            
            if(rows > 0) {
                response.sendRedirect("admin/view-exams.jsp?success=Exam+published+successfully!");
            } else {
                response.sendRedirect("admin/view-exams.jsp?error=Exam+not+found!");
            }
            
        } catch (NumberFormatException e) {
            System.err.println("[PublishExamServlet] Invalid exam ID: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("admin/view-exams.jsp?error=Invalid+exam+ID!");
        } catch (Exception e) {
            System.err.println("[PublishExamServlet] Publish failed: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("admin/view-exams.jsp?error=Publish+failed!");
        } finally {
            try {
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                System.err.println("[PublishExamServlet] Error closing resources: " + e.getMessage());
                e.printStackTrace();
            }
        }
    }
}
