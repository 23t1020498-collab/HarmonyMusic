package Controller;

import data.dao.Database;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.time.YearMonth;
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
        int quantity = 1;
        try {
            quantity = Integer.parseInt(request.getParameter("quantity"));
        } catch (NumberFormatException e) {
            quantity = 1;
        }

        // Lấy tồn kho thực tế từ Database
        Product dbProduct = Database.getProductDao().findProduct(id_product);
        if (dbProduct != null && cart != null) {
            int maxStock = dbProduct.getQuantity();
            for (Product pro : cart) {
                if (pro.getId() == id_product) {
                    if (quantity > maxStock) {
                        pro.setQuantity(maxStock);
                        request.getSession().setAttribute("cart_error",
                                "Sản phẩm \"" + pro.getName() + "\" chỉ còn tối đa " + maxStock + " chiếc trong kho!");
                    } else if (quantity > 0) {
                        pro.setQuantity(quantity);
                    }
                    break;
                }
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
        String paymentMethod = request.getParameter("paymentMethod");
        double totalMoney = Double.parseDouble(request.getParameter("totalMoney"));

        if (address == null || address.trim().isEmpty() || phone == null || !phone.trim().matches("^\\d{10}$")) {
            request.setAttribute("error", "Vui lòng nhập đầy đủ địa chỉ và số điện thoại nhận hàng hợp lệ (10 chữ số)!");
            request.getRequestDispatcher("views/cart.jsp").forward(request, response);
            return;
        }

        // Xác minh thẻ bắt buộc phía Server
        if ("CARD".equals(paymentMethod)) {
            String cardNumber = request.getParameter("cardNumber");
            String cardName = request.getParameter("cardName");
            String cardExp = request.getParameter("cardExp");
            String cardCvv = request.getParameter("cardCvv");

            String cardError = validateCreditCard(cardNumber, cardName, cardExp, cardCvv);
            if (cardError != null) {
                request.setAttribute("error", "Xác minh thẻ thất bại: " + cardError);
                request.getRequestDispatcher("views/cart.jsp").forward(request, response);
                return;
            }
        }

        // Kiểm tra lại tồn kho toàn bộ giỏ hàng trước khi chốt đơn
        for (Product item : cart) {
            Product dbProduct = Database.getProductDao().findProduct(item.getId());
            if (dbProduct == null || item.getQuantity() > dbProduct.getQuantity()) {
                int stockLeft = (dbProduct != null) ? dbProduct.getQuantity() : 0;
                request.setAttribute("error", "Sản phẩm \"" + item.getName() + "\" hiện chỉ còn " + stockLeft + " chiếc trong kho. Vui lòng cập nhật lại số lượng!");
                request.getRequestDispatcher("views/cart.jsp").forward(request, response);
                return;
            }
        }

        boolean success = Database.getOrderDao().createOrder(user, cart, address.trim(), phone.trim(), totalMoney);
        if (success) {
            request.getSession().setAttribute("cart", new ArrayList<>());
            response.sendRedirect("order-history?success=1");
        } else {
            request.setAttribute("error", "Đặt hàng thất bại, vui lòng kiểm tra lại số lượng tồn kho!");
            request.getRequestDispatcher("views/cart.jsp").forward(request, response);
        }
    }

    private String validateCreditCard(String rawNumber, String cardName, String cardExp, String cardCvv) {
        String digits = (rawNumber != null) ? rawNumber.replaceAll("\\s+", "") : "";
        String cleanName = (cardName != null) ? cardName.trim().replaceAll("\\s+", " ").toUpperCase() : "";
        String cleanExp = (cardExp != null) ? cardExp.replaceAll("\\s+", "") : "";
        String cleanCvv = (cardCvv != null) ? cardCvv.trim() : "";

        // Bộ thông tin thẻ hợp lệ duy nhất được phép thanh toán
        final String VALID_NUMBER = "4532015112830366";
        final String VALID_NAME   = "NGUYEN VAN A";
        final String VALID_EXP    = "12/29";
        final String VALID_CVV    = "123";

        if (!VALID_NUMBER.equals(digits)) {
            return "Số thẻ không chính xác!";
        }
        if (!VALID_NAME.equals(cleanName)) {
            return "Tên chủ thẻ không khớp với thẻ đăng ký!";
        }
        if (!VALID_EXP.equals(cleanExp)) {
            return "Ngày hết hạn thẻ không chính xác!";
        }
        if (!VALID_CVV.equals(cleanCvv)) {
            return "Mã CVV không chính xác!";
        }

        return null;
    }

}