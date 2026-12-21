package com.farmfresh.controller;

import com.farmfresh.dao.ProductDAO;
import com.farmfresh.model.Product;
import com.farmfresh.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/deleteProduct")
public class DeleteProductServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null || (!user.hasRole("farmer") && !user.hasRole("admin"))) {
            response.sendRedirect("login.jsp");
            return;
        }

        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isBlank()) {
            response.sendRedirect("my_products.jsp");
            return;
        }

        int productId;
        try {
            productId = Integer.parseInt(idParam);
        } catch (NumberFormatException e) {
            response.sendRedirect("my_products.jsp");
            return;
        }

        ProductDAO dao = new ProductDAO();

        // Ownership check: farmers can only delete their own products
        if (user.hasRole("farmer")) {
            Product product = dao.getProductById(productId);
            if (product == null || product.getFarmerId() != user.getUserId()) {
                response.sendRedirect("my_products.jsp?error=unauthorized");
                return;
            }
        }

        dao.deleteProduct(productId);
        response.sendRedirect("my_products.jsp?deleted=true");
    }
}
