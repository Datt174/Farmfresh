package com.farmfresh.controller;

import com.farmfresh.model.User;
import com.farmfresh.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/placeOrder")
public class PlaceOrderServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(PlaceOrderServlet.class.getName());

    // Helper class to hold one cart line item
    private static class CartLine {
        int productId, quantity;
        double price;
        CartLine(int p, int q, double pr) { productId=p; quantity=q; price=pr; }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) { response.sendRedirect("login.jsp"); return; }

        Connection con = null;
        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            // ── Step 1: Find buyer's cart ──────────────────────────────────
            int cartId = -1;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT cart_id FROM cart WHERE buyer_id = ? ORDER BY cart_id DESC LIMIT 1")) {
                ps.setInt(1, user.getUserId());
                ResultSet rs = ps.executeQuery();
                if (rs.next()) cartId = rs.getInt("cart_id");
            }

            if (cartId == -1) {
                response.sendRedirect("cart.jsp?error=empty");
                return;
            }

            // ── Step 2: Read all cart_items for this cart ──────────────────
            List<CartLine> lines = new ArrayList<>();
            double grandTotal = 0;

            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT ci.product_id, ci.quantity, p.price " +
                    "FROM cart_items ci " +
                    "JOIN products p ON ci.product_id = p.product_id " +
                    "WHERE ci.cart_id = ?")) {
                ps.setInt(1, cartId);
                ResultSet rs = ps.executeQuery();
                while (rs.next()) {
                    CartLine line = new CartLine(
                        rs.getInt("product_id"),
                        rs.getInt("quantity"),
                        rs.getDouble("price")
                    );
                    lines.add(line);
                    grandTotal += line.price * line.quantity;
                }
            }

            if (lines.isEmpty()) {
                con.rollback();
                response.sendRedirect("cart.jsp?error=empty");
                return;
            }

            // ── Step 3: Create one order row ───────────────────────────────
            int orderId = -1;
            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO orders (buyer_id, total_amount, status) VALUES (?, ?, 'placed')",
                    PreparedStatement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, user.getUserId());
                ps.setDouble(2, grandTotal);
                ps.executeUpdate();
                ResultSet keys = ps.getGeneratedKeys();
                if (keys.next()) orderId = keys.getInt(1);
            }

            // Log the initial tracking event (best-effort)
            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO order_tracking (order_id, status, note) VALUES (?, 'placed', 'Order placed by buyer')")) {
                ps.setInt(1, orderId);
                ps.executeUpdate();
            } catch (SQLException logEx) {
                LOGGER.log(Level.WARNING, "Could not log to order_tracking: " + logEx.getMessage());
            }

            // ── Step 4: Insert one order_items row per product ─────────────
            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO order_items (order_id, product_id, quantity, price) VALUES (?, ?, ?, ?)")) {
                for (CartLine line : lines) {
                    ps.setInt(1, orderId);
                    ps.setInt(2, line.productId);
                    ps.setInt(3, line.quantity);
                    ps.setDouble(4, line.price);
                    ps.addBatch();
                }
                ps.executeBatch();
            }

            // ── Step 5: Clear cart_items then cart row ─────────────────────
            try (PreparedStatement ps = con.prepareStatement(
                    "DELETE FROM cart_items WHERE cart_id = ?")) {
                ps.setInt(1, cartId);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = con.prepareStatement(
                    "DELETE FROM cart WHERE cart_id = ?")) {
                ps.setInt(1, cartId);
                ps.executeUpdate();
            }

            con.commit();
            response.sendRedirect("buyer_orders.jsp?ordered=true");

        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "placeOrder failed for userId: " + user.getUserId(), e);
            try { if (con != null) con.rollback(); } catch (SQLException ex) { /* ignore */ }
            response.sendRedirect("cart.jsp?error=order");
        } finally {
            try { if (con != null) con.setAutoCommit(true); } catch (SQLException ex) { /* ignore */ }
        }
    }
}
