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
import model.Product;
import model.User;

@WebServlet(name = "CartServlet", urlPatterns = {"/cart"})
public class CartServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("lstCategory", Database.getCategoryDao().findAll());
        request.setAttribute("title", "Giỏ hàng của bạn");
        if (request.getParameter("clear") != null) {
            request.getSession().setAttribute("cart", new ArrayList<>());
        }
        request.getRequestDispatcher("views/cart.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        request.setAttribute("lstCategory", Database.getCategoryDao().findAll());
        String action = request.getParameter("action");

        if ("checkout".equals(action)) {
            doCheckout(request, response);
            return;
        }

        int id_product = Integer.parseInt(request.getParameter("id_product"));
        switch (action) {
            case "update":
                doUpdate(request, id_product);
                break;
            case "delete":
                doDelete(request, id_product);
                break;
        }
        response.sendRedirect("cart");
    }

    void doUpdate(HttpServletRequest request, int id_product) {
        List<Product> cart = (List<Product>) request.getSession().getAttribute("cart");
        int quantity = Integer.parseInt(request.getParameter("quantity"));
        for (Product pro : cart) {
            if (pro.getId() == id_product && quantity > 0) {
                pro.setQuantity(quantity);
                break;
            }
        }
        request.getSession().setAttribute("cart", cart);
    }

    void doDelete(HttpServletRequest request, int id_product) {
        List<Product> cart = (List<Product>) request.getSession().getAttribute("cart");
        for (Product pro : cart) {
            if (pro.getId() == id_product) {
                cart.remove(pro);
                break;
            }
        }
        request.getSession().setAttribute("cart", cart);
    }

    void doCheckout(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        User user = (User) request.getSession().getAttribute("user");
        List<Product> cart = (List<Product>) request.getSession().getAttribute("cart");

        if (user == null) {
            response.sendRedirect("login");
            return;
        }
        if (cart == null || cart.isEmpty()) {
            response.sendRedirect("cart");
            return;
        }

        String address = request.getParameter("address");
        String phone = request.getParameter("phone");
        double totalMoney = Double.parseDouble(request.getParameter("totalMoney"));

        boolean success = Database.getOrderDao().createOrder(user, cart, address, phone, totalMoney);
        if (success) {
            request.getSession().setAttribute("cart", new ArrayList<>()); // Xóa giỏ hàng sau khi đặt
            response.sendRedirect("order-history?success=1");
        } else {
            request.setAttribute("error", "Đặt hàng thất bại, vui lòng kiểm tra lại số lượng tồn kho!");
            request.getRequestDispatcher("views/cart.jsp").forward(request, response);
        }
    }
}