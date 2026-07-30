package com.farmfresh.controller;

import com.farmfresh.dao.UserDAO;
import com.farmfresh.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email    = request.getParameter("email");
        String password = request.getParameter("password");

        // Basic server-side validation
        if (email == null || email.isBlank() || password == null || password.isBlank()) {
            request.setAttribute("error", "Email and password are required.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        UserDAO dao  = new UserDAO();
        User    user = dao.loginUser(email.trim(), password);

        if (user != null) {
            HttpSession session = request.getSession(true);
            session.setAttribute("user", user);
            session.setMaxInactiveInterval(30 * 60); // 30-minute session timeout

            switch (user.getRole()) {
                case "admin"  -> response.sendRedirect("admin_dashboard.jsp");
                case "farmer" -> response.sendRedirect("farmer_dashboard.jsp");
                default       -> response.sendRedirect("buyer_dashboard.jsp");
            }
        } else {
            // Forward back to login page with a friendly error message
            request.setAttribute("error", "Invalid email or password. Please try again.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }
}
