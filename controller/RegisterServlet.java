package com.farmfresh.controller;

import com.farmfresh.dao.UserDAO;
import com.farmfresh.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String name     = request.getParameter("name");
        String email    = request.getParameter("email");
        String password = request.getParameter("password");
        String phone    = request.getParameter("phone");
        String role     = request.getParameter("role");

        // ── Server-side validation ─────────────────────────────────────────
        if (name == null || name.isBlank()
                || email == null || email.isBlank()
                || password == null || password.length() < 6
                || role == null || role.isBlank()) {
            request.setAttribute("error", "All fields are required and password must be at least 6 characters.");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // Validate role to prevent privilege escalation via tampered form
        if (!role.equals("farmer") && !role.equals("buyer")) {
            request.setAttribute("error", "Invalid role selected.");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        UserDAO dao = new UserDAO();

        // Check for duplicate email
        if (dao.emailExists(email.trim())) {
            request.setAttribute("error", "An account with this email already exists.");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        User user = new User();
        user.setName(name.trim());
        user.setEmail(email.trim().toLowerCase());
        user.setPassword(password); // hash with BCrypt in production
        user.setPhone(phone != null ? phone.trim() : "");
        user.setRole(role);

        if (dao.registerUser(user)) {
            response.sendRedirect("login.jsp?registered=true");
        } else {
            request.setAttribute("error", "Registration failed. Please try again.");
            request.getRequestDispatcher("register.jsp").forward(request, response);
        }
    }
}
