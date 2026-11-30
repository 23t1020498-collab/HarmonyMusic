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
            con.setAutoCommit(false);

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

            con.commit();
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
                Order order = new Order(
                    rs.getInt("id"), rs.getInt("user_id"), rs.getTimestamp("order_date"),
                    rs.getDouble("total_money"), rs.getString("shipping_address"),
                    rs.getString("phone"), rs.getString("status")
                );
                try {
                    order.setReturnReason(rs.getString("return_reason"));
                } catch (SQLException ignored) {
                    order.setReturnReason(null);
                }
                order.setDetails(findDetailsByOrderId(order.getId()));
                list.add(order);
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
                Order order = new Order(
                    rs.getInt("id"), rs.getInt("user_id"), rs.getTimestamp("order_date"),
                    rs.getDouble("total_money"), rs.getString("shipping_address"),
                    rs.getString("phone"), rs.getString("status")
                );
                try {
                    order.setReturnReason(rs.getString("return_reason"));
                } catch (SQLException ignored) {
                    order.setReturnReason(null);
                }
                order.setDetails(findDetailsByOrderId(order.getId()));
                list.add(order);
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

    public boolean cancelOrReturnOrder(int orderId, int userId, String action, String reason) {
        String checkSql = "SELECT status FROM orders WHERE id = ? AND user_id = ?";
        String updateOrderSql = "UPDATE orders SET status = ? WHERE id = ? AND user_id = ?";
        String getDetailsSql = "SELECT product_id, quantity FROM order_details WHERE order_id = ?";
        String restoreStockSql = "UPDATE products SET quantity = quantity + ? WHERE id = ?";

        try {
            con.setAutoCommit(false);

            String currentStatus = null;
            try (PreparedStatement psCheck = con.prepareStatement(checkSql)) {
                psCheck.setInt(1, orderId);
                psCheck.setInt(2, userId);
                ResultSet rs = psCheck.executeQuery();
                if (rs.next()) {
                    currentStatus = rs.getString("status");
                }
            }

            if (currentStatus == null) {
                con.rollback();
                con.setAutoCommit(true);
                return false;
            }

            if ("cancel".equals(action) && "Chờ xử lý".equals(currentStatus)) {
                try (PreparedStatement psUp = con.prepareStatement(updateOrderSql)) {
                    psUp.setString(1, "Đã hủy");
                    psUp.setInt(2, orderId);
                    psUp.setInt(3, userId);
                    psUp.executeUpdate();
                }

                try (PreparedStatement psDetails = con.prepareStatement(getDetailsSql);
                     PreparedStatement psStock = con.prepareStatement(restoreStockSql)) {
                    psDetails.setInt(1, orderId);
                    ResultSet rsDetails = psDetails.executeQuery();
                    while (rsDetails.next()) {
                        psStock.setInt(1, rsDetails.getInt("quantity"));
                        psStock.setInt(2, rsDetails.getInt("product_id"));
                        psStock.addBatch();
                    }
                    psStock.executeBatch();
                }

                con.commit();
                con.setAutoCommit(true);
                return true;

            } else if ("return".equals(action) && "Đã giao".equals(currentStatus)) {
                String cleanReason = (reason != null && !reason.trim().isEmpty()) ? reason.trim() : "Không nêu rõ";
                try {
                    String updateReturnSql = "UPDATE orders SET status = 'Yêu cầu hoàn hàng', return_reason = ? WHERE id = ? AND user_id = ?";
                    try (PreparedStatement psUp = con.prepareStatement(updateReturnSql)) {
                        psUp.setString(1, cleanReason);
                        psUp.setInt(2, orderId);
                        psUp.setInt(3, userId);
                        psUp.executeUpdate();
                    }
                } catch (SQLException colEx) {
                    // Dự phòng nếu DB chưa thêm cột return_reason thì vẫn đổi trạng thái thành công
                    try (PreparedStatement psUp = con.prepareStatement(updateOrderSql)) {
                        psUp.setString(1, "Yêu cầu hoàn hàng");
                        psUp.setInt(2, orderId);
                        psUp.setInt(3, userId);
                        psUp.executeUpdate();
                    }
                }

                con.commit();
                con.setAutoCommit(true);
                return true;
            }

            con.rollback();
            con.setAutoCommit(true);
            return false;
        } catch (SQLException ex) {
            try { con.rollback(); con.setAutoCommit(true); } catch (SQLException e) {}
            ex.printStackTrace();
            return false;
        }
    }

    @Override
    public boolean cancelOrReturnOrder(int orderId, int userId, String action) {
        return cancelOrReturnOrder(orderId, userId, action, null);
    }

    @Override
    public boolean adminUpdateOrderStatus(int orderId, String newStatus) {
        String checkSql = "SELECT status FROM orders WHERE id = ?";
        String updateSql = "UPDATE orders SET status = ? WHERE id = ?";
        String getDetailsSql = "SELECT product_id, quantity FROM order_details WHERE order_id = ?";
        String restoreStockSql = "UPDATE products SET quantity = quantity + ? WHERE id = ?";

        try {
            con.setAutoCommit(false);

            String currentStatus = null;
            try (PreparedStatement psCheck = con.prepareStatement(checkSql)) {
                psCheck.setInt(1, orderId);
                ResultSet rs = psCheck.executeQuery();
                if (rs.next()) {
                    currentStatus = rs.getString("status");
                }
            }

            if (currentStatus == null || "Đã hủy".equals(currentStatus) || "Đã hoàn tiền".equals(currentStatus)) {
                con.rollback();
                con.setAutoCommit(true);
                return false;
            }

            if ("Đã hoàn tiền".equals(newStatus) && !"Yêu cầu hoàn hàng".equals(currentStatus)) {
                con.rollback();
                con.setAutoCommit(true);
                return false;
            }

            try (PreparedStatement psUp = con.prepareStatement(updateSql)) {
                psUp.setString(1, newStatus);
                psUp.setInt(2, orderId);
                psUp.executeUpdate();
            }

            if ("Đã hoàn tiền".equals(newStatus) || "Đã hủy".equals(newStatus)) {
                try (PreparedStatement psDetails = con.prepareStatement(getDetailsSql);
                     PreparedStatement psStock = con.prepareStatement(restoreStockSql)) {
                    psDetails.setInt(1, orderId);
                    ResultSet rsDetails = psDetails.executeQuery();
                    while (rsDetails.next()) {
                        psStock.setInt(1, rsDetails.getInt("quantity"));
                        psStock.setInt(2, rsDetails.getInt("product_id"));
                        psStock.addBatch();
                    }
                    psStock.executeBatch();
                }
            }

            con.commit();
            con.setAutoCommit(true);
            return true;
        } catch (SQLException ex) {
            try { con.rollback(); con.setAutoCommit(true); } catch (SQLException e) {}
            ex.printStackTrace();
            return false;
        }
    }
}