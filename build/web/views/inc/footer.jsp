<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!-- Đảm bảo FontAwesome luôn hoạt động ở mọi trang -->
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css"/>

<footer class="text-white pt-5 pb-4 mt-5" style="background-color: #0b1120; border-top: 2px solid #f59e0b;">
    <div class="container text-center text-md-start">
        <div class="row g-4">
            <!-- Cột 1: Thương hiệu -->
            <div class="col-md-4 col-lg-4 mx-auto">
                <h5 class="text-uppercase fw-bold mb-3 d-flex align-items-center justify-content-center justify-content-md-start gap-2">
                    <span class="bg-warning text-dark rounded-circle d-inline-flex align-items-center justify-content-center" style="width: 32px; height: 32px;">
                        <i class="fa-solid fa-guitar fs-6"></i>
                    </span>
                    <span>HARMONY <span class="text-warning">MUSIC</span></span>
                </h5>
                <p class="text-light opacity-75 small lh-lg">
                    Hệ thống phân phối nhạc cụ chính hãng hàng đầu. Nơi kết nối đam mê âm nhạc với những cây đàn và thiết bị phòng thu chất lượng nhất.
                </p>
                <div class="d-flex gap-2 justify-content-center justify-content-md-start mt-3">
                    <a href="#!" class="btn btn-outline-secondary btn-sm rounded-circle text-white" style="width: 36px; height: 36px;"><i class="fa-brands fa-facebook-f"></i></a>
                    <a href="#!" class="btn btn-outline-secondary btn-sm rounded-circle text-white" style="width: 36px; height: 36px;"><i class="fa-brands fa-youtube"></i></a>
                    <a href="#!" class="btn btn-outline-secondary btn-sm rounded-circle text-white" style="width: 36px; height: 36px;"><i class="fa-brands fa-instagram"></i></a>
                    <a href="#!" class="btn btn-outline-secondary btn-sm rounded-circle text-white" style="width: 36px; height: 36px;"><i class="fa-brands fa-tiktok"></i></a>
                </div>
            </div>

            <!-- Cột 2: Danh mục động từ Database -->
            <div class="col-md-3 col-lg-3 mx-auto">
                <h6 class="text-uppercase fw-bold text-warning mb-3">Danh mục nhạc cụ</h6>
                <ul class="list-unstyled small lh-lg">
                    <c:forEach var="cat" items="${lstCategory}">
                        <li>
                            <a href="home?id_category=${cat.id}#san-pham" class="text-light opacity-75 text-decoration-none">
                                <i class="fa-solid fa-angle-right text-warning me-1"></i> ${cat.name}
                            </a>
                        </li>
                    </c:forEach>
                </ul>
            </div>

            <!-- Cột 3: Liên hệ -->
            <div class="col-md-4 col-lg-4 mx-auto">
                <h6 class="text-uppercase fw-bold text-warning mb-3">Liên hệ Showroom</h6>
                <ul class="list-unstyled small text-light opacity-75 lh-lg">
                    <li><i class="fa-solid fa-location-dot text-warning me-2"></i> 77 Nguyễn Huệ, TP. Huế</li>
                    <li><i class="fa-solid fa-envelope text-warning me-2"></i> support@harmonymusic.vn</li>
                    <li><i class="fa-solid fa-phone text-warning me-2"></i> 0905 123 456</li>
                    <li><i class="fa-solid fa-clock text-warning me-2"></i> 08:00 - 21:30 (Tất cả các ngày trong tuần)</li>
                </ul>
            </div>
        </div>

        <hr class="my-4 border-secondary">
        <div class="text-center small text-light opacity-50">
            © 2026 <strong>HARMONY MUSIC</strong>. Bản quyền thuộc về Hệ thống Phân phối Nhạc cụ Chính hãng.
        </div>
    </div>
</footer>

<!-- Nút mở Chatbot -->
<button class="harmony-chat-btn" onclick="toggleHarmonyChat()" title="Tư vấn nhạc cụ trực tuyến">
    <i class="fa-solid fa-robot"></i>
</button>

