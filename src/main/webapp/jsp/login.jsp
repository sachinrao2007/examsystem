<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8" />
  <title>Login - Online Exam</title>
  <style>
    body{font-family:Arial,Helvetica,sans-serif;background:#f5f7fb;margin:0;padding:40px}
    .box{max-width:400px;margin:40px auto;background:#fff;border-radius:10px;
         box-shadow:0 4px 20px rgba(0,0,0,.08);padding:30px}
    h2{margin-top:0;text-align:center}
    label{display:block;margin-top:10px}
    input[type=text],input[type=password]{
      width:100%;padding:8px;margin-top:4px;border:1px solid #ccc;border-radius:4px;
    }
    button{margin-top:15px;width:100%;padding:10px;border:none;border-radius:4px;
           background:#2563eb;color:#fff;font-size:15px;cursor:pointer}
    .error{color:#b91c1c;font-size:13px;margin-top:10px;text-align:center}
  </style>
</head>
<body>
  <div class="box">
    <h2>Student Login</h2>

    <%
      String err = (String) request.getAttribute("error");
      if (err != null) {
    %>
      <div class="error"><%= err %></div>
    <%
      }
    %>

    <form method="post" action="<%= request.getContextPath() %>/LoginServlet">
      <label>User ID</label>
      <input type="text" name="userid" required />

      <label>Password</label>
      <input type="password" name="password" required />

      <button type="submit">Login</button>
    </form>
  </div>
</body>
</html>
