/* ================= 1. XỬ LÝ THANH TOÁN ĐA PHƯƠNG THỨC ================= */
function switchPayment(method) {
    document.querySelectorAll('.payment-detail-box').forEach(el => el.classList.add('d-none'));
    const selectedBox = document.getElementById('box-' + method);
    if (selectedBox) {
        selectedBox.classList.remove('d-none');
    }

    const btn = document.getElementById('btnCheckoutSubmit');
    if (!btn) return;

    if (method === 'COD') {
        btn.innerHTML = '<i class="fa-solid fa-circle-check me-1"></i> XÁC NHẬN ĐẶT HÀNG (COD)';
    } else if (method === 'BANK_QR') {
        btn.innerHTML = '<i class="fa-solid fa-check-double me-1"></i> TÔI ĐÃ CHUYỂN KHOẢN & ĐẶT HÀNG';
    } else {
        btn.innerHTML = '<i class="fa-solid fa-shield-halved me-1"></i> THANH TOÁN TRỰC TUYẾN NGAY';
    }
}

function processCheckout() {
    const phone = document.getElementById('orderPhone').value.trim();
    const address = document.getElementById('orderAddress').value.trim();
    if (!phone || !address) {
        alert('Vui lòng nhập đầy đủ Số điện thoại và Địa chỉ giao hàng!');
        return;
    }

    const method = document.querySelector('input[name="paymentMethod"]:checked').value;
    const form = document.getElementById('checkoutForm');

    if (method === 'COD') {
        form.submit();
        return;
    }

    const modalEl = document.getElementById('paymentProcessingModal');
    const modal = new bootstrap.Modal(modalEl);
    modal.show();

    setTimeout(() => {
        document.getElementById('paymentLoadingState').classList.add('d-none');
        document.getElementById('paymentSuccessState').classList.remove('d-none');
        setTimeout(() => {
            form.submit();
        }, 900);
    }, 1200);
}

/* ================= 2. XỬ LÝ CHATBOT TƯ VẤN NHẠC CỤ ================= */
function toggleHarmonyChat() {
    const box = document.getElementById('harmonyChatBox');
    if (box) {
        box.style.display = (box.style.display === 'flex') ? 'none' : 'flex';
    }
}

function appendMessage(text, isUser) {
    const body = document.getElementById('harmonyChatBody');
    if (!body) return;
    const div = document.createElement('div');
    div.className = isUser ? 'chat-msg-user' : 'chat-msg-bot';
    div.innerHTML = text;
    body.appendChild(div);
    body.scrollTop = body.scrollHeight;
}

function sendQuickChat(text) {
    appendMessage(text, true);
    setTimeout(() => replyFromBot(text), 450);
}

function handleUserChat(e) {
    e.preventDefault();
    const input = document.getElementById('harmonyChatInput');
    const text = input.value.trim();
    if (!text) return;
    appendMessage(text, true);
    input.value = '';
    setTimeout(() => replyFromBot(text), 500);
}

