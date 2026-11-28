/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Interface.java to edit this template
 */
package data.dao;

import java.util.List;
import model.Order;
import model.OrderDetail;
import model.Product;
import model.User;

/**
 *
 * @author macbookair
 */
public interface OrderDao {
    public boolean createOrder(User user, List<Product> cart, String address, String phone, double totalMoney);
    public List<Order> findByUserId(int userId);
    public List<Order> findAll();
    public boolean updateStatus(int orderId, String status);
    public List<OrderDetail> findDetailsByOrderId(int orderId);
    boolean cancelOrReturnOrder(int orderId, int userId, String action);
    boolean adminUpdateOrderStatus(int orderId, String newStatus);
}
