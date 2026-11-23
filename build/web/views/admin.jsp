<%-- 
    Document   : admin
    Created on : 22 thg 11, 2026, 21:33:40
    Author     : macbookair
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:import url="/views/inc/header.jsp"/>
<c:import url="/views/inc/navbar.jsp"/>

<div class="container my-4">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h3 class="fw-bold text-dark m-0">BẢNG ĐIỀU KHIỂN QUẢN TRỊ (ADMIN)</h3>
        <a href="home" class="btn btn-outline-secondary btn-sm">Về trang bán hàng</a>
    </div>

    <!-- Thanh chuyển Tab giữa Sản phẩm và Đơn hàng -->
    <ul class="nav nav-tabs mb-4" id="adminTab" role="tablist">
        <li class="nav-item" role="presentation">
            <button class="nav-link fw-bold ${activeTab != 'orders' ? 'active' : ''}" id="products-tab" data-bs-toggle="tab" data-bs-target="#products-pane" type="button" role="tab">
                Quản lý Nhạc cụ (${listProduct.size()})
            </button>
        </li>
        <li class="nav-item" role="presentation">
            <button class="nav-link fw-bold ${activeTab == 'orders' ? 'active' : ''}" id="orders-tab" data-bs-toggle="tab" data-bs-target="#orders-pane" type="button" role="tab">
                Quản lý Đơn hàng (${listOrder.size()})
            </button>
        </li>
    </ul>

    <div class="tab-content" id="adminTabContent">
        <!-- TAB 1: QUẢN LÝ NHẠC CỤ -->
        <div class="tab-pane fade ${activeTab != 'orders' ? 'show active' : ''}" id="products-pane" role="tabpanel">
            <div class="row">
                <!-- Form Thêm / Sửa -->
                <div class="col-md-4 mb-4">
                    <div class="card shadow-sm">
                        <div class="card-header bg-dark text-warning fw-bold">
                            ${editProduct != null ? 'CẬP NHẬT NHẠC CỤ' : 'THÊM NHẠC CỤ MỚI'}
                        </div>
                        <div class="card-body">
                            <form action="admin" method="post" enctype="multipart/form-data">
                                <input type="hidden" name="id" value="${editProduct.id}">
                                <input type="hidden" name="oldImage" value="${editProduct.image}">

                                <div class="mb-2">
                                    <label class="form-label small fw-bold">Tên nhạc cụ</label>
                                    <input type="text" name="name" class="form-control form-control-sm" value="${editProduct.name}" required>
                                </div>
                                <div class="row mb-2">
                                    <div class="col">
                                        <label class="form-label small fw-bold">Thương hiệu</label>
                                        <input type="text" name="brand" class="form-control form-control-sm" value="${editProduct.brand}" required>
                                    </div>
                                    <div class="col">
                                        <label class="form-label small fw-bold">Danh mục</label>
                                        <select name="category_id" class="form-select form-select-sm">
                                            <c:forEach items="${listCategory}" var="c">
                                                <option value="${c.id}" ${editProduct.id_category == c.id ? 'selected' : ''}>${c.name}</option>
                                            </c:forEach>
                                        </select>
                                    </div>
                                </div>
                                <div class="row mb-2">
                                    <div class="col">
                                        <label class="form-label small fw-bold">Giá bán (VNĐ)</label>
                                        <input type="number" name="price" class="form-control form-control-sm" value="${editProduct.price}" required>
                                    </div>
                                    <div class="col">
                                        <label class="form-label small fw-bold">Tồn kho</label>
                                        <input type="number" name="quantity" class="form-control form-control-sm" value="${editProduct.quantity}" required>
                                    </div>
                                </div>
                                <div class="mb-2">
                                    <label class="form-label small fw-bold">Chọn hình ảnh sản phẩm</label>
                                    <input type="file" name="imageFile" class="form-control form-control-sm" accept="image/*" ${editProduct == null ? 'required' : ''}>
                                    <c:if test="${editProduct != null && not empty editProduct.image}">
                                        <div class="mt-2 d-flex align-items-center gap-2">
                                            <img src="${pageContext.request.contextPath}/asset/images/${editProduct.image}" width="45" height="45" class="border rounded" style="object-fit: contain;">
                                            <small class="text-muted">Ảnh hiện tại (bỏ trống nếu không đổi)</small>
                                        </div>
                                    </c:if>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label small fw-bold">Mô tả kỹ thuật</label>
                                    <textarea name="description" class="form-control form-control-sm" rows="3">${editProduct.description}</textarea>
                                </div>
                                <button type="submit" class="btn btn-warning w-100 fw-bold">
                                    ${editProduct != null ? 'Lưu thay đổi' : 'Thêm sản phẩm'}
                                </button>
                                <c:if test="${editProduct != null}">
                                    <a href="admin?tab=products" class="btn btn-outline-secondary btn-sm w-100 mt-2">Hủy sửa</a>
                                </c:if>
                            </form>
                        </div>
                    </div>
                </div>

                <!-- Danh sách sản phẩm -->
                <div class="col-md-8">
                    <div class="table-responsive bg-white rounded shadow-sm p-2">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-dark">
                                <tr>
                                    <th>ID</th>
                                    <th>Ảnh</th>
                                    <th>Tên nhạc cụ</th>
                                    <th>Giá bán</th>
                                    <th>Kho</th>
                                    <th>Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${listProduct}" var="p">
                                    <tr>
                                        <td>${p.id}</td>
                                        <td><img src="${pageContext.request.contextPath}/asset/images/${p.image}" width="45" height="45" style="object-fit: contain;"></td>
                                        <td>
                                            <div class="fw-bold">${p.name}</div>
                                            <small class="text-muted">${p.brand}</small>
                                        </td>
                                        <td class="text-danger fw-bold"><fmt:formatNumber value="${p.price}" pattern="#,###"/> đ</td>
                                        <td>${p.quantity}</td>
                                        <td>
                                            <a href="admin?action=editProduct&id=${p.id}" class="btn btn-sm btn-outline-primary">Sửa</a>
                                            <a href="admin?action=deleteProduct&id=${p.id}" class="btn btn-sm btn-outline-danger" onclick="return confirm('Xóa sản phẩm này?')">Xóa</a>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>

        <!-- TAB 2: QUẢN LÝ ĐƠN HÀNG -->
        <div class="tab-pane fade ${activeTab == 'orders' ? 'show active' : ''}" id="orders-pane" role="tabpanel">
            <div class="table-responsive bg-white rounded shadow-sm p-3">
                <table class="table table-bordered table-hover align-middle mb-0">
                    <thead class="table-dark">
                        <tr>
                            <th>Mã đơn</th>
                            <th>Ngày đặt</th>
                            <th>SĐT & Địa chỉ giao hàng</th>
                            <th>Tổng tiền</th>
                            <th>Trạng thái</th>
                            <th>Cập nhật trạng thái</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${listOrder}" var="o">
                            <tr>
                                <td class="fw-bold">#${o.id}</td>
                                <td><fmt:formatDate value="${o.orderDate}" pattern="dd/MM/yyyy HH:mm"/></td>
                                <td>
                                    <div><strong>SĐT:</strong> ${o.phone}</div>
                                    <div class="small text-muted">${o.shippingAddress}</div>
                                </td>
                                <td class="text-danger fw-bold"><fmt:formatNumber value="${o.totalMoney}" pattern="#,###"/> VNĐ</td>
                                <td><span class="badge bg-info text-dark">${o.status}</span></td>
                                <td>
                                    <form action="admin" method="post" class="d-flex gap-2">
                                        <input type="hidden" name="action" value="updateOrder">
                                        <input type="hidden" name="orderId" value="${o.id}">
                                        <select name="status" class="form-select form-select-sm">
                                            <option value="Chờ xác nhận" ${o.status == 'Chờ xác nhận' ? 'selected' : ''}>Chờ xác nhận</option>
                                            <option value="Đang giao hàng" ${o.status == 'Đang giao hàng' ? 'selected' : ''}>Đang giao hàng</option>
                                            <option value="Đã giao" ${o.status == 'Đã giao' ? 'selected' : ''}>Đã giao</option>
                                            <option value="Đã hủy" ${o.status == 'Đã hủy' ? 'selected' : ''}>Đã hủy</option>
                                        </select>
                                        <button type="submit" class="btn btn-sm btn-dark">Lưu</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<c:import url="/views/inc/footer.jsp"/>
