<%-- 
    Document   : detail
    Created on : 22 thg 11, 2026, 19:22:23
    Author     : macbookair
--%>

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:import url="/views/inc/header.jsp" />
<c:import url="/views/inc/navbar.jsp" />

<div class="container my-5">
    <nav aria-label="breadcrumb" class="mb-4">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="home" class="text-decoration-none">Trang chủ</a></li>
            <li class="breadcrumb-item active" aria-current="page">${product.name}</li>
        </ol>
    </nav>

    <div class="card shadow-sm border-0 p-4 rounded-4">
        <div class="row g-5">
            <!-- Cột ảnh sản phẩm -->
            <div class="col-md-5 d-flex align-items-center justify-content-center bg-white border rounded-4 overflow-hidden p-3" style="min-height: 420px;">
                <img src="${product.image.startsWith('http') ? product.image : pageContext.request.contextPath.concat('/asset/images/').concat(product.image)}"
                     class="w-100 h-100" style="max-height: 420px; object-fit: contain;"
                     onerror="this.src='https://placehold.co/400x400?text=Music+Instrument'"/>
            </div>

            <!-- Cột thông tin chi tiết -->
            <div class="col-md-7">
                <div class="d-flex align-items-center gap-2 mb-2">
                    <span class="badge bg-dark fs-6">Thương hiệu: ${product.brand}</span>
                    <c:choose>
                        <c:when test="${product.quantity > 0}">
                            <span class="badge bg-success-subtle text-success border border-success fs-6">Còn hàng (${product.quantity})</span>
                        </c:when>
                        <c:otherwise>
                            <span class="badge bg-danger fs-6">Tạm hết hàng</span>
                        </c:otherwise>
                    </c:choose>
                </div>

                <h2 class="fw-bold mb-3">${product.name}</h2>
                
                <h3 class="text-danger fw-bold mb-4">
                    <fmt:formatNumber value="${product.price}" type="number" maxFractionDigits="0"/> VNĐ
                </h3>

                <div class="mb-4">
                    <h6 class="fw-bold text-uppercase text-muted">Mô tả & Thông số kỹ thuật:</h6>
                    <p class="lh-lg">${product.description}</p>
                </div>

                <ul class="list-unstyled mb-4 text-success fw-semibold">
                    <li>&#10003; Hàng chính hãng 100%, bảo hành 12 tháng</li>
                    <li>&#10003; Tặng kèm giáo trình cơ bản & hỗ trợ căn chỉnh trọn đời</li>
                    <li>&#10003; Giao hàng toàn quốc, kiểm tra hàng trước khi thanh toán</li>
                </ul>

                <c:if test="${user == null}">
                    <a href="login" class="btn btn-warning btn-lg fw-bold px-5 rounded-pill">Đăng nhập để mua hàng</a>
                </c:if>

                <c:if test="${user != null}">
                    <c:choose>
                        <c:when test="${product.quantity > 0}">
                            <form action="detail" method="post" class="d-flex align-items-center gap-3">
                                <input type="hidden" name="id_product" value="${product.id}"/>
                                <div style="width: 110px;">
                                    <label class="form-label small fw-bold mb-1">Số lượng</label>
                                    <input type="number" name="quantity" value="1" min="1" max="${product.quantity}" class="form-control form-control-lg text-center"/>
                                </div>
                                <div class="pt-4">
                                    <button type="submit" class="btn btn-warning btn-lg fw-bold px-4 rounded-3">
                                        <i class="fa-solid fa-cart-plus me-1"></i> Thêm vào giỏ hàng
                                    </button>
                                </div>
                            </form>
                        </c:when>
                        <c:otherwise>
                            <button class="btn btn-secondary btn-lg px-5" disabled>Sản phẩm tạm hết hàng</button>
                        </c:otherwise>
                    </c:choose>
                </c:if>
            </div>
        </div>
    </div>

    <!-- Sản phẩm liên quan -->
    <div class="mt-5">
        <h4 class="fw-bold border-bottom pb-2 mb-4">Sản phẩm cùng danh mục</h4>
        <div class="row g-4">
            <c:forEach var="item" items="${relatedProducts}" end="3">
                <c:if test="${item.id != product.id}">
                    <div class="col-lg-3 col-md-6">
                        <div class="card product-card h-100">
                            <div class="product-img-wrap">
                                <a href="detail?id=${item.id}">
                                    <img src="${item.image.startsWith('http') ? item.image : pageContext.request.contextPath.concat('/asset/images/').concat(item.image)}"
                                         class="card-img-top"
                                         onerror="this.src='https://placehold.co/300x300?text=Music+Store'"/>
                                </a>
                            </div>
                            <div class="card-body d-flex flex-column">
                                <span class="badge bg-dark mb-2 align-self-start">${item.brand}</span>
                                <h6 class="card-title fw-bold">
                                    <a href="detail?id=${item.id}" class="text-decoration-none text-dark">${item.name}</a>
                                </h6>
                                <p class="text-danger fw-bold mt-auto mb-0">
                                    <fmt:formatNumber value="${item.price}" type="number" maxFractionDigits="0"/> VNĐ
                                </p>
                            </div>
                        </div>
                    </div>
                </c:if>
            </c:forEach>
        </div>
    </div>
</div>

<c:import url="/views/inc/footer.jsp" />