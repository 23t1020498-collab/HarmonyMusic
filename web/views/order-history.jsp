<%-- 
    Document   : order-history
    Created on : 22 thg 11, 2026, 19:39:46
    Author     : macbookair
--%>

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:import url="./inc/header.jsp" />
<c:import url="./inc/navbar.jsp" />

<div class="container my-5" style="min-height: 60vh;">
    <h3 class="fw-bold mb-4">Lịch sử đơn hàng của bạn</h3>

    <c:if test="${param.success == '1'}">
        <div class="alert alert-success">Đặt hàng thành công! Cảm ơn bạn đã mua nhạc cụ tại Harmony Music.</div>
    </c:if>

    <c:if test="${not empty sessionScope.order_msg}">
        <div class="alert alert-success">${sessionScope.order_msg}</div>
        <c:remove var="order_msg" scope="session"/>
    </c:if>

    <c:if test="${not empty sessionScope.order_err}">
        <div class="alert alert-danger">${sessionScope.order_err}</div>
        <c:remove var="order_err" scope="session"/>
    </c:if>

    <c:if test="${empty orders}">
        <div class="alert alert-info">Bạn chưa có đơn hàng nào. <a href="home">Mua sắm ngay!</a></div>
    </c:if>

    <c:if test="${not empty orders}">
        <div class="table-responsive">
            <table class="table table-bordered table-hover align-middle">
                <thead class="table-dark">
                    <tr>
                        <th>Mã đơn</th>
                        <th>Ngày đặt</th>
                        <th style="min-width: 270px;">Sản phẩm đã mua</th>
                        <th>Thông tin nhận hàng</th>
                        <th>Tổng tiền</th>
                        <th style="min-width: 170px;">Trạng thái</th>
                        <th class="text-center">Thao tác</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach items="${orders}" var="o">
                        <tr>
                            <td class="fw-bold">#${o.id}</td>
                            <td><fmt:formatDate value="${o.orderDate}" pattern="dd/MM/yyyy HH:mm"/></td>
                            <td>
                                <c:forEach items="${o.details}" var="d" varStatus="st">
                                    <div class="d-flex align-items-center gap-2 ${not st.last ? 'border-bottom pb-2 mb-2' : ''}">
                                        <img src="${d.productImage.startsWith('http') ? d.productImage : pageContext.request.contextPath.concat('/asset/images/').concat(d.productImage)}"
                                             alt="${d.productName}"
                                             style="width: 48px; height: 48px; object-fit: contain;"
                                             class="border rounded bg-white p-1"
                                             onerror="this.src='https://placehold.co/48x48?text=Music'"/>
                                        <div class="flex-grow-1">
                                            <a href="detail?id=${d.productId}" class="fw-semibold text-dark text-decoration-none d-block">
                                                ${d.productName}
                                            </a>
                                            <small class="text-muted">
                                                SL: <strong class="text-dark">${d.quantity}</strong> &times; 
                                                <fmt:formatNumber value="${d.price}" type="number" maxFractionDigits="0"/>đ
                                            </small>
                                        </div>
                                    </div>
                                </c:forEach>
                            </td>
                            <td>
                                <div><strong>SĐT:</strong> ${o.phone}</div>
                                <div class="small text-muted"><strong>Đ/c:</strong> ${o.shippingAddress}</div>
                            </td>
                            <td class="text-danger fw-bold">
                                <fmt:formatNumber value="${o.totalMoney}" type="number" maxFractionDigits="0"/> VNĐ
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${o.status == 'Chờ xử lý'}">
                                        <span class="badge bg-warning text-dark">${o.status}</span>
                                    </c:when>
                                    <c:when test="${o.status == 'Đang giao hàng'}">
                                        <span class="badge bg-primary">${o.status}</span>
                                    </c:when>
                                    <c:when test="${o.status == 'Đã giao'}">
                                        <span class="badge bg-success">${o.status}</span>
                                    </c:when>
                                    <c:when test="${o.status == 'Đã hủy'}">
                                        <span class="badge bg-danger">${o.status}</span>
                                    </c:when>
                                    <c:when test="${o.status == 'Yêu cầu hoàn hàng'}">
                                        <span class="badge bg-warning text-dark">${o.status}</span>
                                        <c:if test="${not empty o.returnReason}">
                                            <div class="small text-muted mt-1"><strong>Lý do:</strong> ${o.returnReason}</div>
                                        </c:if>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge bg-secondary">${o.status}</span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td class="text-center">
                                <c:choose>
                                    <c:when test="${o.status == 'Chờ xử lý'}">
                                        <form action="order-history" method="post" class="d-inline"
                                              onsubmit="return confirm('Bạn có chắc chắn muốn hủy đơn hàng #${o.id} không?');">
                                            <input type="hidden" name="orderId" value="${o.id}">
                                            <input type="hidden" name="action" value="cancel">
                                            <button type="submit" class="btn btn-sm btn-outline-danger">Hủy đơn</button>
                                        </form>
                                    </c:when>
                                    <c:when test="${o.status == 'Đã giao'}">
                                        <button type="button" class="btn btn-sm btn-outline-warning text-dark"
                                                onclick="openReturnBox(${o.id})">
                                            Hoàn hàng
                                        </button>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="text-muted small">—</span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </c:if>
