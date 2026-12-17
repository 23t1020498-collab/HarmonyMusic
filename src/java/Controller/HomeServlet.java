package Controller;

import data.dao.Database;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.ArrayList;
import java.util.List;
import model.Category;
import model.Product;

@WebServlet(name = "HomeServlet", urlPatterns = {"/home"})
public class HomeServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        
        // 1. Lấy danh sách danh mục
        List<Category> lstCategory = Database.getCategoryDao().findAll();
        request.setAttribute("lstCategory", lstCategory);

        // 2. Xử lý lọc danh mục hoặc tìm kiếm
        String idCategoryParam = request.getParameter("id_category");
        String keyword = request.getParameter("keyword");
        List<Product> lstProduct;

        if (keyword != null && !keyword.trim().isEmpty()) {
            lstProduct = Database.getProductDao().searchByName(keyword.trim());
            request.setAttribute("keyword", keyword.trim());
        } else if (idCategoryParam != null && !idCategoryParam.isEmpty()) {
            int idCat = Integer.parseInt(idCategoryParam);
            lstProduct = Database.getProductDao().findByCategory(idCat);
            request.setAttribute("id_category", idCat);
        } else {
            lstProduct = Database.getProductDao().findAll();
        }

        request.setAttribute("lstProduct", lstProduct);
        request.setAttribute("title", "Harmony Music - Nhạc Cụ & Phụ Kiện Âm Thanh");

        // 3. Xử lý thêm vào giỏ hàng nhanh từ trang chủ
        addProductToCart(request);

        request.getRequestDispatcher("/views/home.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }

    void addProductToCart(HttpServletRequest request) {
    int id_product;
    try {
        id_product = Integer.parseInt(request.getParameter("id_product"));
    } catch (Exception e) {
        id_product = 0;
    }
    List<Product> cart = (List<Product>) request.getSession().getAttribute("cart");
    if (cart == null) {
        cart = new ArrayList<>();
    }
    if (id_product > 0) {
        Product product = Database.getProductDao().findProduct(id_product);
        if (product != null && product.getQuantity() > 0) {
            int maxStock = product.getQuantity(); // Lưu lại tồn kho thực tế
            boolean isProductInCart = false;
            
            for (Product pro : cart) {
                if (pro.getId() == id_product) {
                    // Chỉ tăng nếu số lượng trong giỏ chưa chạm mức tồn kho
                    if (pro.getQuantity() < maxStock) {
                        pro.setQuantity(pro.getQuantity() + 1);
                    }
                    isProductInCart = true;
                    break;
                }
            }
            if (!isProductInCart) {
                product.setQuantity(1); // Thêm mới thì đặt số lượng mua là 1
                cart.add(product);
            }
        }
    }
    request.getSession().setAttribute("cart", cart);
}
}