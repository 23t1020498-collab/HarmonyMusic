<%-- 
    Document   : _forgot-password
    Created on : 28 thg 11, 2026, 14:15:51
    Author     : macbookair
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">

<div class="login-bg-wrapper">
    <div class="glass-login-box">
        <h2>Quên Mật Khẩu</h2>
        <p class="small text-light mb-3">Nhập đúng Email và Số điện thoại đã đăng ký để đặt lại mật khẩu mới</p>

        <div class="text-danger fw-bold mb-3">${error_forgot}</div>

        <form action="forgot-password" method="post">
            <div class="glass-field">
                <span class="icon fa-solid fa-envelope"></span>
                <input type="email" name="email" required placeholder="Email đã đăng ký">
            </div>

            <div class="glass-field">
                <span class="icon fa-solid fa-phone"></span>
                <input type="text" name="phone" required placeholder="Số điện thoại đã đăng ký">
            </div>

            <div class="glass-field">
                <span class="icon fa-solid fa-lock"></span>
                <input type="password" name="newPassword" class="glass-pass-input" required placeholder="Mật khẩu mới">
            </div>

            <div class="glass-field">
                <span class="icon fa-solid fa-shield-halved"></span>
                <input type="password" name="confirmPassword" class="glass-pass-input" required placeholder="Nhập lại mật khẩu mới">
            </div>

            <button type="submit" class="glass-submit-btn">ĐẶT LẠI MẬT KHẨU</button>

            <p class="small text-light mt-3 mb-0">
                Đã nhớ ra mật khẩu? <a href="login" class="text-warning fw-bold text-decoration-none">Quay lại đăng nhập</a>
            </p>
        </form>
    </div>
</div>