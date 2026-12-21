package com.farmfresh.controller;

import com.farmfresh.model.User;
import com.farmfresh.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/cancelOrder")
public class CancelOrderServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(CancelOrderServlet.class.getName());

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null || !user.hasRole("admin")) {
            response.sendRedirect("login.jsp");
            return;
        }

        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isBlank()) {
            response.sendRedirect("admin_orders.jsp");
            return;
        }

        try {
            int id  = Integer.parseInt(idParam);
            Connection con = DBConnection.getConnection();
            try (PreparedStatement ps = con.prepareStatement(
                    "DELETE FROM orders WHERE order_id = ?")) {
                ps.setInt(1, id);
                ps.executeUpdate();
            }
            response.sendRedirect("admin_orders.jsp?cancelled=true");
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "cancelOrder failed", e);
            response.sendRedirect("admin_orders.jsp?error=cancel");
        }
    }
}
