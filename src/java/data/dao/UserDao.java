/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Interface.java to edit this template
 */
package data.dao;

import model.User;

/**
 *
 * @author LENOVO
 */
public interface UserDao {

    public User find(String emailphone, String password);

    public User find(String emailphone);

    public void insertUser(String name, String email, String phone, String password);

    User findByEmailAndPhone(String email, String phone);

    boolean updatePassword(String email, String newPassword);
    
    
    boolean updateProfile(int id, String name, String phone);

    boolean isPhoneExist(String phone, int excludeUserId);
}
