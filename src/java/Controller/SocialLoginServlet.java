package Controller;

import data.dao.UserDao;
import data.impl.UserImpl; // Đổi lại nếu lớp triển khai UserDao của bạn có tên khác
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(name = "SocialLoginServlet", urlPatterns = {"/social-login"})
public class SocialLoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String name = request.getParameter("socialName");
        String email = request.getParameter("socialEmail");

        UserDao userDao = new UserImpl();
        // Tìm user theo email bằng hàm find(String emailphone) sẵn có
        User user = userDao.find(email);

        // Nếu chưa có tài khoản thì tự động đăng ký mới vào Database
        if (user == null) {
            userDao.insertUser(name, email, "0900000000", "OAUTH_SOCIAL_USER");
            user = userDao.find(email);
        }

        // Lưu user vào Session và chuyển về trang chủ
        request.getSession().setAttribute("user", user);
        response.sendRedirect(request.getContextPath() + "/home");
    }
}