// =====================================================
// DatabaseConfig.java
// =====================================================
package com.exam.db;

/**
 * Database Configuration class
 * Centralized configuration for database connections
 */
public class DatabaseConfig {
    // Database Configuration
    public static final String DB_DRIVER = "com.mysql.cj.jdbc.Driver";
    public static final String DB_URL = "jdbc:mysql://localhost:3306/exam_system";
    public static final String DB_USER = "root";
    public static final String DB_PASSWORD = "2007";  // YOUR PASSWORD HERE
    
    // Connection Pool Configuration
    public static final int POOL_INITIAL_SIZE = 5;
    public static final int POOL_MAX_SIZE = 20;
    public static final long CONNECTION_TIMEOUT = 30000; // 30 seconds
    public static final long IDLE_TIMEOUT = 600000; // 10 minutes
    
    // Session Configuration
    public static final int SESSION_TIMEOUT = 30; // 30 minutes
    public static final String SESSION_USER_ID = "userId";
    public static final String SESSION_USERNAME = "userName";
    public static final String SESSION_USER_ROLE = "userRole";
    
    // Exam Configuration
    public static final int EXAM_TIMER_ALERT = 5; // Alert when 5 minutes left
}
