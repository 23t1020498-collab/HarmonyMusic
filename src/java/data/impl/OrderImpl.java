/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package data.impl;

import data.dao.OrderDao;
import data.driver.MySQLDriver;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import model.Order;
import model.OrderDetail;
import model.Product;
import model.User;

/**
 *
 * @author macbookair
 */
public class OrderImpl implements OrderDao {
    Connection con = MySQLDriver.getConnection();

    @Override
    public boolean createOrder(User user, List<Product> cart, String address, String phone, double totalMoney) {
        String sqlOrder = "INSERT INTO orders (user_id, total_money, shipping_address, phone, status) VALUES (?, ?, ?, ?, 'Chờ xử lý')";
        String sqlDetail = "INSERT INTO order_details (order_id, product_id, price, quantity) VALUES (?, ?, ?, ?)";
        String sqlUpdateStock = "UPDATE products SET quantity = quantity - ? WHERE id = ? AND quantity >= ?";

        try {
            con.setAutoCommit(false); // Bắt đầu Transaction

            // 1. Lưu bảng orders và lấy ID đơn hàng vừa tạo
            PreparedStatement psOrder = con.prepareStatement(sqlOrder, Statement.RETURN_GENERATED_KEYS);
            psOrder.setInt(1, user.getId());
            psOrder.setDouble(2, totalMoney);
            psOrder.setString(3, address);
            psOrder.setString(4, phone);
            psOrder.executeUpdate();

            ResultSet rs = psOrder.getGeneratedKeys();
            int orderId = 0;
            if (rs.next()) {
                orderId = rs.getInt(1);
            }

            // 2. Lưu từng sản phẩm vào order_details & trừ tồn kho
            PreparedStatement psDetail = con.prepareStatement(sqlDetail);
            PreparedStatement psStock = con.prepareStatement(sqlUpdateStock);

            for (Product item : cart) {
                psDetail.setInt(1, orderId);
                psDetail.setInt(2, item.getId());
                psDetail.setDouble(3, item.getPrice());
                psDetail.setInt(4, item.getQuantity());
                psDetail.addBatch();

                psStock.setInt(1, item.getQuantity());
                psStock.setInt(2, item.getId());
                psStock.setInt(3, item.getQuantity());
                psStock.addBatch();
            }
            psDetail.executeBatch();
            psStock.executeBatch();

            con.commit(); // Xác nhận lưu thành công
            con.setAutoCommit(true);
            return true;
        } catch (SQLException ex) {
            try { con.rollback(); } catch (SQLException e) {}
            ex.printStackTrace();
            return false;
        }
    }

    @Override
    public List<Order> findByUserId(int userId) {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT * FROM orders WHERE user_id = ? ORDER BY order_date DESC";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new Order(
                    rs.getInt("id"), rs.getInt("user_id"), rs.getTimestamp("order_date"),
                    rs.getDouble("total_money"), rs.getString("shipping_address"),
                    rs.getString("phone"), rs.getString("status")
                ));
            }
        } catch (SQLException ex) { ex.printStackTrace(); }
        return list;
    }

    @Override
    public List<Order> findAll() {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT * FROM orders ORDER BY order_date DESC";
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new Order(
                    rs.getInt("id"), rs.getInt("user_id"), rs.getTimestamp("order_date"),
                    rs.getDouble("total_money"), rs.getString("shipping_address"),
                    rs.getString("phone"), rs.getString("status")
                ));
            }
        } catch (SQLException ex) { ex.printStackTrace(); }
        return list;
    }

    @Override
    public boolean updateStatus(int orderId, String status) {
        String sql = "UPDATE orders SET status = ? WHERE id = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, orderId);
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            ex.printStackTrace();
            return false;
        }
    }

    @Override
    public List<OrderDetail> findDetailsByOrderId(int orderId) {
        List<OrderDetail> list = new ArrayList<>();
        String sql = "SELECT od.*, p.name, p.image FROM order_details od JOIN products p ON od.product_id = p.id WHERE od.order_id = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new OrderDetail(
                    rs.getInt("id"), rs.getInt("order_id"), rs.getInt("product_id"),
                    rs.getString("name"), rs.getString("image"),
                    rs.getDouble("price"), rs.getInt("quantity")
                ));
            }
        } catch (SQLException ex) { ex.printStackTrace(); }
        return list;
    }
}
