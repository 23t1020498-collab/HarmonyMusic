package Controller;

import data.dao.Database;
import data.untils.API;
import model.User;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet(name = "ForgotPasswordServlet", urlPatterns = {"/forgot-password"})
public class ForgotPasswordServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("views/forgot-password.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = request.getParameter("email").trim();
        String phone = request.getParameter("phone").trim();
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        if (!newPassword.equals(confirmPassword)) {
            request.setAttribute("error_forgot", "Mật khẩu xác nhận không khớp!");
            request.getRequestDispatcher("views/forgot-password.jsp").forward(request, response);
            return;
        }

        User user = Database.getUserDao().findByEmailAndPhone(email, phone);
        if (user == null) {
            request.setAttribute("error_forgot", "Email và Số điện thoại không trùng khớp với tài khoản nào!");
            request.getRequestDispatcher("views/forgot-password.jsp").forward(request, response);
            return;
        }

        boolean updated = Database.getUserDao().updatePassword(email, API.getMd5(newPassword));
        if (updated) {
            request.getSession().setAttribute("success_reset", "Đặt lại mật khẩu thành công! Vui lòng đăng nhập.");
            response.sendRedirect("login");
        } else {
            request.setAttribute("error_forgot", "Có lỗi xảy ra, vui lòng thử lại sau!");
            request.getRequestDispatcher("views/forgot-password.jsp").forward(request, response);
        }
    }
}