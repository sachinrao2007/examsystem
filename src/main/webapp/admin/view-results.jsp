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
    <title>View Results - Admin Panel</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="navbar" style="background: #ff6b6b;">
        <div class="container">
            <div style="display: flex; justify-content: space-between; align-items: center; width: 100%;">
                <h1>📊 All Results</h1>
                <a href="admin-dashboard.jsp" class="btn btn-small">← Back to Dashboard</a>
            </div>
        </div>
    </div>
    
    <div class="container" style="margin-top: 30px;">
        <h2>📈 Student Exam Results</h2>
        
        <div class="history-table">
            <table>
                <thead>
                    <tr>
                        <th>Result ID</th>
                        <th>Username</th>
                        <th>Exam Name</th>
                        <th>Score</th>
                        <th>Percentage</th>
                        <th>Status</th>
                        <th>Date</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    Connection conn = null;
                    PreparedStatement ps = null;
                    ResultSet rs = null;
                    
                    try {
                        conn = DBConnection.getConnection();
                        String sql = "SELECT er.result_id, u.username, e.exam_name, er.score, er.total_marks, er.percentage, er.status, er.submitted_at " +
                                    "FROM exam_results er " +
                                    "JOIN users u ON er.user_id = u.user_id " +
                                    "JOIN exams e ON er.exam_id = e.exam_id " +
                                    "ORDER BY er.submitted_at DESC";
                        ps = conn.prepareStatement(sql);
                        rs = ps.executeQuery();
                        
                        while (rs.next()) {
                            int resultId = rs.getInt("result_id");
                            String username = rs.getString("username");
                            String examName = rs.getString("exam_name");
                            int score = rs.getInt("score");
                            int totalMarks = rs.getInt("total_marks");
                            double percentage = rs.getDouble("percentage");
                            String status = rs.getString("status");
                            String submittedAt = rs.getString("submitted_at");
                            
                            String statusClass = percentage >= 40 ? "pass" : "fail";
                            String statusText = percentage >= 40 ? "✓ PASSED" : "✗ FAILED";
                %>
                    <tr>
                        <td><%= resultId %></td>
                        <td><%= username %></td>
                        <td><%= examName %></td>
                        <td><%= score %>/<%= totalMarks %></td>
                        <td><strong><%= String.format("%.2f", percentage) %>%</strong></td>
                        <td><span class="status <%= statusClass %>"><%= statusText %></span></td>
                        <td><%= submittedAt %></td>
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
