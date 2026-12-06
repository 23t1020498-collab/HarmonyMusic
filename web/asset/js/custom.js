/* ================= 1. XỬ LÝ THANH TOÁN ĐA PHƯƠNG THỨC & XÁC MINH THẺ ================= */
function switchPayment(method) {
    document.querySelectorAll('.payment-detail-box').forEach(el => el.classList.add('d-none'));
    document.querySelectorAll('.payment-option').forEach(opt => opt.classList.remove('active'));

    const selectedRadio = document.querySelector(`input[name="paymentMethod"][value="${method}"]`);
    if (selectedRadio) {
        selectedRadio.closest('.payment-option').classList.add('active');
    }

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

function detectCardBrand(digits) {
    if (/^4/.test(digits))
        return 'Visa';
    if (/^(5[1-5]|222[1-9]|22[3-9]|2[3-6]|27[01]|2720)/.test(digits))
        return 'Mastercard';
    if (/^(6011|65|64[4-9])/.test(digits))
        return 'Discover';
    if (/^3[47]/.test(digits))
        return 'American Express';
    return null;
}

function checkLuhn(digits) {
    let sum = 0;
    let shouldDouble = false;
    for (let i = digits.length - 1; i >= 0; i--) {
        let digit = parseInt(digits.charAt(i), 10);
        if (shouldDouble) {
            digit *= 2;
            if (digit > 9)
                digit -= 9;
        }
        sum += digit;
        shouldDouble = !shouldDouble;
    }
    return (sum % 10) === 0;
}

function handleCardNumberInput(input) {
    let digits = input.value.replace(/\D/g, '').substring(0, 16);
    input.value = digits.replace(/(.{4})/g, '$1 ').trim();

    const hint = document.getElementById('cardNumberHint');
    const errBox = document.getElementById('cardErrorBox');
    if (errBox)
        errBox.classList.add('d-none');
    if (!hint)
        return;

    if (!digits) {
        hint.innerHTML = '';
        return;
    }

    const brand = detectCardBrand(digits);
    if (!brand) {
        hint.innerHTML = '<span class="text-danger fw-semibold"><i class="fa-solid fa-circle-xmark me-1"></i>Chỉ hỗ trợ thẻ Visa, Mastercard, Discover hoặc Amex.</span>';
        return;
    }

    const requiredLen = (brand === 'American Express') ? 15 : 16;
    if (digits.length < requiredLen) {
        hint.innerHTML = `<span class="text-muted">Thẻ <strong>${brand}</strong> (${digits.length}/${requiredLen} số)</span>`;
    } else if (!checkLuhn(digits)) {
        hint.innerHTML = '<span class="text-danger fw-semibold"><i class="fa-solid fa-circle-xmark me-1"></i>Số thẻ không hợp lệ (sai mã kiểm tra).</span>';
    } else {
        hint.innerHTML = `<span class="text-success fw-semibold"><i class="fa-solid fa-circle-check me-1"></i>Số thẻ ${brand} hợp lệ.</span>`;
    }
}

function formatCardExpInput(input) {
    const errBox = document.getElementById('cardErrorBox');
    if (errBox)
        errBox.classList.add('d-none');

    let val = input.value.replace(/\D/g, '').substring(0, 4);
    if (val.length >= 3) {
        input.value = val.substring(0, 2) + ' / ' + val.substring(2);
    } else {
        input.value = val;
    }
}

function validateCardForm() {
    const digits = document.getElementById('cardNumber').value.replace(/\D/g, '');
    const cardName = document.getElementById('cardName').value.trim();
    const cardExp = document.getElementById('cardExp').value.replace(/\s+/g, '');
    const cardCvv = document.getElementById('cardCvv').value.trim();

    const brand = detectCardBrand(digits);
    if (!brand) {
        return 'Số thẻ không thuộc hệ thống Visa, Mastercard, Discover hoặc Amex!';
    }
    const expectedLen = (brand === 'American Express') ? 15 : 16;
    if (digits.length !== expectedLen || !checkLuhn(digits)) {
        return 'Số thẻ không hợp lệ, vui lòng kiểm tra lại từng chữ số!';
    }
    if (cardName.length < 3 || !/^[a-zA-Z\s]+$/.test(cardName)) {
        return 'Tên chủ thẻ (Name of Card) phải viết không dấu (VD: NGUYEN VAN A)!';
    }
    if (!/^(0[1-9]|1[0-2])\/\d{2}$/.test(cardExp)) {
        return 'Ngày hết hạn (Expire Date) phải đúng định dạng MM / YY!';
    }
    const [mm, yy] = cardExp.split('/').map(Number);
    const now = new Date();
    const curYear = now.getFullYear() % 100;
    const curMonth = now.getMonth() + 1;
    if (yy < curYear || (yy === curYear && mm < curMonth)) {
        return 'Thẻ của bạn đã hết hạn sử dụng!';
    }
    const expectedCvv = (brand === 'American Express') ? 4 : 3;
    if (cardCvv.length !== expectedCvv || !/^\d+$/.test(cardCvv)) {
        return `Mã CVV của thẻ ${brand} phải gồm đúng ${expectedCvv} chữ số!`;
    }
    return null;
}

function processCheckout() {
    const phone = document.getElementById('orderPhone').value.trim();
    const address = document.getElementById('orderAddress').value.trim();
    if (!/^\d{10}$/.test(phone)) {
        alert('Vui lòng nhập Số điện thoại nhận hàng gồm đúng 10 chữ số!');
        return;
    }
    if (!address) {
        alert('Vui lòng nhập đầy đủ Địa chỉ giao hàng!');
        return;
    }

    const method = document.querySelector('input[name="paymentMethod"]:checked').value;
    const form = document.getElementById('checkoutForm');

    if (method === 'CARD') {
        const errBox = document.getElementById('cardErrorBox');
        const cardError = validateCardForm();
        if (cardError) {
            errBox.innerHTML = '<i class="fa-solid fa-circle-xmark me-1"></i> ' + cardError;
            errBox.classList.remove('d-none');
            return;
        }
        errBox.classList.add('d-none');
    }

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

/* ================= 2. CỔNG THANH TOÁN CHỌN NGÂN HÀNG (PAYMENT GATEWAY) ================= */
let currentSampleCard = "";

function selectBank(el, code, name, type, gradient, sampleCard) {
    document.querySelectorAll('.bank-item').forEach(item => item.classList.remove('active'));
    el.classList.add('active');

    currentSampleCard = sampleCard;
    document.getElementById('cardFormSection').classList.remove('d-none');
    document.getElementById('bankTitleLabel').innerText = name;
    document.getElementById('bankCodeInput').value = code;
    document.getElementById('bankNameInput').value = name;
    document.getElementById('cardTypeInput').value = type;

    document.getElementById('previewBankName').innerText = name.toUpperCase();
    document.getElementById('previewCardType').innerText = (type === 'INTL') ? 'VISA / MASTERCARD' : 'NAPAS ATM';
    document.getElementById('virtualCardPreview').style.background = gradient;

    const cvvCol = document.getElementById('cvvFieldCol');
    const cvvInput = document.getElementById('gwCardCvv');
    const dateLabel = document.getElementById('dateLabel');

    if (type === 'INTL') {
        cvvCol.classList.remove('d-none');
        cvvInput.required = true;
        dateLabel.innerText = 'Ngày hết hạn (MM/YY) *';
    } else {
        cvvCol.classList.add('d-none');
        cvvInput.required = false;
        cvvInput.value = '';
        dateLabel.innerText = 'Ngày phát hành (MM/YY) *';
    }
}

function syncCardNumber(input) {
    let digits = input.value.replace(/\D/g, '').substring(0, 19);
    let formatted = digits.replace(/(.{4})/g, '$1 ').trim();
    input.value = formatted;
    document.getElementById('previewCardNumber').innerText = formatted || '•••• •••• •••• ••••';
}

function syncCardDate(input) {
    let val = input.value.replace(/\D/g, '').substring(0, 4);
    if (val.length >= 3) {
        input.value = val.substring(0, 2) + '/' + val.substring(2);
    } else {
        input.value = val;
    }
    document.getElementById('previewCardDate').innerText = input.value || 'MM/YY';
}

function fillSampleForSelectedBank() {
    const type = document.getElementById('cardTypeInput').value;
    const numInput = document.getElementById('gwCardNumber');
    numInput.value = currentSampleCard || (type === 'INTL' ? '4532015112830366' : '9704366812345678');
    syncCardNumber(numInput);

    const nameInput = document.getElementById('gwCardName');
    nameInput.value = 'NGUYEN VAN A';
    document.getElementById('previewCardName').innerText = 'NGUYEN VAN A';

    const dateInput = document.getElementById('gwCardDate');
    dateInput.value = (type === 'INTL') ? '12/29' : '08/23';
    syncCardDate(dateInput);

    if (type === 'INTL') {
        document.getElementById('gwCardCvv').value = '888';
    }
}

/* ================= 3. XỬ LÝ CHATBOT TƯ VẤN NHẠC CỤ ================= */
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

    const typingDiv = document.createElement('div');
    typingDiv.className = 'chat-msg-bot fst-italic text-muted';
    typingDiv.innerHTML = '<i class="fa-solid fa-spinner fa-spin me-1"></i> Trợ lý AI đang kiểm tra kho nhạc cụ...';
    body.appendChild(typingDiv);
    body.scrollTop = body.scrollHeight;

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

/* ================= 4. HIỆN / ẨN MẬT KHẨU ================= */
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

/* ================= 5. ĐĂNG NHẬP MẠNG XÃ HỘI & ĐỔI TRẢ ================= */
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




function showProductAngle(thumbEl, scaleCss, originCss) {
    document.querySelectorAll('.gallery-thumb').forEach(el => el.classList.remove('active'));
    thumbEl.classList.add('active');

    const videoWrap = document.getElementById('mainVideoWrapper');
    const iframe = document.getElementById('productYoutubeIframe');
    const mainImg = document.getElementById('mainProductImage');

    // Dừng video nếu đang phát
    iframe.src = '';
    videoWrap.classList.add('d-none');

    // Hiện ảnh lớn và áp dụng góc zoom tương ứng
    mainImg.classList.remove('d-none');
    mainImg.style.transformOrigin = originCss;
    mainImg.style.transform = scaleCss;
}

function showProductVideo(thumbEl) {
    document.querySelectorAll('.gallery-thumb').forEach(el => el.classList.remove('active'));
    thumbEl.classList.add('active');

    const mainImg = document.getElementById('mainProductImage');
    const videoWrap = document.getElementById('mainVideoWrapper');
    const iframe = document.getElementById('productYoutubeIframe');

    mainImg.classList.add('d-none');
    videoWrap.classList.remove('d-none');
    iframe.src = iframe.getAttribute('data-src');
}