</div>

<!-- Popup thuần HTML/CSS chọn & nhập lý do hoàn hàng (chạy 100% không phụ thuộc Bootstrap JS) -->
<div id="customReturnOverlay" style="display:none; position:fixed; inset:0; background:rgba(0,0,0,0.55); z-index:9999; align-items:center; justify-content:center;">
    <div style="background:#fff; border-radius:12px; width:92%; max-width:480px; padding:24px; box-shadow:0 10px 30px rgba(0,0,0,0.25);">
        <div class="d-flex justify-content-between align-items-center border-bottom pb-2 mb-3">
            <h5 class="fw-bold mb-0">Yêu cầu hoàn hàng <span id="returnOrderTitle" class="text-danger"></span></h5>
            <button type="button" class="btn-close" onclick="closeReturnBox()"></button>
        </div>

        <form action="order-history" method="post">
            <input type="hidden" name="action" value="return">
            <input type="hidden" name="orderId" id="returnOrderId">

            <div class="mb-3">
                <label class="form-label fw-semibold">Chọn lý do hoàn hàng <span class="text-danger">*</span></label>
                <select name="reasonSelect" class="form-select" required>
                    <option value="Sản phẩm bị lỗi kỹ thuật / hư hỏng khi vận chuyển">Sản phẩm bị lỗi kỹ thuật / hư hỏng khi vận chuyển</option>
                    <option value="Giao sai mẫu mã / thiếu phụ kiện đi kèm">Giao sai mẫu mã / thiếu phụ kiện đi kèm</option>
                    <option value="Âm thanh / chất lượng không đúng mô tả">Âm thanh / chất lượng không đúng mô tả</option>
                    <option value="Đổi ý / muốn đổi sang nhạc cụ khác">Đổi ý / muốn đổi sang nhạc cụ khác</option>
                    <option value="Khác">Lý do khác</option>
                </select>
            </div>

            <div class="mb-3">
                <label class="form-label fw-semibold">Mô tả chi tiết thêm (không bắt buộc)</label>
                <textarea name="reasonDetail" class="form-control" rows="3"
                          placeholder="Ví dụ: Đàn bị trầy mặt trước, dây số 1 bị rè..."></textarea>
            </div>

            <div class="d-flex justify-content-end gap-2">
                <button type="button" class="btn btn-secondary" onclick="closeReturnBox()">Đóng</button>
                <button type="submit" class="btn btn-warning fw-bold">Gửi yêu cầu hoàn hàng</button>
            </div>
        </form>
    </div>
</div>

<c:import url="./inc/footer.jsp" />