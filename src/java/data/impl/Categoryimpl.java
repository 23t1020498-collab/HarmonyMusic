/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package data.impl;


import data.dao.CategoryDao;
import data.driver.MySQLDriver;
import java.util.List;
import model.Category;
import java.util.ArrayList;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 *
 * @author LENOVO
 */
public class Categoryimpl implements CategoryDao{
    Connection con = MySQLDriver.getConnection();
    public List<Category> findAll(){
        List<Category> lstCategory = new ArrayList<>(); 
        String sql = "SELECT id, name FROM categories";
        try{
            PreparedStatement stmt = con.prepareStatement(sql); 
            ResultSet rs = stmt.executeQuery(); 
            while(rs.next()){
                int id = rs.getInt("id"); 
                String name = rs.getString("name"); 
                lstCategory.add(new Category(id, name)); 
            }
        } catch (SQLException ex){
            System.getLogger(Categoryimpl.class.getName()).log(System.Logger.Level.ERROR, (String) null, ex);
        }
        return lstCategory;
    }
    
    @Override
    public boolean insert(String name){
        return true; 
    }
    @Override
    public boolean delete (int id){
        return true; 
    }
    @Override
    public boolean update(String newName, int id){
        return true; 
    } 
    @Override
  public Category find(int id) {
    return null;
}
}