function replyFromBot(userText) {
    const msg = userText.toLowerCase();
    let reply = '';

    if (msg.includes('guitar') || msg.includes('người mới') || msg.includes('đàn')) {
        reply = '🎸 Với người mới bắt đầu, dòng <strong>Yamaha F310</strong> hoặc <strong>Epiphone DR-100</strong> (giá từ 2.5 - 3.8 triệu) bấm rất êm tay. Bạn có thể xem ngay tại <a href="home?keyword=Guitar#san-pham" class="text-warning fw-bold">Danh mục Guitar</a>!';
    } else if (msg.includes('piano') || msg.includes('organ') || msg.includes('keyboard')) {
        reply = '🎹 Showroom hiện có sẵn <strong>Yamaha P-125</strong> và <strong>Roland FP-30X</strong> phím nặng chuẩn Piano cơ. Xem chi tiết tại <a href="home?keyword=Piano#san-pham" class="text-warning fw-bold">Bộ sưu tập Piano</a> nhé!';
    } else if (msg.includes('trống') || msg.includes('drum')) {
        reply = '🥁 Bên mình có cả trống cơ và trống điện tử tập tại nhà không ồn. Xem ngay tại <a href="home?keyword=Trống#san-pham" class="text-warning fw-bold">Danh mục Trống</a>!';
    } else if (msg.includes('thanh toán') || msg.includes('qr') || msg.includes('thẻ') || msg.includes('momo')) {
        reply = '💳 Harmony Music hỗ trợ 4 hình thức: <strong>COD nhận hàng trả tiền, Quét mã VietQR ngân hàng, Ví MoMo/VNPay và Thẻ Visa/Mastercard</strong> ngay trong trang <a href="cart" class="text-warning fw-bold">Giỏ hàng</a>!';
    } else if (msg.includes('bảo hành') || msg.includes('ship') || msg.includes('giao') || msg.includes('địa chỉ')) {
        reply = '🚚 Tất cả nhạc cụ đều <strong>bảo hành chính hãng 12 - 24 tháng</strong>, miễn phí giao hàng toàn quốc và tặng kèm bao đàn + phím gảy. Showroom tại <strong>77 Nguyễn Huệ, TP. Huế</strong> (Hotline: 0905 123 456).';
    } else if (msg.includes('giá') || msg.includes('rẻ') || msg.includes('bao nhiêu')) {
        reply = '💰 Nhạc cụ tại shop có giá từ <strong>350.000đ</strong> (phụ kiện) đến <strong>45.000.000đ</strong> (đàn cao cấp). Bạn gõ tên nhạc cụ muốn tìm lên thanh tìm kiếm hoặc bấm <a href="home#san-pham" class="text-warning fw-bold">xem tất cả sản phẩm</a> nhé!';
    } else {
        reply = 'Cảm ơn bạn đã quan tâm! Bạn có thể gõ từ khóa như <strong>"Guitar", "Piano", "Thanh toán", "Bảo hành"</strong> hoặc gọi hotline <strong>0905 123 456</strong> để kỹ thuật viên tư vấn trực tiếp ạ!';
    }

    appendMessage(reply, false);
}

/* ================= 3. HIỆN / ẨN MẬT KHẨU ================= */
function togglePass(btn) {
    const input = btn.previousElementSibling;
    if (input.type === "password") {
        input.type = "text";
        btn.textContent = "HIDE";
        btn.style.color = "#d97706";
    } else {
        input.type = "password";
        btn.textContent = "SHOW";
        btn.style.color = "#222";
    }
}

document.addEventListener('DOMContentLoaded', function () {
    const passField = document.querySelector('.glass-pass-input');
    const showBtn = document.querySelector('.glass-show-btn');
    if (passField && showBtn && !showBtn.getAttribute('onclick')) {
        showBtn.addEventListener('click', function () {
            togglePass(showBtn);
        });
    }
});


/* ================= 4. ĐĂNG NHẬP MẠNG XÃ HỘI (GOOGLE / FACEBOOK) ================= */
function openSocialAuth(provider) {
    document.getElementById('socialProviderInput').value = provider;
    const titleEl = document.getElementById('socialModalTitle');
    if (provider === 'Google') {
        titleEl.innerHTML = '<img src="https://www.svgrepo.com/show/475656/google-color.svg" width="20"> Đăng nhập bằng Google';
    } else {
        titleEl.innerHTML = '<i class="fa-brands fa-facebook text-primary fs-5"></i> Tiếp tục với Facebook';
    }
    const modal = new bootstrap.Modal(document.getElementById('socialAuthModal'));
    modal.show();
}

function submitSocialAccount(name, email) {
    document.getElementById('socialNameInput').value = name;
    document.getElementById('socialEmailInput').value = email;
    document.getElementById('socialLoginForm').submit();
}

function submitCustomSocial() {
    const name = document.getElementById('customSocialName').value.trim();
    const email = document.getElementById('customSocialEmail').value.trim();
    if (!name || !email) {
        alert('Vui lòng nhập đầy đủ Họ tên và Email!');
        return;
    }
    submitSocialAccount(name, email);
}