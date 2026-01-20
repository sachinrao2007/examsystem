<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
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
    <title>Create Exam - Admin Panel</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="navbar" style="background: #ff6b6b;">
        <div class="container">
            <div style="display: flex; justify-content: space-between; align-items: center; width: 100%;">
                <h1>🔐 Create New Exam</h1>
                <a href="admin-dashboard.jsp" class="btn btn-small">← Back to Dashboard</a>
            </div>
        </div>
    </div>
    
    <div class="container" style="margin-top: 30px; max-width: 600px;">
        <% 
            String error = request.getParameter("error");
            if (error != null) {
        %>
            <div class="alert alert-danger"><%= error %></div>
        <% 
            }
        %>
        
        <div class="card">
            <div class="card__body">
                <form method="POST" action="${pageContext.request.contextPath}/createExam" class="login-form">
                    <div class="form-group">
                        <label for="examName">Exam Name:</label>
                        <input type="text" id="examName" name="examName" required placeholder="e.g., Java Advanced">
                    </div>
                    
                    <div class="form-group">
                        <label for="examDescription">Exam Description:</label>
                        <textarea id="examDescription" name="examDescription" rows="4" placeholder="Brief description of the exam"></textarea>
                    </div>
                    
                    <div class="form-group">
                        <label for="totalQuestions">Total Questions:</label>
                        <input type="number" id="totalQuestions" name="totalQuestions" required placeholder="e.g., 10" min="1">
                    </div>
                    
                    <div class="form-group">
                        <label for="durationMinutes">Duration (minutes):</label>
                        <input type="number" id="durationMinutes" name="durationMinutes" required placeholder="e.g., 30" min="1">
                    </div>
                    
                    <div class="form-group">
                        <label for="passingScore">Passing Score (%):</label>
                        <input type="number" id="passingScore" name="passingScore" required placeholder="e.g., 40" min="0" max="100">
                    </div>
                    
                    <button type="submit" class="btn btn-primary" style="width: 100%;">✓ Create Exam</button>
                </form>
            </div>
        </div>
    </div>
</body>
</html>
