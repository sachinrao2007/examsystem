<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="com.exam.db.DBConnection" %>
<%@ page import="com.exam.model.Question" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    // -------------------------
    // LOGIN CHECK
    // -------------------------
    HttpSession sess = request.getSession(false);
    if (sess == null || sess.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }

    String examIdParam = request.getParameter("examId");
    String action = request.getParameter("action");
    String method = request.getMethod();

    // -------------------------
    // START EXAM (LOAD QUESTIONS)
    // -------------------------
    if (examIdParam != null && !"submit".equalsIgnoreCase(action)) {

        int examId = Integer.parseInt(examIdParam);
        List<Question> questions = new ArrayList<>();
        int totalMarks = 0;
        int durationMinutes = 0;

        String qSql =
            "SELECT question_id, exam_id, question_text, option_a, option_b, option_c, option_d, correct_answer, marks " +
            "FROM questions WHERE exam_id = ? ORDER BY question_id ASC";

        String examSql =
            "SELECT duration_minutes FROM exams WHERE exam_id = ?";

        try (Connection conn = DBConnection.getConnection()) {

            // Duration
            try (PreparedStatement ps = conn.prepareStatement(examSql)) {
                ps.setInt(1, examId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) durationMinutes = rs.getInt("duration_minutes");
                }
            }

            // Questions
            try (PreparedStatement ps = conn.prepareStatement(qSql)) {
                ps.setInt(1, examId);

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Question q = new Question();
                        q.setQuestionId(rs.getInt("question_id"));
                        q.setExamId(rs.getInt("exam_id"));
                        q.setQuestionText(rs.getString("question_text"));
                        q.setOptionA(rs.getString("option_a"));
                        q.setOptionB(rs.getString("option_b"));
                        q.setOptionC(rs.getString("option_c"));
                        q.setOptionD(rs.getString("option_d"));
                        q.setCorrectOption(rs.getString("correct_answer"));   // FIXED HERE
                        q.setMarks(rs.getInt("marks"));
                        totalMarks += q.getMarks();
                        questions.add(q);
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            %>
            <h3>Error loading exam: <%= e.getMessage() %></h3>
            <a href="<%= request.getContextPath() %>/jsp/dashboard.jsp">Back</a>
            <%
            return;
        }

        if (questions.isEmpty()) {
            %>
            <h3>No questions found for this exam.</h3>
            <a href="<%= request.getContextPath() %>/jsp/dashboard.jsp">Back</a>
            <%
            return;
        }

        // Save exam state in session
        sess.setAttribute("currentExamId", examId);
        sess.setAttribute("examQuestions", questions);
        sess.setAttribute("examCurrentIndex", 0);
        sess.setAttribute("examScore", 0);
        sess.setAttribute("examTotalMarks", totalMarks);

        long start = System.currentTimeMillis();
        long durationMillis = durationMinutes * 60L * 1000L;

        sess.setAttribute("examStartTime", start);
        sess.setAttribute("examDurationMillis", durationMillis);
    }

    // -------------------------
    // SUBMIT ANSWER
    // -------------------------
    if ("POST".equalsIgnoreCase(method) || "submit".equalsIgnoreCase(action)) {

        List<Question> questions = (List<Question>) sess.getAttribute("examQuestions");
        Integer idx = (Integer) sess.getAttribute("examCurrentIndex");
        Integer score = (Integer) sess.getAttribute("examScore");
        Integer totalMarks = (Integer) sess.getAttribute("examTotalMarks");
        Integer examIdObj = (Integer) sess.getAttribute("currentExamId");

        if (questions == null || idx == null) {
            %>
            <h3>No active exam session. Start again.</h3>
            <a href="<%= request.getContextPath() %>/jsp/dashboard.jsp">Back</a>
            <%
            return;
        }

        String selected = request.getParameter("selectedOption");

        // Timer check
        Long startMillis = (Long) sess.getAttribute("examStartTime");
        Long durationMillis = (Long) sess.getAttribute("examDurationMillis");
        long now = System.currentTimeMillis();

        if (now - startMillis >= durationMillis) {
            idx = questions.size(); // force finish
        }

        // Score calculation
        if (idx < questions.size() && selected != null) {
            Question q = questions.get(idx);
            if (selected.equalsIgnoreCase(q.getCorrectOption())) {
                score += q.getMarks();
            }
        }

        idx++;
        sess.setAttribute("examCurrentIndex", idx);
        sess.setAttribute("examScore", score);

        // FINISH EXAM
        if (idx >= questions.size()) {

            int max = totalMarks;

            // Save result to DB
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO exam_results (exam_id, user_id, score, max_score) VALUES (?, ?, ?, ?)")) {

                ps.setInt(1, examIdObj);
                ps.setInt(2, (Integer) sess.getAttribute("userId"));
                ps.setInt(3, score);
                ps.setInt(4, max);

                ps.executeUpdate();
            } catch (Exception e) {
                e.printStackTrace();
            }

            // Clear exam session
            sess.removeAttribute("examQuestions");
            sess.removeAttribute("examCurrentIndex");
            sess.removeAttribute("examScore");
            sess.removeAttribute("examStartTime");
            sess.removeAttribute("examDurationMillis");
            sess.removeAttribute("currentExamId");
            sess.removeAttribute("examTotalMarks");

            %>
            <!DOCTYPE html>
            <html>
            <head>
                <title>Result</title>
                <style>body{font-family:Arial;padding:20px;background:#f5f7fb}</style>
            </head>
            <body>
                <div style="max-width:600px;margin:40px auto;background:#fff;padding:25px;border-radius:8px">
                    <h2>Exam Completed!</h2>
                    <p>Your Score: <strong><%= score %></strong> / <strong><%= max %></strong></p>
                    <p><a href="<%= request.getContextPath() %>/jsp/dashboard.jsp">Back to Dashboard</a></p>
                </div>
            </body>
            </html>
            <%
            return;
        }
    }

    // -------------------------
    // SHOW CURRENT QUESTION
    // -------------------------
    List<Question> questions = (List<Question>) sess.getAttribute("examQuestions");
    Integer idx = (Integer) sess.getAttribute("examCurrentIndex");

    if (questions == null || idx == null) {
        %>
        <h3>No active exam. Start from dashboard.</h3>
        <a href="<%= request.getContextPath() %>/jsp/dashboard.jsp">Back</a>
        <%
        return;
    }

    Question q = questions.get(idx);

    Long startMillis = (Long) sess.getAttribute("examStartTime");
    Long durationMillis = (Long) sess.getAttribute("examDurationMillis");
    long remaining = durationMillis - (System.currentTimeMillis() - startMillis);
