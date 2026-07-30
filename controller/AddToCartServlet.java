package com.farmfresh.controller;

import com.farmfresh.model.User;
import com.farmfresh.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/addToCart")
public class AddToCartServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(AddToCartServlet.class.getName());

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isBlank()) {
            response.sendRedirect("marketplace.jsp");
            return;
        }

        int productId;
        try {
            productId = Integer.parseInt(idParam);
        } catch (NumberFormatException e) {
            response.sendRedirect("marketplace.jsp");
            return;
        }

        try {
            Connection con = DBConnection.getConnection();

            // ── Step 1: Get or create a cart row for this buyer ──────────────
            int cartId = -1;
            try (PreparedStatement findCart = con.prepareStatement(
                    "SELECT cart_id FROM cart WHERE buyer_id = ? ORDER BY cart_id DESC LIMIT 1")) {
                findCart.setInt(1, user.getUserId());
                try (ResultSet rs = findCart.executeQuery()) {
                    if (rs.next()) {
                        cartId = rs.getInt("cart_id");
                    }
                }
            }

            if (cartId == -1) {
                // No cart yet — create one
                try (PreparedStatement createCart = con.prepareStatement(
                        "INSERT INTO cart (buyer_id) VALUES (?)",
                        PreparedStatement.RETURN_GENERATED_KEYS)) {
                    createCart.setInt(1, user.getUserId());
                    createCart.executeUpdate();
                    try (ResultSet keys = createCart.getGeneratedKeys()) {
                        if (keys.next()) cartId = keys.getInt(1);
                    }
                }
            }

            // ── Step 2: Insert into cart_items or increment if already exists ─
            try (PreparedStatement checkItem = con.prepareStatement(
                    "SELECT cart_item_id, quantity FROM cart_items WHERE cart_id = ? AND product_id = ?")) {
                checkItem.setInt(1, cartId);
                checkItem.setInt(2, productId);
                try (ResultSet rs = checkItem.executeQuery()) {
                    if (rs.next()) {
                        // Already in cart — increment quantity
                        int newQty = rs.getInt("quantity") + 1;
                        int cartItemId = rs.getInt("cart_item_id");
                        try (PreparedStatement upd = con.prepareStatement(
                                "UPDATE cart_items SET quantity = ? WHERE cart_item_id = ?")) {
                            upd.setInt(1, newQty);
                            upd.setInt(2, cartItemId);
                            upd.executeUpdate();
                        }
                    } else {
                        // New item — insert into cart_items
                        try (PreparedStatement ins = con.prepareStatement(
                                "INSERT INTO cart_items (cart_id, product_id, quantity) VALUES (?, ?, 1)")) {
                            ins.setInt(1, cartId);
                            ins.setInt(2, productId);
                            ins.executeUpdate();
                        }
                    }
                }
            }

            response.sendRedirect("marketplace.jsp?added=true");

        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "addToCart failed", e);
            response.sendRedirect("marketplace.jsp?error=cart");
        }
    }
}
