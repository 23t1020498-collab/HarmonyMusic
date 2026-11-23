/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package model;

import java.sql.ResultSet;
import java.sql.SQLException;

/**
 *
 * @author macbookair
 */
public class Product {
    private int id; 
    private int id_category;
    private String name; 
    private String image;
    private double price;
    private int quantity; 
    private boolean status;
    private String brand;
    private String description;

    // Constructor đầy đủ mới
    public Product(int id, int id_category, String name, String image, double price, int quantity, boolean status, String brand, String description) {
        this.id = id;
        this.id_category = id_category;
        this.name = name;
        this.image = image;
        this.price = price;
        this.quantity = quantity;
        this.status = status;
        this.brand = brand;
        this.description = description;
    }

    // Giữ lại constructor cũ để tương thích ngược
    public Product(int id, int id_category, String name, String image, double price, int quantity, boolean status) {
        this(id, id_category, name, image, price, quantity, status, "", "");
    }

    // Constructor đọc từ ResultSet (dùng cho chi tiết sản phẩm & giỏ hàng)
    public Product(ResultSet rs) throws SQLException {
        this.id = rs.getInt("id");
        this.id_category = rs.getInt("id_category");
        this.name = rs.getString("name");
        this.image = rs.getString("image");
        this.price = rs.getDouble("price");
        this.quantity = 1; // Mặc định số lượng 1 khi thêm vào giỏ
        this.status = rs.getBoolean("status");
        this.brand = rs.getString("brand");
        this.description = rs.getString("description");
    }

    public int getId() { return id; }
    public int getId_category() { return id_category; }
    public String getName() { return name; }
    public String getImage() { return image; }
    public double getPrice() { return price; }
    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }
    public boolean isStatus() { return status; }
    public String getBrand() { return brand; }
    public String getDescription() { return description; }
}
