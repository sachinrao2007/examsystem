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
    <title>Add Question - Admin Panel</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="navbar" style="background: #ff6b6b;">
        <div class="container">
            <div style="display: flex; justify-content: space-between; align-items: center; width: 100%;">
                <h1>❓ Add New Question</h1>
                <a href="admin-dashboard.jsp" class="btn btn-small">← Back to Dashboard</a>
            </div>
        </div>
    </div>
    
    <div class="container" style="margin-top: 30px; max-width: 600px;">
        <% 
            String error = request.getParameter("error");
            String success = request.getParameter("success");
            if (error != null) {
        %>
            <div class="alert alert-danger"><%= error %></div>
        <% 
            }
            if (success != null) {
        %>
            <div class="alert alert-success"><%= success %></div>
        <% 
            }
        %>
        
        <div class="card">
            <div class="card__body">
                <form method="POST" action="${pageContext.request.contextPath}/addQuestion" class="login-form">
                    <div class="form-group">
                        <label for="examId">Select Exam:</label>
                        <select id="examId" name="examId" required>
                            <option value="">-- Choose an exam --</option>
                            <%
                                Connection conn = null;
                                PreparedStatement ps = null;
                                ResultSet rs = null;
                                
                                try {
                                    conn = DBConnection.getConnection();
                                    String sql = "SELECT exam_id, exam_name FROM exams ORDER BY exam_name";
                                    ps = conn.prepareStatement(sql);
                                    rs = ps.executeQuery();
                                    
                                    while (rs.next()) {
                                        int examId = rs.getInt("exam_id");
                                        String examName = rs.getString("exam_name");
                            %>
                                        <option value="<%= examId %>"><%= examName %></option>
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
                        </select>
                    </div>
                    
                    <div class="form-group">
                        <label for="questionText">Question Text:</label>
                        <textarea id="questionText" name="questionText" rows="4" required placeholder="Enter the question"></textarea>
                    </div>
                    
                    <div class="form-group">
                        <label for="optionA">Option A:</label>
                        <input type="text" id="optionA" name="optionA" required placeholder="Enter option A">
                    </div>
                    
                    <div class="form-group">
                        <label for="optionB">Option B:</label>
                        <input type="text" id="optionB" name="optionB" required placeholder="Enter option B">
                    </div>
                    
                    <div class="form-group">
                        <label for="optionC">Option C:</label>
                        <input type="text" id="optionC" name="optionC" required placeholder="Enter option C">
                    </div>
                    
                    <div class="form-group">
                        <label for="optionD">Option D:</label>
                        <input type="text" id="optionD" name="optionD" required placeholder="Enter option D">
                    </div>
                    
                    <div class="form-group">
                        <label for="correctAnswer">Correct Answer:</label>
                        <select id="correctAnswer" name="correctAnswer" required>
                            <option value="">-- Select correct answer --</option>
                            <option value="A">Option A</option>
                            <option value="B">Option B</option>
                            <option value="C">Option C</option>
                            <option value="D">Option D</option>
                        </select>
                    </div>
                    
                    <div class="form-group">
                        <label for="marks">Marks:</label>
                        <input type="number" id="marks" name="marks" required placeholder="e.g., 1" min="1" value="1">
                    </div>
                    
                    <button type="submit" class="btn btn-primary" style="width: 100%;">✓ Add Question</button>
                </form>
            </div>
        </div>
    </div>
</body>
</html>
