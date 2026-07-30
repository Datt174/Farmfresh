package com.farmfresh.controller;

import com.farmfresh.dao.ProductDAO;
import com.farmfresh.model.Product;
import com.farmfresh.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/addProduct")
public class AddProductServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        // Guard: only farmers may add products
        if (user == null || !user.hasRole("farmer")) {
            response.sendRedirect("login.jsp");
            return;
        }

        // ── Parse & validate form parameters ──────────────────────────────
        String name        = request.getParameter("productName");
        String category    = request.getParameter("category");
        String priceParam  = request.getParameter("price");
        String stockParam  = request.getParameter("stock");
        String description = request.getParameter("description");

        if (name == null || name.isBlank() || priceParam == null || stockParam == null) {
            request.setAttribute("error", "All fields are required.");
            request.getRequestDispatcher("add_product.jsp").forward(request, response);
            return;
        }

        double price;
        int    stock;
        try {
            price = Double.parseDouble(priceParam);
            stock = Integer.parseInt(stockParam);
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Price and stock must be valid numbers.");
            request.getRequestDispatcher("add_product.jsp").forward(request, response);
            return;
        }

        if (price <= 0 || stock < 0) {
            request.setAttribute("error", "Price must be positive and stock cannot be negative.");
            request.getRequestDispatcher("add_product.jsp").forward(request, response);
            return;
        }

        Product p = new Product(user.getUserId(), name.trim(), category, price, stock,
                                description != null ? description.trim() : "");

        ProductDAO dao = new ProductDAO();
        if (dao.addProduct(p)) {
            response.sendRedirect("my_products.jsp?added=true");
        } else {
            request.setAttribute("error", "Failed to add product. Please try again.");
            request.getRequestDispatcher("add_product.jsp").forward(request, response);
        }
    }
}
