package com.farmfresh.dao;

import com.farmfresh.model.User;
import com.farmfresh.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Data Access Object for {@link User} entities.
 *
 * Security note: passwords should be stored as BCrypt hashes.
 * For a student project this DAO matches plain-text passwords;
 * replace with a proper hashing library (e.g. jBCrypt) before
 * deploying to production.
 */
public class UserDAO {

    private static final Logger LOGGER = Logger.getLogger(UserDAO.class.getName());
    private final Connection con;

    public UserDAO() {
        this.con = DBConnection.getConnection();
    }

    // ── Register ──────────────────────────────────────────────────────────────

    /**
     * Inserts a new user into the database.
     *
     * @return {@code true} if the row was inserted successfully
     */
    public boolean registerUser(User user) {
        String sql = "INSERT INTO users(name, email, password, phone, role) VALUES(?,?,?,?,?)";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, user.getName());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getPassword()); // hash before storing in production
            ps.setString(4, user.getPhone());
            ps.setString(5, user.getRole());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "registerUser failed for email: " + user.getEmail(), e);
            return false;
        }
    }

    // ── Login ─────────────────────────────────────────────────────────────────

    /**
     * Validates credentials and returns the matching {@link User}, or
     * {@code null} if none found.
     */
    public User loginUser(String email, String password) {
        String sql = "SELECT * FROM users WHERE email = ? AND password = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, password); // compare hashes in production
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "loginUser failed for email: " + email, e);
        }
        return null;
    }

    // ── Email uniqueness check ────────────────────────────────────────────────

    /**
     * Returns {@code true} if the given email is already registered.
     */
    public boolean emailExists(String email) {
        String sql = "SELECT 1 FROM users WHERE email = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            LOGGER.log(Level.WARNING, "emailExists check failed.", e);
            return false;
        }
    }

    // ── Get all users (admin) ─────────────────────────────────────────────────

    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();
        String sql = "SELECT * FROM users ORDER BY name";
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                users.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "getAllUsers failed.", e);
        }
        return users;
    }

    // ── Delete user (admin) ───────────────────────────────────────────────────

    public boolean deleteUser(int userId) {
        String sql = "DELETE FROM users WHERE user_id = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "deleteUser failed for id: " + userId, e);
            return false;
        }
    }

    // ── Helper ────────────────────────────────────────────────────────────────

    private User mapRow(ResultSet rs) throws SQLException {
        User u = new User();
        u.setUserId(rs.getInt("user_id"));
        u.setName(rs.getString("name"));
        u.setEmail(rs.getString("email"));
        u.setPhone(rs.getString("phone"));
        u.setRole(rs.getString("role"));
        return u;
    }
}
