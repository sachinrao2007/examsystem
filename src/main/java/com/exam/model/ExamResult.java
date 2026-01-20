package com.exam.model;

public class ExamResult {
    private int resultId;
    private int userId;
    private int examId;
    private int score;
    private int totalMarks;
    private double percentage;
    private String status;
    private String startedAt;
    private String submittedAt;

    public ExamResult() {}

    public ExamResult(int userId, int examId) {
        this.userId = userId;
        this.examId = examId;
        this.status = "PENDING";
    }

    // Getters and Setters
    public int getResultId() { return resultId; }
    public void setResultId(int resultId) { this.resultId = resultId; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public int getExamId() { return examId; }
    public void setExamId(int examId) { this.examId = examId; }

    public int getScore() { return score; }
    public void setScore(int score) { this.score = score; }

    public int getTotalMarks() { return totalMarks; }
    public void setTotalMarks(int totalMarks) { this.totalMarks = totalMarks; }

    public double getPercentage() { return percentage; }
    public void setPercentage(double percentage) { this.percentage = percentage; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getStartedAt() { return startedAt; }
    public void setStartedAt(String startedAt) { this.startedAt = startedAt; }

    public String getSubmittedAt() { return submittedAt; }
    public void setSubmittedAt(String submittedAt) { this.submittedAt = submittedAt; }

    public boolean isPassed(int passingScore) {
        return percentage >= passingScore;
    }
}