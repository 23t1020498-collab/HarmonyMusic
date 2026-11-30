/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package data.impl;

import data.dao.UserDao;
import data.driver.MySQLDriver;
import model.User;
import java.sql.*;

/**
 *
 * @author LENOVO
 */
public class UserImpl implements UserDao {

    Connection con = MySQLDriver.getConnection();

    @Override
    public User find(String emailphone, String password) {
        String sql = "";

        if (emailphone.contains("@")) {
            sql = "SELECT * FROM users WHERE email = ? AND password = ?";
        } else {
            sql = "SELECT * FROM users WHERE phone = ? AND password = ?";
        }

        try (PreparedStatement sttm = con.prepareStatement(sql)) {
            sttm.setString(1, emailphone);
            sttm.setString(2, password);

            try (ResultSet rs = sttm.executeQuery()) {
                if (rs.next()) {
                    return new User(rs);
                }
            }

        } catch (SQLException ex) {
            ex.printStackTrace();
        }

        return null;
    }

    @Override
    public User find(String emailphone) {
        String sql = "";

        if (emailphone.contains("@")) {
            sql = "SELECT * FROM users WHERE email = ?";
        } else {
            sql = "SELECT * FROM users WHERE phone = ?";
        }

        try (PreparedStatement sttm = con.prepareStatement(sql)) {
            sttm.setString(1, emailphone);

            try (ResultSet rs = sttm.executeQuery()) {
                if (rs.next()) {
                    return new User(rs);
                }
            }

        } catch (SQLException ex) {
            ex.printStackTrace();
        }

        return null;
    }

    @Override
    public void insertUser(String name, String email, String phone, String password) {
        String sql = "INSERT INTO users (name, email, phone, password, role) VALUES (?, ?, ?, ?, 'user')";
        try {
            PreparedStatement st = con.prepareStatement(sql);
            st.setString(1, name);
            st.setString(2, email);
            st.setString(3, phone);
            st.setString(4, password);
            st.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    @Override
    public User findByEmailAndPhone(String email, String phone) {
        String sql = "SELECT * FROM users WHERE email = ? AND phone = ?";
        try (PreparedStatement sttm = con.prepareStatement(sql)) {
            sttm.setString(1, email);
            sttm.setString(2, phone);
            try (ResultSet rs = sttm.executeQuery()) {
                if (rs.next()) {
                    return new User(rs);
                }
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return null;
    }

    @Override
    public boolean updatePassword(String email, String newPassword) {
        String sql = "UPDATE users SET password = ? WHERE email = ?";
        try (PreparedStatement sttm = con.prepareStatement(sql)) {
            sttm.setString(1, newPassword);
            sttm.setString(2, email);
            return sttm.executeUpdate() > 0;
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return false;
    }
    
    
    
    @Override
    public boolean updateProfile(int id, String name, String phone) {
        String sql = "UPDATE users SET name = ?, phone = ? WHERE id = ?";
        try (PreparedStatement sttm = con.prepareStatement(sql)) {
            sttm.setString(1, name);
            sttm.setString(2, phone);
            sttm.setInt(3, id);
            return sttm.executeUpdate() > 0;
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return false;
    }

    @Override
    public boolean isPhoneExist(String phone, int excludeUserId) {
        String sql = "SELECT id FROM users WHERE phone = ? AND id != ?";
        try (PreparedStatement sttm = con.prepareStatement(sql)) {
            sttm.setString(1, phone);
            sttm.setInt(2, excludeUserId);
            try (ResultSet rs = sttm.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return false;
    }
}
