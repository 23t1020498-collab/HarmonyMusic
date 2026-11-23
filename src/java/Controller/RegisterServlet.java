
package Controller;

import data.dao.Database;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import data.untils.API;
import model.User;


@WebServlet(name = "RegisterServlet", urlPatterns = {"/register"})
public class RegisterServlet extends HttpServlet {

   
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.getRequestDispatcher("views/register.jsp").forward(request, response);
    }

   
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
            String err_email="", err_phone="", err_repassword="";
            String name = request.getParameter("name");
            String email = request.getParameter("email");
            String phone = request.getParameter("phone");
            String password = request.getParameter("password");
            String repassword = request.getParameter("repassword");
            String Email_Regex = "^[\\w-\\+]+(\\.[\\w]+)*@[\\w-]+(\\.[\\w]+)*(\\.[a-z]{2,})$";
            String Phone_Regex="^\\d{10}$";
            boolean err = false;
            
            // Kiểm tra Email
            if(!email.matches(Email_Regex)){
                err_email="Email is invalid!";
                request.getSession().setAttribute("err_email", err_email);
                err=true;
            }else{
                err_email="";
                request.getSession().removeAttribute("err_email");
            }

            // Kiểm tra Phone
            if(!phone.matches(Phone_Regex)){
                err_phone="Phone must be 10 digits!";
                request.getSession().setAttribute("err_phone", err_phone);
                err=true;
            }else{
                err_phone="";
                request.getSession().removeAttribute("err_phone");
            }

            // Kiểm tra Repassword (so sánh với password)
            if(!password.equals(repassword)){
                err_repassword="Passwords do not match!";
                request.getSession().setAttribute("err_repassword", err_repassword);
                err=true;
            }else{
                err_repassword="";
                request.getSession().removeAttribute("err_repassword");
            }

          
      if (err) {
    response.sendRedirect("register");
} else {
    if (Database.getUserDao().find(email) != null || Database.getUserDao().find(phone) != null) {
        request.getSession().setAttribute("exist_user", "User has existed in Database!");
        response.sendRedirect("register");
    } else {
        Database.getUserDao().insertUser(name, email, phone, API.getMd5(password));
        User user = Database.getUserDao().find(email);
        request.getSession().setAttribute("user", user);
        request.getSession().removeAttribute("exist_user");
        response.sendRedirect("home");
    }
}
    } 
}
