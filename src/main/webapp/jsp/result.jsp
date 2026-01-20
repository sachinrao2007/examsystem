<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="com.exam.db.DBConnection" %>

<%
    // ------------------------------
    // 1️⃣ Login check
    // ------------------------------
    HttpSession sess = request.getSession(false);
    if (sess == null || sess.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }

    int userId = (Integer) sess.getAttribute("userId");

    // ------------------------------
    // 2️⃣ Fetch results from DB
    // ------------------------------
    List<Map<String,Object>> results = new ArrayList<>();

    String sql =
        "SELECT r.result_id, r.exam_id, e.exam_name, r.score, r.max_score, r.taken_at " +
        "FROM exam_results r " +
        "LEFT JOIN exams e ON r.exam_id = e.exam_id " +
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
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Your Exam Results</title>
    <meta charset="UTF-8">
    <style>
        body { font-family: Arial, sans-serif; background: #eef2f7; padding: 30px; }
        .box { max-width: 900px; margin: auto; background: #fff; padding: 25px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        table { width: 100%; border-collapse: collapse; margin-top: 15px; }
        th, td { padding: 12px; border-bottom: 1px solid #ddd; text-align: left; }
        th { background: #f4f4f4; }
        a.btn { padding: 8px 12px; background: #2563eb; color: white; border-radius: 6px; text-decoration: none; }
        .no-results { padding: 20px; font-size: 16px; color: #555; }
    </style>
</head>
<body>

<div class="box">
    <h2>Your Exam Results</h2>

    <!-- Back to dashboard button -->
    <a class="btn" href="<%= request.getContextPath() %>/jsp/dashboard.jsp">Back to Dashboard</a>

    <%
        if (results.isEmpty()) {
    %>
        <div class="no-results">You have not completed any exams yet.</div>
    <%
        } else {
    %>

    <table>
        <thead>
            <tr>
                <th>Exam Name</th>
                <th>Score</th>
                <th>Date Taken</th>
            </tr>
        </thead>
        <tbody>
        <% for (Map<String,Object> r : results) { %>
            <tr>
                <td><%= r.get("examName") %></td>
                <td><%= r.get("score") %> / <%= r.get("maxScore") %></td>
                <td><%= r.get("takenAt") %></td>
            </tr>
        <% } %>
        </tbody>
    </table>

    <% } %>
</div>

</body>
</html>
