package com.farmfresh.model;

import java.io.Serializable;

/**
 * Represents a platform user (admin, farmer, or buyer).
 */
public class User implements Serializable {

    private static final long serialVersionUID = 1L;

    private int    userId;
    private String name;
    private String email;
    private String password;   // stored as a hash – never plain text in production
    private String phone;
    private String role;       // "admin" | "farmer" | "buyer"

    // ── Constructors ──────────────────────────────────────────────────────────

    public User() {}

    public User(int userId, String name, String email,
                String phone, String role) {
        this.userId = userId;
        this.name   = name;
        this.email  = email;
        this.phone  = phone;
        this.role   = role;
    }

    // ── Getters & Setters ──────────────────────────────────────────────────

    public int getUserId()              { return userId; }
    public void setUserId(int userId)   { this.userId = userId; }

    public String getName()             { return name; }
    public void setName(String name)    { this.name = name; }

    public String getEmail()            { return email; }
    public void setEmail(String email)  { this.email = email; }

    public String getPassword()                  { return password; }
    public void setPassword(String password)     { this.password = password; }

    public String getPhone()            { return phone; }
    public void setPhone(String phone)  { this.phone = phone; }

    public String getRole()             { return role; }
    public void setRole(String role)    { this.role = role; }

    // ── Helper ────────────────────────────────────────────────────────────────

    /** Returns true if this user has the given role (case-insensitive). */
    public boolean hasRole(String roleName) {
        return roleName != null && roleName.equalsIgnoreCase(this.role);
    }

    @Override
    public String toString() {
        return "User{userId=" + userId + ", name='" + name
               + "', email='" + email + "', role='" + role + "'}";
    }
}
