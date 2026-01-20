<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login - Online Examination System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .admin-badge {
            background: #ff6b6b;
            color: white;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 12px;
            margin-left: 10px;
        }
    </style>
</head>
<body class="login-page">
    <div class="login-container">
        <div class="login-box">
            <h1>🔐 Admin Panel</h1>
            <h2>Admin Login <span class="admin-badge">ADMIN</span></h2>
            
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
            
            <form method="POST" action="${pageContext.request.contextPath}/adminLogin" class="login-form">
                <div class="form-group">
                    <label for="email">Email:</label>
                    <input type="email" id="email" name="email" required placeholder="Enter your email" autofocus>
                </div>
                
                <div class="form-group">
                    <label for="password">Password:</label>
                    <input type="password" id="password" name="password" required placeholder="Enter your password">
                </div>
                
                <button type="submit" class="btn btn-primary">Login to Admin Panel</button>
            </form>
            
            <hr style="margin: 20px 0; border: none; border-top: 1px solid #ddd;">
            
            <p class="text-center" style="font-size: 12px; color: #666;">
                <strong>Demo Admin Credentials:</strong><br>
                Email: <code>admin@exam.com</code><br>
                Password: <code>admin123</code>
            </p>
            
            <p class="text-center" style="margin-top: 20px;">
                <a href="${pageContext.request.contextPath}/jsp/login.jsp">← Back to Student Login</a>
            </p>
        </div>
    </div>
</body>
</html>
