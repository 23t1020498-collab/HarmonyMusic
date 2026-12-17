<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<section class="py-5" style="background-color: #f8f9fa;">
    <div class="container">
        <div class="card shadow-sm border-0">
            <div class="card-body p-4">
                <c:if test="${not empty error}">
                    <div class="alert alert-danger fw-semibold">
                        <i class="fa-solid fa-triangle-exclamation me-1"></i> ${error}
                    </div>
                </c:if>

                <c:if test="${not empty sessionScope.cart_error}">
                    <div class="alert alert-danger fw-semibold">
                        <i class="fa-solid fa-triangle-exclamation me-1"></i> ${sessionScope.cart_error}
                    </div>
                    <c:remove var="cart_error" scope="session"/>
                </c:if>

                <div class="row">
                    <!-- Cột danh sách nhạc cụ trong giỏ -->
                    <div class="col-lg-7">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <a href="home" class="text-decoration-none fw-bold">&larr; Tiếp tục mua sắm</a>
                            <c:if test="${not empty cart}">
                                <a href="cart?clear=OK" class="btn btn-outline-danger btn-sm">Xóa toàn bộ giỏ</a>
                            </c:if>
                        </div>
                        <hr>
                        <h5 class="mb-3">Giỏ hàng của bạn (${cart != null ? cart.size() : 0} sản phẩm)</h5>

                        <c:if test="${empty cart}">
                            <div class="alert alert-info">Giỏ hàng hiện đang trống. Hãy chọn thêm nhạc cụ nhé!</div>
                        </c:if>

                        <c:set var="total" value="0" />
                        <c:forEach items="${cart}" var="product">
                            <div class="card mb-3 border">
                                <div class="card-body">
                                    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2">
                                        <div class="d-flex align-items-center" style="max-width: 55%;">
                                            <img src="${product.image.startsWith('http') ? product.image : pageContext.request.contextPath.concat('/asset/images/').concat(product.image)}"
                                                 class="rounded border p-1" style="width: 65px; height: 65px; object-fit: contain;"
                                                 onerror="this.src='https://placehold.co/65x65?text=Music'"/>
                                            <div class="ms-3">
                                                <h6 class="mb-1 fw-bold">${product.name}</h6>
                                                <small class="text-danger fw-semibold">
                                                    <fmt:formatNumber value="${product.price}" type="number" maxFractionDigits="0"/> VNĐ
                                                </small>
                                            </div>
                                        </div>

                                        <form action="cart" method="post" class="d-flex align-items-center gap-2">
                                            <input type="hidden" name="id_product" value="${product.id}">
                                            <input type="number" name="quantity" value="${product.quantity}" min="1" 
                                                   class="form-control form-control-sm text-center" style="width: 65px;">
                                            <button type="submit" name="action" value="update" class="btn btn-outline-primary btn-sm" title="Cập nhật">
                                                Lưu
                                            </button>
                                            <button type="submit" name="action" value="delete" class="btn btn-outline-danger btn-sm" title="Xóa">
                                                Xóa
                                            </button>
                                        </form>
                                    </div>
                                </div>
                            </div>
                            <c:set var="total" value="${total + product.quantity * product.price}" />
                        </c:forEach>
                    </div>

                    <!-- Cột thông tin thanh toán đa phương thức -->
                    <div class="col-lg-5">
                        <div class="card bg-dark text-white rounded-4 shadow">
                            <div class="card-body p-4">
                                <h5 class="mb-4 text-warning fw-bold">
                                    <i class="fa-solid fa-credit-card me-2"></i>Thông tin giao hàng & Thanh toán
                                </h5>

                                <form id="checkoutForm" action="cart" method="post">
                                    <input type="hidden" name="action" value="checkout" />
                                    <input type="hidden" name="totalMoney" id="totalMoneyInput" value="${total}" />

                                    <div class="mb-3">
                                        <label class="form-label small fw-semibold">Người nhận hàng</label>
                                        <input type="text" class="form-control bg-secondary-subtle" value="${user.name}" readonly />
                                    </div>

                                    <div class="mb-3">
                                        <label class="form-label small fw-semibold">Số điện thoại nhận hàng *</label>
                                        <input type="text" name="phone" id="orderPhone" class="form-control" value="${user.phone}" maxlength="10" required />
                                    </div>

                                    <div class="mb-3">
                                        <label class="form-label small fw-semibold">Địa chỉ giao hàng chi tiết *</label>
                                        <textarea name="address" id="orderAddress" class="form-control" rows="2" placeholder="Số nhà, đường, phường/xã, quận/huyện, tỉnh/thành phố..." required></textarea>
                                    </div>

                                    <!-- Chọn phương thức thanh toán -->
                                    <div class="mb-3">
                                        <label class="form-label small fw-semibold text-warning">Chọn phương thức thanh toán *</label>
                                        <div class="d-grid gap-2">
                                            <label class="btn btn-outline-light text-start d-flex align-items-center justify-content-between p-2 rounded-3 payment-option active">
                                                <span>
                                                    <input type="radio" name="paymentMethod" value="COD" class="form-check-input me-2" checked onchange="switchPayment('COD')">
                                                    <i class="fa-solid fa-truck text-warning me-1"></i> Thanh toán khi nhận hàng (COD)
                                                </span>
                                                <span class="badge bg-secondary">Tiền mặt</span>
                                            </label>

                                            <label class="btn btn-outline-light text-start d-flex align-items-center justify-content-between p-2 rounded-3 payment-option">
                                                <span>
                                                    <input type="radio" name="paymentMethod" value="BANK_QR" class="form-check-input me-2" onchange="switchPayment('BANK_QR')">
                                                    <i class="fa-solid fa-qrcode text-info me-1"></i> Chuyển khoản Ngân hàng (VietQR)
                                                </span>
                                                <span class="badge bg-info text-dark">QR Tự động</span>
                                            </label>

                                            <label class="btn btn-outline-light text-start d-flex align-items-center justify-content-between p-2 rounded-3 payment-option">
                                                <span>
                                                    <input type="radio" name="paymentMethod" value="MOMO" class="form-check-input me-2" onchange="switchPayment('MOMO')">
                                                    <i class="fa-solid fa-wallet text-danger me-1"></i> Ví điện tử MoMo / VNPay
                                                </span>
                                                <span class="badge bg-danger">Ví điện tử</span>
                                            </label>

                                            <label class="btn btn-outline-light text-start d-flex align-items-center justify-content-between p-2 rounded-3 payment-option">
                                                <span>
                                                    <input type="radio" name="paymentMethod" value="CARD" class="form-check-input me-2" onchange="switchPayment('CARD')">
                                                    <i class="fa-brands fa-cc-visa text-warning me-1"></i> Credit Card (Visa / Mastercard)
                                                </span>
                                                <span class="badge bg-warning text-dark">Thẻ quốc tế</span>
                                            </label>
                                        </div>
                                    </div>

                                    <!-- 1. Khung VietQR động -->
                                    <div id="box-BANK_QR" class="payment-detail-box d-none bg-white text-dark p-3 rounded-3 mb-3 text-center">
                                        <p class="small fw-bold text-primary mb-2">Quét mã VietQR bằng ứng dụng Ngân hàng</p>
                                        <img src="https://img.vietqr.io/image/MB-0905123456-compact2.png?amount=${total}&addInfo=HARMONY\%20MUSIC\%20${user.id}" 
                                             alt="Mã QR Thanh Toán" class="img-fluid rounded border mb-2" style="max-width: 190px;">
                                        <div class="small text-start bg-light p-2 rounded border">
                                            <div><strong>Ngân hàng:</strong> MB Bank (Quân Đội)</div>
                                            <div><strong>Chủ TK:</strong> HARMONY MUSIC STORE</div>
                                            <div><strong>Số TK:</strong> <span class="text-danger fw-bold">0905123456</span></div>
                                            <div><strong>Nội dung:</strong> <code>HARMONY MUSIC ${user.id}</code></div>
                                        </div>
                                    </div>

                                    <!-- 2. Khung Ví MoMo / VNPay -->
                                    <div id="box-MOMO" class="payment-detail-box d-none bg-white text-dark p-3 rounded-3 mb-3 text-center">
                                        <span class="badge bg-danger mb-2">CỔNG THANH TOÁN VÍ ĐIỆN TỬ SANDBOX</span>
                                        <p class="small mb-2">Quét mã bằng ứng dụng <strong>MoMo</strong> hoặc <strong>VNPay QR</strong></p>
                                        <img src="https://api.qrserver.com/v1/create-qr-code/?size=160x160&data=MOMO_HARMONY_${total}" 
                                             alt="MoMo QR" class="img-fluid border p-1 rounded mb-2">
                                        <div class="small text-muted">Giao dịch thử nghiệm tự động xác nhận sau khi bấm thanh toán.</div>
                                    </div>

                                    <!-- 3. Khung Credit Card chuẩn thiết kế hình mẫu -->
                                    <div id="box-CARD" class="payment-detail-box d-none p-3 rounded-4 mb-3" style="background-color: #f1f3f9; color: #1e293b; border: 1px solid #dce1ec;">
                                        <div class="d-flex justify-content-between align-items-start mb-3">
                                            <div>
                                                <div class="fw-bold" style="font-size: 0.95rem; color: #0f172a;">Credit Card</div>
                                                <div class="text-muted" style="font-size: 0.72rem;">Pay securely using your Visa, Master, Discover, or American Express card</div>
                                            </div>
                                            <div id="cardBrandLogos" class="d-flex align-items-center gap-1 fs-5 flex-shrink-0 ms-2">
                                                <i class="fa-brands fa-cc-visa" style="color: #1a1f71;"></i>
                                                <i class="fa-brands fa-cc-mastercard" style="color: #eb001b;"></i>
                                                <i class="fa-brands fa-cc-discover" style="color: #ff6000;"></i>
                                                <i class="fa-brands fa-cc-amex" style="color: #006fcf;"></i>
                                            </div>
                                        </div>

                                        <!-- Card Number -->
                                        <div class="mb-2">
                                            <label class="form-label fw-bold mb-1" style="font-size: 0.78rem; color: #1e293b;">Card Number</label>
                                            <input type="text" name="cardNumber" id="cardNumber" maxlength="19"
                                                   class="form-control bg-white border-0 shadow-sm rounded-3 py-2 px-3"
                                                   style="font-size: 0.88rem; letter-spacing: 0.5px;"
                                                   placeholder="1234 1234 1234 1234"
                                                   oninput="handleCardNumberInput(this)">
                                            <div id="cardNumberHint" class="mt-1" style="font-size: 0.72rem;"></div>
                                        </div>

                                        <!-- 3 cột: Name of Card | Expire Date | CVV -->
                                        <div class="row g-2">
                                            <div class="col-5">
                                                <label class="form-label fw-bold mb-1" style="font-size: 0.78rem; color: #1e293b;">Name of Card</label>
                                                <input type="text" name="cardName" id="cardName"
                                                       class="form-control bg-white border-0 shadow-sm rounded-3 py-2 px-2 text-uppercase"
                                                       style="font-size: 0.82rem;"
                                                       placeholder="Card Name">
                                            </div>
                                            <div class="col-4">
                                                <label class="form-label fw-bold mb-1" style="font-size: 0.78rem; color: #1e293b;">Expire Date</label>
                                                <input type="text" name="cardExp" id="cardExp" maxlength="7"
                                                       class="form-control bg-white border-0 shadow-sm rounded-3 py-2 px-2 text-center"
                                                       style="font-size: 0.82rem;"
                                                       placeholder="MM / YY"
                                                       oninput="formatCardExpInput(this)">
                                            </div>
                                            <div class="col-3">
                                                <label class="form-label fw-bold mb-1" style="font-size: 0.78rem; color: #1e293b;">CVV</label>
                                                <div class="position-relative">
                                                    <input type="password" name="cardCvv" id="cardCvv" maxlength="4"
                                                           class="form-control bg-white border-0 shadow-sm rounded-3 py-2 ps-2 pe-4"
                                                           style="font-size: 0.82rem;"
                                                           placeholder="CVV"
                                                           oninput="this.value=this.value.replace(/\D/g,'')">
                                                    <i class="fa-solid fa-circle-question text-muted position-absolute top-50 end-0 translate-middle-y me-2"
                                                       style="font-size: 0.75rem; cursor: help;"
                                                       title="3 hoặc 4 chữ số bảo mật in ở mặt sau thẻ"></i>
                                                </div>
                                            </div>
                                        </div>

                                        <!-- Thông báo lỗi xác minh thẻ -->
                                        <div id="cardErrorBox" class="alert alert-danger py-1 px-2 mt-2 mb-0 d-none" style="font-size: 0.75rem;"></div>
                                    </div>

                                    <hr class="my-3 border-secondary">

                                    <div class="d-flex justify-content-between mb-2 small">
                                        <span>Tạm tính:</span>
                                        <span><fmt:formatNumber value="${total}" type="number" maxFractionDigits="0"/> VNĐ</span>
                                    </div>
                                    <div class="d-flex justify-content-between mb-2 small">
                                        <span>Phí vận chuyển:</span>
                                        <span class="text-success fw-semibold">Miễn phí toàn quốc</span>
                                    </div>
                                    <div class="d-flex justify-content-between mb-4 fs-5 fw-bold text-warning">
                                        <span>Tổng thanh toán:</span>
                                        <span><fmt:formatNumber value="${total}" type="number" maxFractionDigits="0"/> VNĐ</span>
                                    </div>

                                    <button type="button" onclick="processCheckout()" id="btnCheckoutSubmit" 
                                            class="btn btn-warning w-100 btn-lg fw-bold rounded-3" ${empty cart ? 'disabled' : ''}>
                                        <i class="fa-solid fa-circle-check me-1"></i> XÁC NHẬN ĐẶT HÀNG
                                    </button>
                                </form>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Modal hiệu ứng xử lý giao dịch thanh toán online -->
<div class="modal fade" id="paymentProcessingModal" data-bs-backdrop="static" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered modal-sm">
        <div class="modal-content text-center p-4 rounded-4 border-0 shadow">
            <div id="paymentLoadingState">
                <div class="spinner-border text-warning mb-3" style="width: 3rem; height: 3rem;" role="status"></div>
                <h6 class="fw-bold mb-1">Đang xác minh thẻ & thanh toán...</h6>
                <small class="text-muted">Vui lòng không tắt trình duyệt</small>
            </div>
            <div id="paymentSuccessState" class="d-none">
                <div class="text-success mb-2" style="font-size: 3rem;"><i class="fa-solid fa-circle-check"></i></div>
                <h6 class="fw-bold text-success mb-1">Thanh toán thành công!</h6>
                <small class="text-muted">Đang tạo đơn hàng của bạn...</small>
            </div>
        </div>
    </div>
</div>