/* ================= 1. XỬ LÝ THANH TOÁN ĐA PHƯƠNG THỨC ================= */
function switchPayment(method) {
    document.querySelectorAll('.payment-detail-box').forEach(el => el.classList.add('d-none'));
    const selectedBox = document.getElementById('box-' + method);
    if (selectedBox) {
        selectedBox.classList.remove('d-none');
    }

    const btn = document.getElementById('btnCheckoutSubmit');
    if (!btn)
        return;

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
    if (!body)
        return;
    const div = document.createElement('div');
    div.className = isUser ? 'chat-msg-user' : 'chat-msg-bot';
    div.innerHTML = text;
    body.appendChild(div);
    body.scrollTop = body.scrollHeight;
}

function sendQuickChat(text) {
    appendMessage(text, true);
    askHarmonyAI(text);
}

function handleUserChat(e) {
    e.preventDefault();
    const input = document.getElementById('harmonyChatInput');
    const text = input.value.trim();
    if (!text)
        return;
    appendMessage(text, true);
    input.value = '';
    askHarmonyAI(text);
}

function askHarmonyAI(userText) {
    const body = document.getElementById('harmonyChatBody');
    if (!body)
        return;

    // Hiển thị trạng thái AI đang kiểm tra kho nhạc cụ
    const typingDiv = document.createElement('div');
    typingDiv.className = 'chat-msg-bot fst-italic text-muted';
    typingDiv.innerHTML = '<i class="fa-solid fa-spinner fa-spin me-1"></i> Trợ lý AI đang kiểm tra kho nhạc cụ...';
    body.appendChild(typingDiv);
    body.scrollTop = body.scrollHeight;

    // Tự động nhận diện đường dẫn khi chạy trên Localhost (/Music/ai-chat) hoặc Render (/ai-chat)
    const firstSegment = window.location.pathname.split('/')[1];
    const apiUrl = (firstSegment === 'Music') ? '/Music/ai-chat' : '/ai-chat';

    fetch(apiUrl, {
        method: 'POST',
        headers: {'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'},
        body: 'message=' + encodeURIComponent(userText)
    })
            .then(res => res.json())
            .then(data => {
                typingDiv.className = 'chat-msg-bot';
                typingDiv.style.whiteSpace = 'pre-line';
                typingDiv.textContent = data.reply;
                body.scrollTop = body.scrollHeight;
            })
            .catch(() => {
                typingDiv.className = 'chat-msg-bot text-danger';
                typingDiv.textContent = 'Xin lỗi, kết nối tới trợ lý AI đang gián đoạn. Bạn thử lại nhé!';
            });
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

function openReturnBox(orderId) {
    document.getElementById('returnOrderId').value = orderId;
    document.getElementById('returnOrderTitle').innerText = '#' + orderId;
    document.getElementById('customReturnOverlay').style.display = 'flex';
}
function closeReturnBox() {
    document.getElementById('customReturnOverlay').style.display = 'none';
}