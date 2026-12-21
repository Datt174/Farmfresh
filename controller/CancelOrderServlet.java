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
                    "UPDATE orders SET status = 'cancelled' WHERE order_id = ? " +
                    "AND COALESCE(status, 'placed') NOT IN ('delivered', 'cancelled')")) {
                ps.setInt(1, id);
                if (ps.executeUpdate() == 0) {
                    response.sendRedirect("admin_orders.jsp?error=cancel");
                    return;
                }
            }
            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO order_tracking (order_id, status, note) VALUES (?, 'cancelled', 'Order was cancelled')")) {
                ps.setInt(1, id);
                ps.executeUpdate();
            } catch (Exception logEx) {
                LOGGER.log(Level.WARNING, "Could not log to order_tracking: " + logEx.getMessage());
            }
            response.sendRedirect("admin_orders.jsp?cancelled=true");
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "cancelOrder failed", e);
            response.sendRedirect("admin_orders.jsp?error=cancel");
        }
    }
}
