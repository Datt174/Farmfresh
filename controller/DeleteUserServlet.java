/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.farmfresh.controller;

import com.farmfresh.util.DBConnection;
import com.farmfresh.model.User;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

@WebServlet("/deleteUser")
public class DeleteUserServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User admin = (session != null) ? (User) session.getAttribute("user") : null;
        if (admin == null || !admin.hasRole("admin")) {
            response.sendRedirect("login.jsp");
            return;
        }

        String idParam = request.getParameter("id");
        if (idParam == null) {
            response.sendRedirect("admin_users.jsp?error=invalid");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {
            int id = Integer.parseInt(idParam);
            if (id == admin.getUserId()) {
                response.sendRedirect("admin_users.jsp?error=self");
                return;
            }

            try (PreparedStatement ps = con.prepareStatement("DELETE FROM users WHERE user_id=?")) {
                ps.setInt(1, id);
                ps.executeUpdate();
            }
            response.sendRedirect("admin_users.jsp?deleted=true");
        } catch (NumberFormatException e) {
            response.sendRedirect("admin_users.jsp?error=invalid");
        } catch (Exception e) {
            response.sendRedirect("admin_users.jsp?error=failed");
        }
    }
}