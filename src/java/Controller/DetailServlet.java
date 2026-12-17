package Controller;

import data.dao.Database;
import data.impl.ReviewImpl;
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
import model.Review;
import model.User;

@WebServlet(name = "DetailServlet", urlPatterns = {"/detail"})
public class DetailServlet extends HttpServlet {

    private final ReviewImpl reviewDao = new ReviewImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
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

        List<Product> relatedProducts = Database.getProductDao().findByCategory(product.getId_category());

        // Lấy danh sách đánh giá sản phẩm & tính điểm trung bình
        List<Review> reviews = reviewDao.findByProductId(id);
        double avgRating = 5.0;
        if (!reviews.isEmpty()) {
            int sum = 0;
            for (Review r : reviews) {
                sum += r.getRating();
            }
            avgRating = Math.round((sum * 10.0 / reviews.size())) / 10.0;
        }

        // Video YouTube review & test âm thanh tương ứng danh mục nhạc cụ
        String demoYoutubeId = getYoutubeDemoByCategory(product.getId_category());

        request.setAttribute("product", product);
        request.setAttribute("relatedProducts", relatedProducts);
        request.setAttribute("reviews", reviews);
        request.setAttribute("avgRating", avgRating);
        request.setAttribute("demoYoutubeId", demoYoutubeId);
        request.setAttribute("title", product.getName());
        request.getRequestDispatcher("/views/detail.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        // Xử lý gửi đánh giá sản phẩm
        if ("review".equals(action)) {
            User user = (User) request.getSession().getAttribute("user");
            int productId = Integer.parseInt(request.getParameter("id_product"));
            if (user == null) {
                response.sendRedirect("login");
                return;
            }
            int rating = Integer.parseInt(request.getParameter("rating"));
            String comment = request.getParameter("comment");
            if (comment != null && !comment.trim().isEmpty()) {
                reviewDao.addReview(productId, user.getId(), user.getName(), rating, comment.trim());
            }
            response.sendRedirect("detail?id=" + productId + "&reviewed=1#reviewSection");
            return;
        }

        // Xử lý thêm vào giỏ hàng
        // Xử lý thêm vào giỏ hàng
        int id_product = Integer.parseInt(request.getParameter("id_product"));
        int quantity = Integer.parseInt(request.getParameter("quantity"));
        if (quantity < 1) {
            quantity = 1;
        }

        List<Product> cart = (List<Product>) request.getSession().getAttribute("cart");
        if (cart == null) {
            cart = new ArrayList<>();
        }

        Product product = Database.getProductDao().findProduct(id_product);
        if (product != null && product.getQuantity() > 0) {
            int maxStock = product.getQuantity(); // Tồn kho thực tế trong DB
            boolean exists = false;

            for (Product item : cart) {
                if (item.getId() == id_product) {
                    int newQty = item.getQuantity() + quantity;
                    // Nếu vượt quá tồn kho thì ép về tối đa bằng tồn kho
                    item.setQuantity(Math.min(newQty, maxStock));
                    exists = true;
                    break;
                }
            }
            if (!exists) {
                product.setQuantity(Math.min(quantity, maxStock));
                cart.add(product);
            }
        }
        request.getSession().setAttribute("cart", cart);
        response.sendRedirect("cart");
    }

    private String getYoutubeDemoByCategory(int categoryId) {
        switch (categoryId) {
            case 1: // Guitar (Acoustic / Classic / Electric) - Test âm thanh đàn Guitar
                return "7gphiFVVtUI";
            case 2: // Piano & Organ - Độc tấu Piano
                return "4Tr0otuiQuU";
            case 3: // Trống & Bộ gõ - Drum Solo / Sound Test
                return "FqJdzYY_Fas";
            default: // Violin, Nhạc cụ hơi & Phụ kiện
                return "k1-TrAvp_xs";
        }
    }
}
