package Controller;

import data.dao.Database;
import model.User;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import data.untils.API;

@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Cookie[] cookies = request.getCookies();
        if (cookies != null) {
            for (Cookie c : cookies) {
                if ("remember_user".equals(c.getName())) {
                    request.setAttribute("savedUser", c.getValue());
                } else if ("remember_pass".equals(c.getName())) {
                    request.setAttribute("savedPass", c.getValue());
                }
            }
        }
        request.getRequestDispatcher("views/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String emailphone = request.getParameter("emailphone");
        String password = request.getParameter("password");
        String remember = request.getParameter("remember");

        User user = Database.getUserDao().find(emailphone, API.getMd5(password));

        if (user == null) {
            request.getSession().setAttribute("error_login", "Email/SĐT hoặc mật khẩu không chính xác!");
            response.sendRedirect("login");
        } else {
            request.getSession().setAttribute("user", user);
            request.getSession().removeAttribute("error_login");

            Cookie userCookie = new Cookie("remember_user", emailphone);
            Cookie passCookie = new Cookie("remember_pass", password);
            userCookie.setPath("/");
            passCookie.setPath("/");

            if ("on".equals(remember)) {
                int maxAge = 30 * 24 * 60 * 60; // Lưu 30 ngày
                userCookie.setMaxAge(maxAge);
                passCookie.setMaxAge(maxAge);
            } else {
                userCookie.setMaxAge(0); // Xóa cookie nếu bỏ tích
                passCookie.setMaxAge(0);
            }
            response.addCookie(userCookie);
            response.addCookie(passCookie);

            if (user.getRole() != null && user.getRole().contains("admin")) {
                response.sendRedirect("admin");
            } else {
                response.sendRedirect("home");
            }
        }
    }
}