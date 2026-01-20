<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.exam.db.*" %>
<%
    // Check authentication
    Integer adminId = (Integer) session.getAttribute("adminId");
    if (adminId == null) {
        response.sendRedirect("admin-login.jsp?error=Please login first");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>View Exams - Admin Panel</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .admin-header { background: #ff6b6b; }
        .publish-btn { background: #10b981 !important; color: white !important; }
        .published-badge { background: #10b981; color: white; padding: 3px 8px; border-radius: 12px; font-size: 11px; }
        .unpublished-badge { background: #f59e0b; color: white; padding: 3px 8px; border-radius: 12px; font-size: 11px; }
    </style>
</head>
<body>
    <div class="navbar admin-header">
        <div class="container">
            <div style="display: flex; justify-content: space-between; align-items: center; width: 100%;">
                <h1>📚 All Exams <span style="color: white; font-size: 14px;">(Click Publish to make visible for students)</span></h1>
                <a href="admin-dashboard.jsp" class="btn btn-small">← Back to Dashboard</a>
            </div>
        </div>
    </div>
    
    <div class="container" style="margin-top: 30px;">
        <h2>📋 Exam Management & Publishing</h2>
        
        <div class="history-table">
            <table>
                <thead>
                    <tr>
                        <th>Exam ID</th>
                        <th>Exam Name</th>
                        <th>Questions</th>
                        <th>Duration</th>
                        <th>Passing Score</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    Connection conn = null;
                    PreparedStatement ps = null;
                    ResultSet rs = null;
                    
                    try {
                        conn = DBConnection.getConnection();
                        String sql = "SELECT exam_id, exam_name, total_questions, duration_minutes, passing_score, is_published FROM exams ORDER BY exam_id DESC";
                        ps = conn.prepareStatement(sql);
                        rs = ps.executeQuery();
                        
                        while (rs.next()) {
                            int examId = rs.getInt("exam_id");
                            String examName = rs.getString("exam_name");
                            int totalQuestions = rs.getInt("total_questions");
                            int duration = rs.getInt("duration_minutes");
                            int passingScore = rs.getInt("passing_score");
                            boolean isPublished = rs.getInt("is_published") == 1;
                %>
                    <tr>
                        <td><strong><%= examId %></strong></td>
                        <td><%= examName %></td>
                        <td><%= totalQuestions %> questions</td>
                        <td><%= duration %> mins</td>
                        <td><%= passingScore %>%</td>
                        <td>
                            <% if(isPublished) { %>
                                <span class="published-badge">✅ PUBLISHED</span>
                            <% } else { %>
                                <span class="unpublished-badge">⏳ DRAFT</span>
                            <% } %>
                        </td>
                        <td>
                            <a href="add-question.jsp?examId=<%= examId %>" class="btn btn-small" style="text-decoration: none;">Add Q</a>
                            <a href="#" class="btn btn-small" style="text-decoration: none; background: #e74c3c;">Delete</a>
                            <% if(isPublished) { %>
                                <span class="btn btn-small published-badge" style="cursor: default;">Published ✅</span>
                            <% } else { %>
                                <a href="PublishExamServlet?exam_id=<%= examId %>" class="btn btn-small publish-btn" style="text-decoration: none;">📢 Publish</a>
                            <% } %>
                        </td>
                    </tr>
                <%
                        }
                    } catch (SQLException e) {
                        e.printStackTrace();
                    } finally {
                        try {
                            if (rs != null) rs.close();
                            if (ps != null) ps.close();
                            if (conn != null) conn.close();
                        } catch (SQLException e) {
                            e.printStackTrace();
                        }
                    }
                %>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>
