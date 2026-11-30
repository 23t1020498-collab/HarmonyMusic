package Controller;

import data.dao.Database;
import data.untils.API;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.User;

@WebServlet(name = "ProfileServlet", urlPatterns = {"/profile"})
public class ProfileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect("login");
            return;
        }

        request.setAttribute("lstCategory", Database.getCategoryDao().findAll());
        request.getRequestDispatcher("views/profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect("login");
            return;
        }

        String action = request.getParameter("action");

        if ("update_info".equals(action)) {
            String name = request.getParameter("name") != null ? request.getParameter("name").trim() : "";
            String phone = request.getParameter("phone") != null ? request.getParameter("phone").trim() : "";

            if (name.isEmpty()) {
                session.setAttribute("profile_error", "Họ và tên không được để trống!");
            } else if (!phone.matches("^\\d{10}$")) {
                session.setAttribute("profile_error", "Số điện thoại phải gồm đúng 10 chữ số!");
            } else if (Database.getUserDao().isPhoneExist(phone, user.getId())) {
                session.setAttribute("profile_error", "Số điện thoại này đã được sử dụng bởi tài khoản khác!");
            } else {
                boolean updated = Database.getUserDao().updateProfile(user.getId(), name, phone);
                if (updated) {
                    user.setName(name);
                    user.setPhone(phone);
                    session.setAttribute("user", user);
                    session.setAttribute("profile_success", "Cập nhật thông tin cá nhân thành công!");
                } else {
                    session.setAttribute("profile_error", "Không thể cập nhật thông tin, vui lòng thử lại!");
                }
            }
        } else if ("change_password".equals(action)) {
            String currentPass = request.getParameter("currentPassword");
            String newPass = request.getParameter("newPassword");
            String confirmPass = request.getParameter("confirmPassword");

            if (currentPass == null || !API.getMd5(currentPass).equals(user.getPassword())) {
                session.setAttribute("pass_error", "Mật khẩu hiện tại không chính xác!");
            } else if (newPass == null || newPass.length() < 6) {
                session.setAttribute("pass_error", "Mật khẩu mới phải có ít nhất 6 ký tự!");
            } else if (!newPass.equals(confirmPass)) {
                session.setAttribute("pass_error", "Xác nhận mật khẩu mới không khớp!");
            } else {
                String hashedNewPass = API.getMd5(newPass);
                boolean updated = Database.getUserDao().updatePassword(user.getEmail(), hashedNewPass);
                if (updated) {
                    user.setPassword(hashedNewPass);
                    session.setAttribute("user", user);
                    session.setAttribute("pass_success", "Đổi mật khẩu thành công!");
                } else {
                    session.setAttribute("pass_error", "Lỗi hệ thống khi đổi mật khẩu!");
                }
            }
        }

        response.sendRedirect("profile");
    }
}