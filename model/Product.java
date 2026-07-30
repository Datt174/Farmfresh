package com.farmfresh.model;

import java.io.Serializable;

/**
 * Represents a farm product listed on the marketplace.
 */
public class Product implements Serializable {

    private static final long serialVersionUID = 1L;

    private int    productId;
    private int    farmerId;
    private String productName;
    private String category;
    private double price;
    private int    stock;
    private String description;

    // ── Constructors ──────────────────────────────────────────────────────────

    public Product() {}

    public Product(int farmerId, String productName, String category,
                   double price, int stock, String description) {
        this.farmerId    = farmerId;
        this.productName = productName;
        this.category    = category;
        this.price       = price;
        this.stock       = stock;
        this.description = description;
    }

    // ── Getters & Setters ─────────────────────────────────────────────────────

    public int getProductId()                  { return productId; }
    public void setProductId(int productId)    { this.productId = productId; }

    public int getFarmerId()                   { return farmerId; }
    public void setFarmerId(int farmerId)      { this.farmerId = farmerId; }

    public String getProductName()                       { return productName; }
    public void setProductName(String productName)       { this.productName = productName; }

    public String getCategory()                { return category; }
    public void setCategory(String category)   { this.category = category; }

    public double getPrice()                   { return price; }
    public void setPrice(double price)         { this.price = price; }

    public int getStock()                      { return stock; }
    public void setStock(int stock)            { this.stock = stock; }

    public String getDescription()                     { return description; }
    public void setDescription(String description)     { this.description = description; }

    // ── Helpers ───────────────────────────────────────────────────────────────

    /** Returns true when at least 1 unit is available. */
    public boolean isInStock() {
        return stock > 0;
    }

    @Override
    public String toString() {
        return "Product{productId=" + productId
               + ", productName='" + productName + "'"
               + ", category='" + category + "'"
               + ", price=" + price
               + ", stock=" + stock + "}";
    }
}
