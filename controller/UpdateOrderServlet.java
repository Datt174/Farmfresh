package com.farmfresh.controller;

import com.farmfresh.model.User;
import com.farmfresh.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.List;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/updateOrder")
public class UpdateOrderServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(UpdateOrderServlet.class.getName());
    private static final List<String> VALID =
        List.of("placed","confirmed","shipped","delivered","cancelled");

    private static final Map<String, String> STATUS_NOTES = Map.of(
        "placed",    "Order received and awaiting confirmation",
        "confirmed", "Order confirmed by seller",
        "shipped",   "Package dispatched and on the way",
        "delivered", "Package delivered successfully",
        "cancelled", "Order was cancelled"
    );

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null || !user.hasRole("admin")) { res.sendRedirect("login.jsp"); return; }

        String idParam   = req.getParameter("id");
        String newStatus = req.getParameter("status");

        if (idParam == null || newStatus == null
                || !VALID.contains(newStatus.toLowerCase())) {
            res.sendRedirect("admin_orders.jsp?error=invalid");
            return;
        }

        try {
            int orderId = Integer.parseInt(idParam);
            String st   = newStatus.toLowerCase();
            Connection con = DBConnection.getConnection();

            // Update order status
            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE orders SET status = ? WHERE order_id = ?")) {
                ps.setString(1, st);
                ps.setInt(2, orderId);
                ps.executeUpdate();
            }

            // Log the status change to order_tracking (best-effort)
            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO order_tracking (order_id, status, note) VALUES (?, ?, ?)")) {
                ps.setInt(1, orderId);
                ps.setString(2, st);
                ps.setString(3, STATUS_NOTES.getOrDefault(st, "Status updated"));
                ps.executeUpdate();
            } catch (Exception logEx) {
                // order_tracking table may not exist yet — non-fatal
                LOGGER.log(Level.WARNING, "Could not log to order_tracking: " + logEx.getMessage());
            }

            res.sendRedirect("admin_orders.jsp?updated=true");
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "updateOrder failed", e);
            res.sendRedirect("admin_orders.jsp?error=update");
        }
    }
}
