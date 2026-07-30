package com.farmfresh.controller;

import com.farmfresh.model.User;
import com.farmfresh.util.DBConnection;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/removeFromCart")
public class RemoveFromCartServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(RemoveFromCartServlet.class.getName());

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) { response.sendRedirect("login.jsp"); return; }

        try {
            // id here is cart_item_id (from cart_items table)
            int cartItemId = Integer.parseInt(request.getParameter("id"));
            Connection con = DBConnection.getConnection();

            try (PreparedStatement ps = con.prepareStatement(
                    "DELETE FROM cart_items WHERE cart_item_id = ?")) {
                ps.setInt(1, cartItemId);
                ps.executeUpdate();
            }

            response.sendRedirect("cart.jsp");

        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "removeFromCart failed", e);
            response.sendRedirect("cart.jsp");
        }
    }
}
