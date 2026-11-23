/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Interface.java to edit this template
 */
package data.dao;

import model.Product;
import java.util.List;

/**
 *
 * @author LENOVO
 */
public interface ProductDao {
    public List<Product> findAll();
    public List<Product> findAllAdmin(); // Lấy cả sản phẩm ẩn/hết hàng cho Admin
    public Product findProduct(int id_product);
    public List<Product> findByCategory(int id_category);
    public List<Product> searchByName(String keyword);
    
    // Thêm 3 hàm CRUD cho Admin
    public boolean insert(Product p);
    public boolean update(Product p);
    public boolean delete(int id);
}
