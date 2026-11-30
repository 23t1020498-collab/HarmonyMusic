/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package model;

import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

/**
 *
 * @author macbookair
 */
public class Order {
    private int id;
    private int userId;
    private Timestamp orderDate;
    private double totalMoney;
    private String shippingAddress;
    private String phone;
    private String status;
    private String returnReason;
    private List<OrderDetail> details = new ArrayList<>();

    public Order(int id, int userId, Timestamp orderDate, double totalMoney, String shippingAddress, String phone, String status) {
        this.id = id;
        this.userId = userId;
        this.orderDate = orderDate;
        this.totalMoney = totalMoney;
        this.shippingAddress = shippingAddress;
        this.phone = phone;
        this.status = status;
    }

    public int getId() { return id; }
    public int getUserId() { return userId; }
    public Timestamp getOrderDate() { return orderDate; }
    public double getTotalMoney() { return totalMoney; }
    public String getShippingAddress() { return shippingAddress; }
    public String getPhone() { return phone; }
    public String getStatus() { return status; }

    public String getReturnReason() { return returnReason; }
    public void setReturnReason(String returnReason) { this.returnReason = returnReason; }

    public List<OrderDetail> getDetails() { return details; }
    public void setDetails(List<OrderDetail> details) { this.details = details; }
}