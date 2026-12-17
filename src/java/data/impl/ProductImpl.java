/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package data.impl;

import data.dao.ProductDao;
import data.driver.MySQLDriver;
import java.util.logging.Level;
import java.util.logging.Logger;
import model.Product;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 *
 * @author LENOVO
 */
public class ProductImpl implements ProductDao {

    Connection con = MySQLDriver.getConnection();

    // Hàm dùng chung để map dữ liệu từ ResultSet sang Product
    private Product mapRow(ResultSet rs) throws SQLException {
        return new Product(
                rs.getInt("id"),
                rs.getInt("id_category"),
                rs.getString("name"),
                rs.getString("image"),
                rs.getDouble("price"),
                rs.getInt("quantity"),
                rs.getBoolean("status"),
                rs.getString("brand"),
                rs.getString("description")
        );
    }

    @Override
    public List<Product> findAll() {
        List<Product> lstProduct = new ArrayList<>();
        String sql = "SELECT * FROM products WHERE status = 1";
        try (PreparedStatement stmt = con.prepareStatement(sql); ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                lstProduct.add(mapRow(rs));
            }
        } catch (SQLException ex) {
            Logger.getLogger(ProductImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
        return lstProduct;
    }

    @Override
    public Product findProduct(int id_product) {
        String sql = "SELECT * FROM products WHERE id = ?";
        try (PreparedStatement sttm = con.prepareStatement(sql)) {
            sttm.setInt(1, id_product);
            try (ResultSet rs = sttm.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs); // Sửa new Product(rs) thành mapRow(rs)
                }
            }
        } catch (SQLException ex) {
            Logger.getLogger(ProductImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
        return null;
    }

    @Override
    public List<Product> findByCategory(int id_category) {
        List<Product> lstProduct = new ArrayList<>();
        String sql = "SELECT * FROM products WHERE id_category = ? AND status = 1";
        try (PreparedStatement stmt = con.prepareStatement(sql)) {
            stmt.setInt(1, id_category);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    lstProduct.add(mapRow(rs));
                }
            }
        } catch (SQLException ex) {
            Logger.getLogger(ProductImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
        return lstProduct;
    }

    @Override
    public List<Product> searchByName(String keyword) {
        List<Product> lstProduct = new ArrayList<>();
        String sql = "SELECT * FROM products WHERE (name LIKE ? OR brand LIKE ?) AND status = 1";
        try (PreparedStatement stmt = con.prepareStatement(sql)) {
            String query = "%" + keyword + "%";
            stmt.setString(1, query);
            stmt.setString(2, query);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    lstProduct.add(mapRow(rs));
                }
            }
        } catch (SQLException ex) {
            Logger.getLogger(ProductImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
        return lstProduct;
    }

    @Override
    public List<Product> findAllAdmin() {
        List<Product> lstProduct = new ArrayList<>();
        String sql = "SELECT * FROM products ORDER BY id DESC";
        try (PreparedStatement stmt = con.prepareStatement(sql); ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                lstProduct.add(mapRow(rs));
            }
        } catch (SQLException ex) {
            Logger.getLogger(ProductImpl.class.getName()).log(Level.SEVERE, null, ex);
        }
        return lstProduct;
    }

    @Override
    public boolean insert(Product p) {
        String sql = "INSERT INTO products (id_category, name, image, price, quantity, status, brand, description) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, p.getId_category());
            ps.setString(2, p.getName());
            ps.setString(3, p.getImage());
            ps.setDouble(4, p.getPrice());
            ps.setInt(5, p.getQuantity());
            ps.setBoolean(6, p.isStatus());
            ps.setString(7, p.getBrand());
            ps.setString(8, p.getDescription());
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            ex.printStackTrace();
            return false;
        }
    }

    @Override
    public boolean update(Product p) {
        String sql = "UPDATE products SET id_category=?, name=?, image=?, price=?, quantity=?, status=?, brand=?, description=? WHERE id=?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, p.getId_category());
            ps.setString(2, p.getName());
            ps.setString(3, p.getImage());
            ps.setDouble(4, p.getPrice());
            ps.setInt(5, p.getQuantity());
            ps.setBoolean(6, p.isStatus());
            ps.setString(7, p.getBrand());
            ps.setString(8, p.getDescription());
            ps.setInt(9, p.getId());
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            ex.printStackTrace();
            return false;
        }
    }

    @Override
    public boolean delete(int id) {
        String sql = "DELETE FROM products WHERE id = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            ex.printStackTrace();
            return false;
        }
    }

}
