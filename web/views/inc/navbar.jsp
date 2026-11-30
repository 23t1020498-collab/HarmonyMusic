<%-- 
    Document   : navbar
    Created on : 22 thg 11, 2026, 19:15:53
    Author     : macbookair
--%>

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css"/>

<nav class="navbar navbar-expand-lg navbar-light sticky-top shadow-sm" 
     style="background: rgba(255, 255, 255, 0.92); backdrop-filter: blur(12px); -webkit-backdrop-filter: blur(12px); border-bottom: 1px solid rgba(0,0,0,0.08); z-index: 1050;">
    <div class="container py-1">
        <!-- Logo -->
        <a class="navbar-brand fw-bold d-flex align-items-center gap-2 text-uppercase text-nowrap text-dark" href="home">
            <span class="bg-warning text-dark rounded-circle d-inline-flex align-items-center justify-content-center shadow-sm" style="width: 36px; height: 36px;">
                <i class="fa-solid fa-guitar"></i>
            </span>
            <span>HARMONY <span style="color: #d97706;">MUSIC</span></span>
        </a>

        <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#mainNavbar">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="mainNavbar">
            <!-- Menu bên trái -->
            <ul class="navbar-nav me-auto mb-2 mb-lg-0 ms-lg-3 gap-lg-2 align-items-lg-center">
                <li class="nav-item">
                    <a class="nav-link fw-semibold text-nowrap ${id_category == null && keyword == null ? 'active fw-bold' : 'text-dark'}" 
                       style="${id_category == null && keyword == null ? 'color: #d97706;' : ''}" href="home">
                        Trang chủ
                    </a>
                </li>
                <li class="nav-item dropdown">
                    <a class="nav-link dropdown-toggle fw-semibold text-nowrap text-dark" href="#" role="button" data-bs-toggle="dropdown">
                        Danh mục nhạc cụ
                    </a>
                    <ul class="dropdown-menu shadow border-0 rounded-3">
                        <li><a class="dropdown-item fw-semibold" href="home#san-pham">Tất cả nhạc cụ</a></li>
                        <li><hr class="dropdown-divider"></li>
                            <c:forEach var="cat" items="${lstCategory}">
                            <li><a class="dropdown-item" href="home?id_category=${cat.id}#san-pham">${cat.name}</a></li>
                            </c:forEach>
                    </ul>
                </li>

                <!-- Menu Admin -->
                <c:if test="${user != null && user.role != null && user.role.contains('admin')}">
                    <li class="nav-item">
                        <a class="nav-link fw-bold text-nowrap" style="color: #d97706;" href="admin">
                            <i class="fa-solid fa-screwdriver-wrench me-1"></i> Quản trị Admin
                        </a>
                    </li>
                </c:if>
            </ul>

            <!-- Tìm kiếm nền sáng -->
            <form action="home" method="get" class="d-flex my-2 my-lg-0 me-lg-3" style="min-width: 210px;">
                <div class="input-group input-group-sm">
                    <input type="text" name="keyword" value="${keyword}" 
                           class="form-control bg-light text-dark border-secondary-subtle rounded-start-pill ps-3" 
                           placeholder="Tìm guitar, piano, mic...">
                    <button class="btn btn-warning fw-bold rounded-end-pill px-3 text-dark" type="submit">
                        <i class="fa-solid fa-magnifying-glass"></i>
                    </button>
                </div>
            </form>

            <!-- Giỏ hàng & Tài khoản -->
            <div class="d-flex align-items-center gap-2 text-nowrap">
                <a href="cart" class="btn btn-light border btn-sm position-relative rounded-pill px-3 me-1">
                    <i class="fa-solid fa-cart-shopping" style="color: #d97706;"></i>
                    <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger">
                        ${cart != null ? cart.size() : 0}
                    </span>
                </a>

                <c:choose>
                    <c:when test="${user == null}">
                        <a href="login" class="btn btn-outline-dark btn-sm rounded-pill px-3 fw-semibold text-nowrap">Đăng nhập</a>
                        <a href="register" class="btn btn-warning btn-sm rounded-pill px-3 fw-bold text-dark text-nowrap">Đăng ký</a>
                    </c:when>
                    <c:otherwise>
                        <div class="dropdown">
                            <button class="btn btn-light border btn-sm dropdown-toggle rounded-pill px-3 text-nowrap text-dark" type="button" data-bs-toggle="dropdown" aria-expanded="false">
                                <i class="fa-solid fa-circle-user me-1" style="color: #d97706;"></i> Xin chào, <strong>${user.name}</strong>
                            </button>
                            <ul class="dropdown-menu dropdown-menu-end shadow border-0 rounded-3">
                                <c:if test="${user.role != null && user.role.contains('admin')}">
                                    <li><a class="dropdown-item fw-bold" style="color: #d97706;" href="admin">Trang Quản trị</a></li>
                                    <li><hr class="dropdown-divider"></li>
                                    </c:if>
                                <li><a class="dropdown-item" href="profile"><i class="fa-solid fa-user-gear me-2 text-warning"></i>Hồ sơ cá nhân</a></li>
                                <li><a class="dropdown-item" href="order-history"><i class="fa-solid fa-clock-rotate-left me-2 text-warning"></i>Lịch sử đơn hàng</a></li>
                                <li><hr class="dropdown-divider"></li>
                                <li><a class="dropdown-item text-danger fw-semibold" href="logout">
                                        <i class="fa-solid fa-right-from-bracket me-1"></i> Đăng xuất
                                    </a></li>
                            </ul>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</nav>