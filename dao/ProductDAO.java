package com.farmfresh.dao;

import com.farmfresh.model.Product;
import com.farmfresh.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Data Access Object for {@link Product} entities.
 */
public class ProductDAO {

    private static final Logger LOGGER = Logger.getLogger(ProductDAO.class.getName());
    private final Connection con;

    public ProductDAO() {
        this.con = DBConnection.getConnection();
    }

    // ── Add product ───────────────────────────────────────────────────────────

    public boolean addProduct(Product p) {
        String sql = "INSERT INTO products(farmer_id, product_name, category, price, stock, description) "
                   + "VALUES(?,?,?,?,?,?)";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, p.getFarmerId());
            ps.setString(2, p.getProductName());
            ps.setString(3, p.getCategory());
            ps.setDouble(4, p.getPrice());
            ps.setInt(5, p.getStock());
            ps.setString(6, p.getDescription());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "addProduct failed: " + p, e);
            return false;
        }
    }

    // ── Get products by farmer ────────────────────────────────────────────────

    public List<Product> getProductsByFarmer(int farmerId) {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM products WHERE farmer_id = ? ORDER BY product_name";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, farmerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "getProductsByFarmer failed for farmerId: " + farmerId, e);
        }
        return list;
    }

    // ── Get all products (marketplace) ───────────────────────────────────────

    public List<Product> getAllProducts() {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM products ORDER BY product_name";
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "getAllProducts failed.", e);
        }
        return list;
    }

    // ── Search products by name or category ──────────────────────────────────

    /**
     * Returns products whose name or category contains {@code keyword}
     * (case-insensitive).
     */
    public List<Product> searchProducts(String keyword) {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM products "
                   + "WHERE LOWER(product_name) LIKE ? OR LOWER(category) LIKE ? "
                   + "ORDER BY product_name";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            String pattern = "%" + keyword.toLowerCase() + "%";
            ps.setString(1, pattern);
            ps.setString(2, pattern);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "searchProducts failed for keyword: " + keyword, e);
        }
        return list;
    }

    // ── Get product by ID ─────────────────────────────────────────────────────

    public Product getProductById(int id) {
        String sql = "SELECT * FROM products WHERE product_id = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "getProductById failed for id: " + id, e);
        }
        return null;
    }

    // ── Update product ────────────────────────────────────────────────────────

    public boolean updateProduct(Product p) {
        String sql = "UPDATE products SET product_name=?, category=?, price=?, "
                   + "stock=?, description=? WHERE product_id=?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, p.getProductName());
            ps.setString(2, p.getCategory());
            ps.setDouble(3, p.getPrice());
            ps.setInt(4, p.getStock());
            ps.setString(5, p.getDescription());
            ps.setInt(6, p.getProductId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "updateProduct failed: " + p, e);
            return false;
        }
    }

    // ── Delete product ────────────────────────────────────────────────────────

    public boolean deleteProduct(int productId) {
        String sql = "DELETE FROM products WHERE product_id = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, productId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "deleteProduct failed for id: " + productId, e);
            return false;
        }
    }

    // ── Reduce stock after order ──────────────────────────────────────────────

    /**
     * Decrements product stock by {@code qty}.  Returns {@code false} if
     * insufficient stock is available.
     */
    public boolean reduceStock(int productId, int qty) {
        String sql = "UPDATE products SET stock = stock - ? "
                   + "WHERE product_id = ? AND stock >= ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, qty);
            ps.setInt(2, productId);
            ps.setInt(3, qty);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "reduceStock failed for productId: " + productId, e);
            return false;
        }
    }

    // ── Row mapper ────────────────────────────────────────────────────────────

    private Product mapRow(ResultSet rs) throws SQLException {
        Product p = new Product();
        p.setProductId(rs.getInt("product_id"));
        p.setFarmerId(rs.getInt("farmer_id"));
        p.setProductName(rs.getString("product_name"));
        p.setCategory(rs.getString("category"));
        p.setPrice(rs.getDouble("price"));
        p.setStock(rs.getInt("stock"));
        p.setDescription(rs.getString("description"));
        return p;
    }
}
