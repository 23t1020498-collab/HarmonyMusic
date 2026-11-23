<%@page contentType="text/html" pageEncoding="UTF-8"%>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
<%@taglib prefix="c" uri="jakarta.tags.core" %>


<div class="register-bg-wrapper">
    <div class="glass-register-box">
        <h2>Đăng Ký Tài Khoản</h2>

        <c:if test="${not empty exist_user}">
            <div class="alert alert-danger py-2 small fw-bold mb-3">
                <i class="fa-solid fa-circle-exclamation me-1"></i> ${exist_user}
            </div>
            <c:remove var="exist_user" scope="session"/>
            <c:remove var="exist_user" scope="request"/>
        </c:if>

        <form action="register" method="post">
            <!-- Họ và tên -->
            <div class="glass-field-group">
                <div class="glass-field">
                    <span class="icon fa-solid fa-user"></span>
                    <input type="text" name="name" required placeholder="Họ và tên của bạn">
                </div>
                <span class="err-msg">${err_name}</span>
            </div>

            <!-- Email -->
            <div class="glass-field-group">
                <div class="glass-field">
                    <span class="icon fa-solid fa-envelope"></span>
                    <input type="text" name="email" required placeholder="Địa chỉ Email">
                </div>
                <span class="err-msg">${err_email}</span>
            </div>

            <!-- Số điện thoại -->
            <div class="glass-field-group">
                <div class="glass-field">
                    <span class="icon fa-solid fa-phone"></span>
                    <input type="text" name="phone" required placeholder="Số điện thoại">
                </div>
                <span class="err-msg">${err_phone}</span>
            </div>

            <!-- Mật khẩu -->
            <div class="glass-field-group">
                <div class="glass-field">
                    <span class="icon fa-solid fa-lock"></span>
                    <input type="password" name="password" class="glass-pass-input" required placeholder="Mật khẩu">
                    <span class="glass-show-btn" onclick="togglePass(this)">SHOW</span>
                </div>
            </div>

            <!-- Nhập lại mật khẩu -->
            <div class="glass-field-group">
                <div class="glass-field">
                    <span class="icon fa-solid fa-key"></span>
                    <input type="password" id="repassword" name="repassword" class="glass-pass-input" required placeholder="Nhập lại mật khẩu">
                    <span class="glass-show-btn" onclick="togglePass(this)">SHOW</span>
                </div>
                <span class="err-msg">${err_repassword}</span>
            </div>

            <!-- Điều khoản -->
            <div class="form-check d-flex justify-content-center mb-3 text-light small">
                <input class="form-check-input me-2" type="checkbox" id="agreeTerms" required>
                <label class="form-check-label" for="agreeTerms">
                    Tôi đồng ý với <a href="#!" class="text-warning text-decoration-none">Điều khoản dịch vụ</a>
                </label>
            </div>

            <button type="submit" class="glass-submit-btn">ĐĂNG KÝ</button>

            <div class="social-divider"><span>HOẶC TIẾP TỤC VỚI</span></div>

            <div class="social-btn-group">
                <button type="button" class="btn-social-login btn-google-login" onclick="openSocialAuth('Google')">
                    <img src="https://www.svgrepo.com/show/475656/google-color.svg" width="18" height="18" alt="Google">
                    <span>Google</span>
                </button>
                <button type="button" class="btn-social-login btn-facebook-login" onclick="openSocialAuth('Facebook')">
                    <i class="fa-brands fa-facebook fs-5"></i>
                    <span>Facebook</span>
                </button>
            </div>

            <p class="small text-light mt-3 mb-0">
                Đã có tài khoản? <a href="login" class="text-warning fw-bold text-decoration-none">Đăng nhập ngay</a>
            </p>
        </form>
    </div>
</div>

