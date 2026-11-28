<%@page contentType="text/html" pageEncoding="UTF-8"%>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">

<div class="login-bg-wrapper">
    <div class="glass-login-box">
        <h2>Đăng Nhập</h2>

        <div class="text-danger fw-bold mb-3">${error_login}</div>
        <div class="text-success fw-bold mb-3">${success_reset}</div>
        <% session.removeAttribute("error_login"); session.removeAttribute("success_reset"); %>

        <form action="login" method="post">
            <div class="glass-field">
                <span class="icon fa-solid fa-user"></span>
                <input type="text" name="emailphone" value="${savedUser}" required placeholder="Email hoặc Số điện thoại">
            </div>

            <div class="glass-field">
                <span class="icon fa-solid fa-lock"></span>
                <input type="password" name="password" value="${savedPass}" class="glass-pass-input" required placeholder="Mật khẩu">
                <span class="glass-show-btn">SHOW</span>
            </div>

            <div class="d-flex justify-content-between align-items-center mb-3 text-light small">
                <div class="form-check">
                    <input class="form-check-input" type="checkbox" name="remember" id="rememberMe" ${not empty savedUser ? 'checked' : ''}>
                    <label class="form-check-label" for="rememberMe">Ghi nhớ đăng nhập</label>
                </div>
                <a href="forgot-password" class="text-warning text-decoration-none">Quên mật khẩu?</a>
            </div>

            <button type="submit" class="glass-submit-btn">ĐĂNG NHẬP</button>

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
                Chưa có tài khoản? <a href="register" class="text-warning fw-bold text-decoration-none">Đăng ký ngay</a>
            </p>
        </form>
    </div>
</div>