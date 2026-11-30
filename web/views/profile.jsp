<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<c:import url="./inc/header.jsp"/>
<c:import url="./inc/navbar.jsp"/>

<div class="container py-5" style="min-height: 75vh;">
    <div class="row g-4">
        <!-- Cột trái: Thẻ thông tin tóm tắt & Điều hướng -->
        <div class="col-lg-4">
            <div class="card border-0 shadow-sm rounded-4 overflow-hidden">
                <div class="p-4 text-center text-white" style="background: linear-gradient(135deg, #1e293b 0%, #0f172a 100%);">
                    <div class="mx-auto mb-3 rounded-circle d-flex align-items-center justify-content-center fw-bold fs-2 text-dark bg-warning shadow"
                         style="width: 80px; height: 80px;">
                        ${fn:toUpperCase(fn:substring(user.name, 0, 1))}
                    </div>
                    <h5 class="fw-bold mb-1">${user.name}</h5>
                    <p class="small text-white-50 mb-2">${user.email}</p>
                    <span class="badge rounded-pill ${user.role != null && user.role.contains('admin') ? 'bg-danger' : 'bg-warning text-dark'} px-3 py-1">
                        <i class="fa-solid ${user.role != null && user.role.contains('admin') ? 'fa-shield-halved' : 'fa-music'} me-1"></i>
                        ${user.role != null && user.role.contains('admin') ? 'Quản trị viên' : 'Thành viên Harmony'}
                    </span>
                </div>

                <div class="list-group list-group-flush p-2">
                    <a href="profile" class="list-group-item list-group-item-action border-0 rounded-3 fw-semibold active bg-warning text-dark mb-1">
                        <i class="fa-solid fa-user-gear me-2"></i> Hồ sơ cá nhân & Bảo mật
                    </a>
                    <a href="order-history" class="list-group-item list-group-item-action border-0 rounded-3 fw-semibold mb-1">
                        <i class="fa-solid fa-clock-rotate-left me-2 text-warning"></i> Lịch sử đơn hàng của tôi
                    </a>
                    <a href="cart" class="list-group-item list-group-item-action border-0 rounded-3 fw-semibold mb-1">
                        <i class="fa-solid fa-cart-shopping me-2 text-warning"></i> Giỏ hàng hiện tại
                    </a>
                    <c:if test="${user.role != null && user.role.contains('admin')}">
                        <a href="admin" class="list-group-item list-group-item-action border-0 rounded-3 fw-semibold mb-1">
                            <i class="fa-solid fa-screwdriver-wrench me-2 text-danger"></i> Bảng điều khiển Admin
                        </a>
                    </c:if>
                    <hr class="my-2">
                    <a href="logout" class="list-group-item list-group-item-action border-0 rounded-3 text-danger fw-semibold">
                        <i class="fa-solid fa-right-from-bracket me-2"></i> Đăng xuất
                    </a>
                </div>
            </div>
        </div>

        <!-- Cột phải: Form cập nhật thông tin & Đổi mật khẩu -->
        <div class="col-lg-8">
            <!-- Card 1: Thông tin cá nhân -->
            <div class="card border-0 shadow-sm rounded-4 p-4 mb-4">
                <div class="d-flex align-items-center justify-content-between border-bottom pb-3 mb-4">
                    <div>
                        <h5 class="fw-bold mb-1"><i class="fa-solid fa-id-card me-2" style="color: #d97706;"></i>Thông tin cá nhân</h5>
                        <p class="text-muted small mb-0">Quản lý thông tin liên hệ dùng để giao hàng và nhận thông báo đơn hàng</p>
                    </div>
                </div>

                <c:if test="${not empty profile_success}">
                    <div class="alert alert-success alert-dismissible fade show small fw-semibold" role="alert">
                        <i class="fa-solid fa-circle-check me-1"></i> ${profile_success}
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                    <c:remove var="profile_success" scope="session"/>
                </c:if>
                <c:if test="${not empty profile_error}">
                    <div class="alert alert-danger alert-dismissible fade show small fw-semibold" role="alert">
                        <i class="fa-solid fa-circle-exclamation me-1"></i> ${profile_error}
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                    <c:remove var="profile_error" scope="session"/>
                </c:if>

                <form action="profile" method="post">
                    <input type="hidden" name="action" value="update_info">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label small fw-bold text-secondary">Họ và tên</label>
                            <input type="text" name="name" value="${user.name}" class="form-control rounded-3" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-bold text-secondary">Số điện thoại (10 số)</label>
                            <input type="text" name="phone" value="${user.phone}" class="form-control rounded-3" required maxlength="10">
                        </div>
                        <div class="col-12">
                            <label class="form-label small fw-bold text-secondary">Địa chỉ Email (Tài khoản định danh)</label>
                            <input type="email" value="${user.email}" class="form-control rounded-3 bg-light text-muted" readonly disabled>
                            <div class="form-text small">Email được dùng để đăng nhập và khôi phục tài khoản nên không thể thay đổi.</div>
                        </div>
                        <div class="col-12 text-end mt-4">
                            <button type="submit" class="btn btn-warning fw-bold px-4 rounded-pill text-dark shadow-sm">
                                <i class="fa-solid fa-floppy-disk me-1"></i> Lưu thay đổi
                            </button>
                        </div>
                    </div>
                </form>
            </div>

            <!-- Card 2: Đổi mật khẩu -->
            <div class="card border-0 shadow-sm rounded-4 p-4">
                <div class="border-bottom pb-3 mb-4">
                    <h5 class="fw-bold mb-1"><i class="fa-solid fa-key me-2" style="color: #d97706;"></i>Đổi mật khẩu</h5>
                    <p class="text-muted small mb-0">Nên sử dụng mật khẩu mạnh từ 6 ký tự trở lên để bảo vệ tài khoản</p>
                </div>

                <c:if test="${not empty pass_success}">
                    <div class="alert alert-success alert-dismissible fade show small fw-semibold" role="alert">
                        <i class="fa-solid fa-circle-check me-1"></i> ${pass_success}
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                    <c:remove var="pass_success" scope="session"/>
                </c:if>
                <c:if test="${not empty pass_error}">
                    <div class="alert alert-danger alert-dismissible fade show small fw-semibold" role="alert">
                        <i class="fa-solid fa-circle-exclamation me-1"></i> ${pass_error}
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                    <c:remove var="pass_error" scope="session"/>
                </c:if>

                <form action="profile" method="post">
                    <input type="hidden" name="action" value="change_password">
                    <div class="row g-3">
                        <div class="col-12">
                            <label class="form-label small fw-bold text-secondary">Mật khẩu hiện tại</label>
                            <input type="password" name="currentPassword" class="form-control rounded-3" required placeholder="Nhập mật khẩu đang dùng">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-bold text-secondary">Mật khẩu mới</label>
                            <input type="password" name="newPassword" class="form-control rounded-3" required placeholder="Tối thiểu 6 ký tự">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-bold text-secondary">Xác nhận mật khẩu mới</label>
                            <input type="password" name="confirmPassword" class="form-control rounded-3" required placeholder="Nhập lại mật khẩu mới">
                        </div>
                        <div class="col-12 text-end mt-4">
                            <button type="submit" class="btn btn-dark fw-bold px-4 rounded-pill shadow-sm">
                                <i class="fa-solid fa-lock me-1"></i> Cập nhật mật khẩu
                            </button>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<c:import url="./inc/footer.jsp"/>