%>


<html>
<head>
    <title>Question</title>
    <meta charset="UTF-8">
    <style>
        body{font-family:Arial;background:#f5f7fb;padding:20px}
        .box{max-width:900px;margin:20px auto;background:#fff;padding:25px;border-radius:8px}
        .option{display:block;margin:8px 0;padding:10px;border:1px solid #ddd;border-radius:5px;cursor:pointer}
        .timer{float:right;color:red;font-weight:bold}
        button{padding:10px 20px;background:#2563eb;color:#fff;border:none;border-radius:6px}
    </style>
    <script>
        var remaining = <%= remaining %>;
        function pad(n){return (n<10?"0":"")+n;}
        function tick(){
            var el=document.getElementById("timer");
            if(remaining<=0){
                window.location = "<%= request.getContextPath() %>/jsp/exam.jsp?action=submit";
                return;
            }
            var sec=Math.floor(remaining/1000);
            var m=Math.floor(sec/60), s=sec%60;
            el.innerText = "Time: "+m+":"+pad(s);
            remaining -= 1000;
            setTimeout(tick,1000);
        }
        window.onload=tick;
    </script>
</head>
<body>

<div class="box">
    <h2 style="float:left">Question <%= idx+1 %> of <%= questions.size() %></h2>
    <span id="timer" class="timer"></span>
    <div style="clear:both;"></div>

    <p><strong><%= q.getQuestionText() %></strong></p>

    <form method="post" action="<%= request.getContextPath() %>/jsp/exam.jsp">
        <input type="hidden" name="action" value="submit">

        <label class="option"><input type="radio" name="selectedOption" value="A"> A. <%= q.getOptionA() %></label>
        <label class="option"><input type="radio" name="selectedOption" value="B"> B. <%= q.getOptionB() %></label>
        <label class="option"><input type="radio" name="selectedOption" value="C"> C. <%= q.getOptionC() %></label>
        <label class="option"><input type="radio" name="selectedOption" value="D"> D. <%= q.getOptionD() %></label>

        <button type="submit">Submit</button>
    </form>

    <p><a href="<%= request.getContextPath() %>/jsp/dashboard.jsp">Cancel Exam</a></p>
</div>

</body>
</html>
