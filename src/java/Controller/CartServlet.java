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
        if (rawNumber == null) return "Vui lòng nhập số thẻ!";
        String digits = rawNumber.replaceAll("\\s+", "");

        boolean isAmex = digits.startsWith("34") || digits.startsWith("37");
        boolean isVisa = digits.startsWith("4");
        boolean isMaster = digits.matches("^(5[1-5]|222[1-9]|22[3-9]|2[3-6]|27[01]|2720).*");
        boolean isDiscover = digits.matches("^(6011|65|64[4-9]).*");

        if (!(isAmex || isVisa || isMaster || isDiscover)) {
            return "Thẻ không thuộc hệ thống Visa, Mastercard, Discover hoặc Amex!";
        }
        int expectedLen = isAmex ? 15 : 16;
        if (digits.length() != expectedLen || !passesLuhnCheck(digits)) {
            return "Số thẻ không hợp lệ!";
        }
        if (cardName == null || cardName.trim().length() < 3 || !cardName.trim().matches("^[a-zA-Z\\s]+$")) {
            return "Tên chủ thẻ phải viết không dấu và tối thiểu 3 ký tự!";
        }
        if (cardExp == null) return "Vui lòng nhập ngày hết hạn thẻ!";
        String cleanExp = cardExp.replaceAll("\\s+", "");
        if (!cleanExp.matches("^(0[1-9]|1[0-2])/\\d{2}$")) {
            return "Ngày hết hạn phải đúng định dạng MM / YY!";
        }
        String[] parts = cleanExp.split("/");
        int mm = Integer.parseInt(parts[0]);
        int yy = 2000 + Integer.parseInt(parts[1]);
        if (YearMonth.of(yy, mm).isBefore(YearMonth.now())) {
            return "Thẻ thanh toán đã hết hạn!";
        }
        int expectedCvv = isAmex ? 4 : 3;
        if (cardCvv == null || !cardCvv.matches("^\\d{" + expectedCvv + "}$")) {
            return "Mã CVV phải gồm đúng " + expectedCvv + " chữ số!";
        }
        return null;
    }

    private boolean passesLuhnCheck(String digits) {
        int sum = 0;
        boolean alternate = false;
        for (int i = digits.length() - 1; i >= 0; i--) {
            int n = digits.charAt(i) - '0';
            if (alternate) {
                n *= 2;
                if (n > 9) n -= 9;
            }
            sum += n;
            alternate = !alternate;
        }
        return (sum % 10 == 0);
    }
}