package Controller;

import data.dao.Database;
import java.io.File;
import java.io.IOException;
import java.nio.file.Paths;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import model.Order;
import model.Product;
import model.User;

@WebServlet(urlPatterns = {"/admin"})
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2,
    maxFileSize = 1024 * 1024 * 10,
    maxRequestSize = 1024 * 1024 * 50
)
public class AdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute("user");
        if (user == null || user.getRole() == null || !user.getRole().contains("admin")) {
            response.sendRedirect("home");
            return;
        }

        String action = request.getParameter("action");
        String tab = request.getParameter("tab");
        if (tab == null) {
            tab = "products";
        }

        if ("deleteProduct".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            Database.getProductDao().delete(id);
            response.sendRedirect("admin?tab=products");
            return;
        } else if ("editProduct".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            request.setAttribute("editProduct", Database.getProductDao().findProduct(id));
            tab = "products";
        }

        List<Order> listOrder = Database.getOrderDao().findAll();
        for (Order o : listOrder) {
            o.setDetails(Database.getOrderDao().findDetailsByOrderId(o.getId()));
        }

        request.setAttribute("activeTab", tab);
        request.setAttribute("listProduct", Database.getProductDao().findAll());
        request.setAttribute("listCategory", Database.getCategoryDao().findAll());
        request.setAttribute("listOrder", listOrder);

        request.getRequestDispatcher("views/admin.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        User user = (User) request.getSession().getAttribute("user");
        if (user == null || user.getRole() == null || !user.getRole().contains("admin")) {
            response.sendRedirect("home");
            return;
        }

        String action = request.getParameter("action");

        if ("updateOrder".equals(action)) {
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            String status = request.getParameter("status");
            boolean ok = Database.getOrderDao().adminUpdateOrderStatus(orderId, status);
            if (ok) {
                request.getSession().setAttribute("admin_msg", "Đã cập nhật trạng thái đơn #" + orderId + " thành \"" + status + "\".");
            } else {
                request.getSession().setAttribute("admin_err", "Không thể thay đổi đơn #" + orderId + " (đơn đã hủy hoặc trạng thái không hợp lệ).");
            }
            response.sendRedirect("admin?tab=orders");
            return;
        }

        String idRaw = request.getParameter("id");
        String name = request.getParameter("name");
        String brand = request.getParameter("brand");
        double price = Double.parseDouble(request.getParameter("price"));
        int quantity = Integer.parseInt(request.getParameter("quantity"));
        int categoryId = Integer.parseInt(request.getParameter("category_id"));
        String description = request.getParameter("description");

        String oldImage = request.getParameter("oldImage");
        String fileName = oldImage;
        Part filePart = request.getPart("imageFile");

        if (filePart != null && filePart.getSize() > 0) {
            String submittedFileName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
            if (submittedFileName != null && !submittedFileName.isEmpty()) {
                fileName = submittedFileName;
                String uploadPath = getServletContext().getRealPath("/asset/images");
                File uploadDir = new File(uploadPath);
                if (!uploadDir.exists()) {
                    uploadDir.mkdirs();
                }
                filePart.write(uploadPath + File.separator + fileName);
            }
        }

        Product p = new Product(
                (idRaw != null && !idRaw.isEmpty()) ? Integer.parseInt(idRaw) : 0,
                categoryId, name, fileName, price, quantity, true, brand, description
        );

        if (idRaw == null || idRaw.isEmpty()) {
            Database.getProductDao().insert(p);
        } else {
            Database.getProductDao().update(p);
        }
        response.sendRedirect("admin?tab=products");
    }
}