<!-- Cửa sổ Chatbot -->
<div class="harmony-chat-box" id="harmonyChatBox">
    <div class="harmony-chat-header">
        <div class="d-flex align-items-center gap-2">
            <span class="bg-warning text-dark rounded-circle d-inline-flex align-items-center justify-content-center" style="width: 34px; height: 34px;">
                <i class="fa-solid fa-headphones"></i>
            </span>
            <div>
                <div class="fw-bold small">Trợ lý Harmony AI</div>
                <div class="text-success" style="font-size: 11px;"><i class="fa-solid fa-circle me-1" style="font-size: 7px;"></i>Đang trực tuyến</div>
            </div>
        </div>
        <button type="button" class="btn-close btn-close-white btn-sm" onclick="toggleHarmonyChat()"></button>
    </div>

    <div class="harmony-chat-body" id="harmonyChatBody">
        <div class="chat-msg-bot">
            Xin chào <strong>${user != null ? user.name : 'bạn'}</strong>! 👋 Mình là trợ lý ảo của <strong>Harmony Music</strong>. Bạn đang tìm đàn Guitar, Piano, Trống hay cần tư vấn mức giá nào ạ?
        </div>
    </div>

    <!-- Câu hỏi gợi ý nhanh -->
    <div class="chat-quick-replies">
        <span class="chat-chip" onclick="sendQuickChat('Tư vấn Guitar cho người mới')">🎸 Guitar người mới</span>
        <span class="chat-chip" onclick="sendQuickChat('Đàn Piano & Keyboard')">🎹 Tư vấn Piano</span>
        <span class="chat-chip" onclick="sendQuickChat('Các hình thức thanh toán')">💳 Thanh toán</span>
        <span class="chat-chip" onclick="sendQuickChat('Bảo hành & Giao hàng')">🚚 Bảo hành & Ship</span>
    </div>

    <!-- Ô nhập tin nhắn -->
    <form onsubmit="handleUserChat(event)" class="d-flex border-top p-2 bg-white">
        <input type="text" id="harmonyChatInput" class="form-control form-control-sm border-0 shadow-none" placeholder="Nhập câu hỏi của bạn...">
        <button type="submit" class="btn btn-warning btn-sm rounded-pill px-3 fw-bold text-dark">
            <i class="fa-solid fa-paper-plane"></i>
        </button>
    </form>
</div>

<!-- Modal Giả lập Đăng nhập Google / Facebook -->
<div class="modal fade" id="socialAuthModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered" style="max-width: 390px;">
        <div class="modal-content rounded-4 border-0 shadow-lg p-3">
            <div class="modal-header border-0 pb-1">
                <h6 class="modal-title fw-bold d-flex align-items-center gap-2" id="socialModalTitle">
                    Đăng nhập bằng Google
                </h6>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <p class="small text-muted mb-3">Chọn tài khoản để tiếp tục truy cập <strong>Harmony Music</strong>:</p>

                <!-- Form ẩn gửi thông tin tài khoản về Servlet -->
                <form id="socialLoginForm" action="social-login" method="post">
                    <input type="hidden" name="provider" id="socialProviderInput" value="Google">
                    <input type="hidden" name="socialName" id="socialNameInput">
                    <input type="hidden" name="socialEmail" id="socialEmailInput">

                    <!-- Tài khoản mẫu 1 -->
                    <button type="button" onclick="submitSocialAccount('Nguyễn Văn Thành', 'thanh.harmony@gmail.com')" 
                            class="btn btn-outline-secondary w-100 text-start d-flex align-items-center gap-3 p-2 mb-2 rounded-3">
                        <span class="bg-warning text-dark fw-bold rounded-circle d-flex align-items-center justify-content-center" style="width: 38px; height: 38px;">T</span>
                        <div>
                            <div class="fw-bold text-dark small">Nguyễn Văn Thành</div>
                            <div class="text-muted" style="font-size: 12px;">thanh.harmony@gmail.com</div>
                        </div>
                    </button>

                    <!-- Hoặc nhập nhanh tài khoản bất kỳ -->
                    <div class="border-top pt-3 mt-2">
                        <label class="form-label small fw-semibold text-dark">Hoặc dùng tài khoản khác:</label>
                        <input type="text" id="customSocialName" class="form-control form-control-sm mb-2" placeholder="Họ tên hiển thị (VD: Lê Minh Anh)">
                        <input type="email" id="customSocialEmail" class="form-control form-control-sm mb-2" placeholder="Email Google / Facebook của bạn">
                        <button type="button" onclick="submitCustomSocial()" class="btn btn-dark btn-sm w-100 fw-bold rounded-3">
                            Tiếp tục xác thực &rarr;
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>


<script src="${pageContext.request.contextPath}/asset/js/bootstrap.bundle.min.js"></script>
</body>
</html>