<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="com.exam.db.DBConnection" %>

<%
    // --- require login ---
    if (session == null || session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
    String userName = (String) session.getAttribute("userName");

    // --- load published exams from DB ---
    List<Map<String, Object>> exams = new ArrayList<>();
    String loadError = null;

    String sql = "SELECT exam_id, exam_name, exam_description, total_questions, duration_minutes, passing_score "
               + "FROM exams WHERE is_published = 1 ORDER BY exam_name ASC";

    try (Connection conn = DBConnection.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql);
         ResultSet rs = ps.executeQuery()) {

        while (rs.next()) {
            Map<String, Object> row = new HashMap<>();
            row.put("examId", rs.getInt("exam_id"));
            row.put("examName", rs.getString("exam_name"));
            row.put("examDescription", rs.getString("exam_description"));
            row.put("totalQuestions", rs.getInt("total_questions"));
            row.put("durationMinutes", rs.getInt("duration_minutes"));
            row.put("passingScore", rs.getInt("passing_score"));
            exams.add(row);
        }
    } catch (Exception e) {
        e.printStackTrace();
        loadError = e.getMessage();
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Student Dashboard</title>
    <style>
        body{font-family:Arial,Helvetica,sans-serif;background:#eef2f7;margin:0;padding:30px}
        .container{max-width:1000px;margin:30px auto}
        .card{background:#fff;padding:20px;border-radius:8px;box-shadow:0 3px 12px rgba(0,0,0,.08)}
        h1{margin:0 0 6px 0}
        .topbar{display:flex;justify-content:space-between;align-items:center;margin-bottom:12px}
        .small{font-size:0.9em;color:#666}
        table{width:100%;border-collapse:collapse;margin-top:12px}
        th,td{padding:10px;border-bottom:1px solid #eee;text-align:left}
        th{background:#fafafa}
        a.btn{display:inline-block;padding:8px 12px;background:#2563eb;color:#fff;border-radius:6px;text-decoration:none}
        a.btn.secondary{background:#6b7280}
        a.btn.danger{background:#d32f2f}
        .err{color:#b91c1c;font-weight:bold}
        pre.debug{background:#f7f9fc;padding:8px;border-radius:6px;overflow:auto}
    </style>
</head>
<body>
<div class="container">
    <div class="card">
        <div class="topbar">
            <div>
                <h1>Welcome, <%= (userName != null ? userName : "Student") %> 👋</h1>
                <div class="small">Student dashboard — available exams and your results</div>
            </div>

            <!-- ✅ FIXED: Correct Results link -->
            <div style="display:flex;gap:8px">
               <a href="<%= request.getContextPath() %>/jsp/result.jsp" class="btn">View Results</a>
                <a href="<%= request.getContextPath() %>/logout" class="btn danger">Logout</a>
            </div>
        </div>

        <h2>Available Exams</h2>

        <% if (loadError != null) { %>
            <div class="err">Error loading exams: <%= loadError %></div>

        <% } else if (exams.isEmpty()) { %>
            <p>No published exams available right now.</p>
            <p class="small">If you expect exams to be shown, check that `is_published = 1` in the `exams` table.</p>

        <% } else { %>

            <table>
                <thead>
                    <tr>
                        <th>Exam</th>
                        <th>Description</th>
                        <th>Questions</th>
                        <th>Duration (mins)</th>
                        <th>Passing</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                <% for (Map<String, Object> e : exams) { %>
                    <tr>
                        <td><%= e.get("examName") %></td>
                        <td><%= e.get("examDescription") != null ? e.get("examDescription") : "" %></td>
                        <td><%= e.get("totalQuestions") %></td>
                        <td><%= e.get("durationMinutes") %></td>
                        <td><%= e.get("passingScore") %></td>
                        <td>
                            <a class="btn" href="<%= request.getContextPath() %>/jsp/exam.jsp?examId=<%= e.get("examId") %>">Start</a>
                        </td>
                    </tr>
                <% } %>
                </tbody>
            </table>

        <% } %>

        <hr style="margin-top:20px"/>

        <div class="small">
            <strong>Debug info:</strong>
            <pre class="debug">
Logged-in userId: <%= session.getAttribute("userId") %>
Exams fetched: <%= exams.size() %>
            </pre>
        </div>

    </div>
</div>
</body>
</html>
