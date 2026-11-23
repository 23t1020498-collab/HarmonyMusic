/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package data.dao;

import data.impl.Categoryimpl;
import data.impl.OrderImpl;
import data.impl.ProductImpl;
import data.impl.UserImpl;

/**
 *
 * @author LENOVO
 */
public class Database {
    public static CategoryDao getCategoryDao(){
        return new Categoryimpl();
    }
      public static ProductDao getProductDao(){
        return new ProductImpl();
    }
     
      public static UserDao getUserDao(){
        return new UserImpl();
    }
    
    public static OrderDao getOrderDao(){
        return new OrderImpl(); 
    }
}
