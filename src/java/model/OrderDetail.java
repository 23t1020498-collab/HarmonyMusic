/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package model;

/**
 *
 * @author macbookair
 */
public class OrderDetail {
    private int id;
    private int orderId;
    private int productId;
    private String productName;
    private String productImage;
    private double price;
    private int quantity;

    public OrderDetail(int id, int orderId, int productId, String productName, String productImage, double price, int quantity) {
        this.id = id;
        this.orderId = orderId;
        this.productId = productId;
        this.productName = productName;
        this.productImage = productImage;
        this.price = price;
        this.quantity = quantity;
    }

    public int getId() { return id; }
    public int getOrderId() { return orderId; }
    public int getProductId() { return productId; }
    public String getProductName() { return productName; }
    public String getProductImage() { return productImage; }
    public double getPrice() { return price; }
    public int getQuantity() { return quantity; }
}
