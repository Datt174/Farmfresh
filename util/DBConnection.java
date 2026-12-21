package com.farmfresh.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Singleton database connection utility.
 * The password is read from the DB_PASS environment variable (DB_USER defaults to root).
 */
public class DBConnection {

    private static final Logger LOGGER = Logger.getLogger(DBConnection.class.getName());

    // ── Configuration ─────────────────────────────────────────────────────────
    private static final String DB_URL = System.getenv("DB_URL") != null
            ? System.getenv("DB_URL")
            : "jdbc:mysql://localhost:3306/farmfresh_db"
              + "?useSSL=true"
              + "&requireSSL=true"
              + "&allowPublicKeyRetrieval=false"
              + "&serverTimezone=UTC"
              + "&characterEncoding=UTF-8";

    // Credentials come from the environment. Never commit passwords.
    private static final String DB_USER = System.getenv("DB_USER");
    private static final String DB_PASS = System.getenv("DB_PASS");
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
                if (DB_PASS == null) {
                    LOGGER.severe("DB_PASS environment variable is not set.");
                    return null;
                }
                if (DB_USER == null) {
                    LOGGER.severe("DB_USER environment variable is not set.");
                    return null;
                }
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
