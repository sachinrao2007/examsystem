package com.exam.model;

public class Exam {
    private int examId;
    private String examName;
    private String examDescription;
    private int totalQuestions;
    private int durationMinutes;
    private int passingScore;

    public Exam() {}

    public Exam(String examName, String examDescription, int totalQuestions, 
               int durationMinutes, int passingScore) {
        this.examName = examName;
        this.examDescription = examDescription;
        this.totalQuestions = totalQuestions;
        this.durationMinutes = durationMinutes;
        this.passingScore = passingScore;
    }

    // Getters and Setters
    public int getExamId() { return examId; }
    public void setExamId(int examId) { this.examId = examId; }

    public String getExamName() { return examName; }
    public void setExamName(String examName) { this.examName = examName; }

    public String getExamDescription() { return examDescription; }
    public void setExamDescription(String examDescription) { this.examDescription = examDescription; }

    public int getTotalQuestions() { return totalQuestions; }
    public void setTotalQuestions(int totalQuestions) { this.totalQuestions = totalQuestions; }

    public int getDurationMinutes() { return durationMinutes; }
    public void setDurationMinutes(int durationMinutes) { this.durationMinutes = durationMinutes; }

    public int getPassingScore() { return passingScore; }
    public void setPassingScore(int passingScore) { this.passingScore = passingScore; }
}
