package com.farmfresh.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Singleton database connection utility.
 * IMPORTANT: Replace DB_USER and DB_PASS with your actual credentials,
 * or better yet, load them from environment variables / JNDI.
 */
public class DBConnection {

    private static final Logger LOGGER = Logger.getLogger(DBConnection.class.getName());

    // ── Configuration ─────────────────────────────────────────────────────────
    private static final String DB_URL =
            "jdbc:mysql://localhost:3306/farmfresh_db"
            + "?useSSL=false"
            + "&allowPublicKeyRetrieval=true"
            + "&serverTimezone=UTC"
            + "&characterEncoding=UTF-8";

    // TODO: Move credentials to environment variables or a properties file.
    // Never hard-code passwords in production code.
    private static final String DB_USER = System.getenv("DB_USER") != null
            ? System.getenv("DB_USER") : "root";
    private static final String DB_PASS = System.getenv("DB_PASS") != null
            ? System.getenv("DB_PASS") : "Datt@174";
    // ──────────────────────────────────────────────────────────────────────────

    private static Connection connection;

    private DBConnection() { /* Utility class – prevent instantiation */ }

    /**
     * Returns a reusable database connection, creating it if necessary.
     *
     * @return a live {@link Connection}, or {@code null} on failure
     */
    public static synchronized Connection getConnection() {
        try {
            if (connection == null || connection.isClosed()) {
                Class.forName("com.mysql.cj.jdbc.Driver");
                connection = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                LOGGER.info("Database connection established successfully.");
            }
        } catch (ClassNotFoundException e) {
            LOGGER.log(Level.SEVERE, "MySQL JDBC driver not found.", e);
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Failed to connect to the database.", e);
        }
        return connection;
    }
}
