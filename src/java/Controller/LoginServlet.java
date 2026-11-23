package Controller;

import data.dao.Database;
import model.User;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import data.untils.API;

@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("views/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String emailphone = request.getParameter("emailphone");
        String password = request.getParameter("password");
        User user = Database.getUserDao().find(emailphone, API.getMd5(password));

        if (user == null) {
            request.getSession().setAttribute("error_login", "Your information is incorrect!");
            response.sendRedirect("login");
        } else {
            request.getSession().setAttribute("user", user);
            request.getSession().removeAttribute("error_login");

            if (user.getRole() != null && user.getRole().contains("admin")) {
                response.sendRedirect("admin");
            } else {
                response.sendRedirect("home");
            }
        }
    }
}