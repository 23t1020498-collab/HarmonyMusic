package Controller;

import data.dao.Database;
import data.impl.OrderImpl;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.List;
import model.Order;
import model.User;

@WebServlet(name = "OrderHistoryServlet", urlPatterns = {"/order-history"})
public class OrderHistoryServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute("user");
        if (user == null) {
            response.sendRedirect("login");
            return;
        }
        request.setAttribute("lstCategory", Database.getCategoryDao().findAll());
        List<Order> orders = Database.getOrderDao().findByUserId(user.getId());
        request.setAttribute("orders", orders);
        request.setAttribute("title", "Lịch sử đơn hàng");
        request.getRequestDispatcher("/views/order-history.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        User user = (User) request.getSession().getAttribute("user");
        if (user == null) {
            response.sendRedirect("login");
            return;
        }

        String action = request.getParameter("action");
        int orderId = Integer.parseInt(request.getParameter("orderId"));
        String reasonSelect = request.getParameter("reasonSelect");
        String reasonDetail = request.getParameter("reasonDetail");

        String fullReason = "";
        if ("return".equals(action)) {
            if ("Khác".equals(reasonSelect)) {
                fullReason = (reasonDetail != null && !reasonDetail.trim().isEmpty()) ? reasonDetail.trim() : "Lý do khác";
            } else {
                fullReason = (reasonSelect != null ? reasonSelect : "")
                        + (reasonDetail != null && !reasonDetail.trim().isEmpty() ? " - " + reasonDetail.trim() : "");
            }
        }

        boolean ok = new OrderImpl().cancelOrReturnOrder(orderId, user.getId(), action, fullReason);
        if (ok) {
            if ("cancel".equals(action)) {
                request.getSession().setAttribute("order_msg", "Đã hủy đơn hàng #" + orderId + " thành công!");
            } else {
                request.getSession().setAttribute("order_msg", "Đã gửi yêu cầu hoàn hàng cho đơn #" + orderId + " (Lý do: " + fullReason + ").");
            }
        } else {
            request.getSession().setAttribute("order_err", "Không thể thực hiện thao tác cho đơn hàng #" + orderId + "!");
        }
        response.sendRedirect("order-history");
    }
}