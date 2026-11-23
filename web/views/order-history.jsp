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
                        <th>Số điện thoại</th>
                        <th>Địa chỉ giao hàng</th>
                        <th>Tổng tiền</th>
                        <th>Trạng thái</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach items="${orders}" var="o">
                        <tr>
                            <td class="fw-bold">#${o.id}</td>
                            <td><fmt:formatDate value="${o.orderDate}" pattern="dd/MM/yyyy HH:mm"/></td>
                            <td>${o.phone}</td>
                            <td>${o.shippingAddress}</td>
                            <td class="text-danger fw-bold">
                                <fmt:formatNumber value="${o.totalMoney}" type="number" maxFractionDigits="0"/> VNĐ
                            </td>
                            <td><span class="badge bg-info text-dark">${o.status}</span></td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </c:if>
</div>

<c:import url="./inc/footer.jsp" />
