<%-- 
    Document   : body
    Created on : 22 thg 11, 2026, 19:18:20
    Author     : macbookair
--%>

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<div id="san-pham" class="container my-5">

    <!-- THANH LỌC DANH MỤC NHANH -->
    <div class="d-flex flex-wrap justify-content-center gap-2 mb-5">
        <a href="home#san-pham" class="btn cat-pill ${id_category == null && keyword == null ? 'btn-dark' : 'btn-white bg-white border shadow-sm'}">
            Tất cả nhạc cụ
        </a>
        <c:forEach var="cat" items="${lstCategory}">
            <a href="home?id_category=${cat.id}#san-pham" 
               class="btn cat-pill ${id_category == cat.id ? 'btn-dark' : 'btn-white bg-white border shadow-sm'}">
                ${cat.name}
            </a>
        </c:forEach>
    </div>

    <!-- TRƯỜNG HỢP 1: ĐANG TÌM KIẾM -->
    <c:if test="${keyword != null}">
        <header class="mb-4 d-flex justify-content-between align-items-center">
            <h4 class="fw-bold section-title mb-0">
                Kết quả tìm kiếm: "<span class="text-warning">${keyword}</span>"
            </h4>
            <a href="home#san-pham" class="btn btn-outline-dark btn-sm rounded-pill px-3">
                <i class="fa-solid fa-xmark me-1"></i> Xóa bộ lọc
            </a>
        </header>
        <c:if test="${empty lstProduct}">
            <div class="alert alert-warning rounded-4 text-center py-4">
                <i class="fa-solid fa-guitar fs-2 mb-2 d-block"></i>
                Không tìm thấy nhạc cụ hoặc phụ kiện nào phù hợp với từ khóa của bạn!
            </div>
        </c:if>
        <div class="row g-4">
            <c:forEach var="product" items="${lstProduct}">
                <div class="col-lg-3 col-md-6 d-flex">
                    <div class="card product-card w-100">
                        <div class="product-img-wrap">
                            <span class="badge bg-dark position-absolute top-0 start-0 m-3 z-1">${product.brand}</span>
                            <a href="detail?id=${product.id}">
                                <img src="${product.image.startsWith('http') ? product.image : pageContext.request.contextPath.concat('/asset/images/').concat(product.image)}"
                                     class="card-img-top" alt="${product.name}"
                                     onerror="this.src='https://placehold.co/300x300?text=Music+Store'"/>
                            </a>
                        </div>
                        <div class="card-body d-flex flex-column p-3">
                            <h6 class="card-title fw-bold mb-2">
                                <a href="detail?id=${product.id}" class="text-decoration-none text-dark">${product.name}</a>
                            </h6>
                            
                            <!-- Trạng thái tồn kho -->
                            <div class="mb-2">
                                <c:choose>
                                    <c:when test="${product.quantity > 0}">
                                        <span class="badge bg-success-subtle text-success border border-success-subtle">
                                            Còn lại: <strong>${product.quantity}</strong>
                                        </span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge bg-danger">Hết hàng</span>
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <p class="card-text text-danger fw-bold fs-5 mt-auto mb-3">
                                <fmt:formatNumber value="${product.price}" type="number" maxFractionDigits="0"/> VNĐ
                            </p>
                            
                            <div class="d-flex gap-2">
                                <c:choose>
                                    <c:when test="${product.quantity > 0}">
                                        <a href="${user == null ? 'login' : 'home?id_product='.concat(product.id)}" 
                                           class="btn btn-gold btn-sm flex-grow-1 py-2 rounded-3">
                                            <i class="fa-solid fa-cart-plus me-1"></i> Thêm giỏ
                                        </a>
                                    </c:when>
                                    <c:otherwise>
                                        <button class="btn btn-secondary btn-sm flex-grow-1 py-2 rounded-3" disabled>Tạm hết</button>
                                    </c:otherwise>
                                </c:choose>
                                <a href="detail?id=${product.id}" class="btn btn-outline-dark btn-sm py-2 px-3 rounded-3" title="Xem chi tiết">
                                    <i class="fa-regular fa-eye"></i>
                                </a>
                            </div>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </c:if>

    <!-- TRƯỜNG HỢP 2: HIỂN THỊ TẤT CẢ HOẶC LỌC THEO DANH MỤC -->
    <c:if test="${keyword == null}">
        <c:forEach var="category" items="${lstCategory}">
            <c:if test="${id_category == null || category.id == id_category}">
                <section class="mb-5">
                    <header class="mb-4 pb-2 d-flex justify-content-between align-items-center border-bottom">
                        <h4 class="fw-bold text-uppercase section-title mb-0">${category.name}</h4>
                        <c:if test="${id_category == null}">
                            <a href="home?id_category=${category.id}#san-pham" class="btn btn-sm btn-outline-dark rounded-pill px-3 fw-semibold">
                                Xem tất cả <i class="fa-solid fa-arrow-right ms-1"></i>
                            </a>
                        </c:if>
                    </header>

                    <div class="row g-4">
                        <c:forEach var="product" items="${lstProduct}">
                            <c:if test="${category.id == product.id_category && product.status}">
                                <div class="col-lg-3 col-md-6 d-flex">
                                    <div class="card product-card w-100">
                                        <div class="product-img-wrap">
                                            <span class="badge bg-dark position-absolute top-0 start-0 m-3 z-1">${product.brand}</span>
                                            <a href="detail?id=${product.id}">
                                                <img src="${product.image.startsWith('http') ? product.image : pageContext.request.contextPath.concat('/asset/images/').concat(product.image)}"
                                                     class="card-img-top" alt="${product.name}"
                                                     onerror="this.src='https://placehold.co/300x300?text=Music+Store'"/>
                                            </a>
                                        </div>
                                        <div class="card-body d-flex flex-column p-3">
                                            <h6 class="card-title fw-bold mb-2">
                                                <a href="detail?id=${product.id}" class="text-decoration-none text-dark">${product.name}</a>
                                            </h6>

                                            <!-- Trạng thái tồn kho -->
                                            <div class="mb-2">
                                                <c:choose>
                                                    <c:when test="${product.quantity > 0}">
                                                        <span class="badge bg-success-subtle text-success border border-success-subtle">
                                                            Còn lại: <strong>${product.quantity}</strong>
                                                        </span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-danger">Hết hàng</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>

                                            <p class="card-text text-danger fw-bold fs-5 mt-auto mb-3">
                                                <fmt:formatNumber value="${product.price}" type="number" maxFractionDigits="0"/> VNĐ
                                            </p>

                                            <div class="d-flex gap-2">
                                                <c:choose>
                                                    <c:when test="${product.quantity > 0}">
                                                        <a href="${user == null ? 'login' : 'home?id_product='.concat(product.id)}" 
                                                           class="btn btn-gold btn-sm flex-grow-1 py-2 rounded-3">
                                                            <i class="fa-solid fa-cart-plus me-1"></i> Thêm giỏ
                                                        </a>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <button class="btn btn-secondary btn-sm flex-grow-1 py-2 rounded-3" disabled>Tạm hết</button>
                                                    </c:otherwise>
                                                </c:choose>
                                                <a href="detail?id=${product.id}" class="btn btn-outline-dark btn-sm py-2 px-3 rounded-3" title="Xem chi tiết">
                                                    <i class="fa-regular fa-eye"></i>
                                                </a>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </c:if>
                        </c:forEach>
                    </div>
                </section>
            </c:if>
        </c:forEach>
    </c:if>

</div>