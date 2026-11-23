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

@WebServlet(name = "DetailServlet", urlPatterns = {"/detail"})
public class DetailServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Lấy danh mục để hiển thị trên thanh navbar
        List<Category> lstCategory = Database.getCategoryDao().findAll();
        request.setAttribute("lstCategory", lstCategory);

        int id = 0;
        try {
            id = Integer.parseInt(request.getParameter("id"));
        } catch (Exception e) {
            response.sendRedirect("home");
            return;
        }

        Product product = Database.getProductDao().findProduct(id);
        if (product == null) {
            response.sendRedirect("home");
            return;
        }

        // Lấy thêm các sản phẩm cùng danh mục để gợi ý bên dưới
        List<Product> relatedProducts = Database.getProductDao().findByCategory(product.getId_category());

        request.setAttribute("product", product);
        request.setAttribute("relatedProducts", relatedProducts);
        request.setAttribute("title", product.getName());
        request.getRequestDispatcher("/views/detail.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Xử lý thêm nhiều số lượng từ trang chi tiết vào giỏ hàng
        int id_product = Integer.parseInt(request.getParameter("id_product"));
        int quantity = Integer.parseInt(request.getParameter("quantity"));
        if (quantity < 1) quantity = 1;

        List<Product> cart = (List<Product>) request.getSession().getAttribute("cart");
        if (cart == null) {
            cart = new ArrayList<>();
        }

        Product product = Database.getProductDao().findProduct(id_product);
        if (product != null) {
            boolean exists = false;
            for (Product item : cart) {
                if (item.getId() == id_product) {
                    item.setQuantity(item.getQuantity() + quantity);
                    exists = true;
                    break;
                }
            }
            if (!exists) {
                product.setQuantity(quantity);
                cart.add(product);
            }
        }
        request.getSession().setAttribute("cart", cart);
        response.sendRedirect("cart");
    }
}