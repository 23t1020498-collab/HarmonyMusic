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


<c:set var="totalRevenue" value="0" />
<c:set var="pendingCount" value="0" />
<c:forEach items="${listOrder}" var="ord">
    <c:if test="${ord.status != 'Đã hủy' && ord.status != 'Đã hoàn tiền'}">
        <c:set var="totalRevenue" value="${totalRevenue + ord.totalMoney}" />
    </c:if>
    <c:if test="${ord.status == 'Chờ xử lý' || ord.status == 'Chờ xác nhận' || ord.status == 'Yêu cầu hoàn hàng'}">
        <c:set var="pendingCount" value="${pendingCount + 1}" />
    </c:if>
</c:forEach>

<div class="adm-page">
    <div class="adm-topbar">
        <div>
            <h4 class="fw-bold text-dark m-0">Quản trị cửa hàng Harmony Music</h4>
            <small class="text-muted">Quản lý danh mục nhạc cụ, tồn kho và xử lý đơn đặt hàng</small>
        </div>
        <a href="home" class="btn btn-outline-dark btn-sm px-3">
            <i class="fa-solid fa-arrow-left me-1"></i> Trang bán hàng
        </a>
    </div>

    <c:if test="${not empty sessionScope.admin_msg}">
        <div class="alert alert-success py-2 px-3 small">${sessionScope.admin_msg}</div>
        <c:remove var="admin_msg" scope="session"/>
    </c:if>
    <c:if test="${not empty sessionScope.admin_err}">
        <div class="alert alert-danger py-2 px-3 small">${sessionScope.admin_err}</div>
        <c:remove var="admin_err" scope="session"/>
    </c:if>

    <!-- 4 Ô Thống Kê Tối Giản -->
    <div class="row g-3 mb-4">
        <div class="col-6 col-md-3">
            <div class="adm-kpi">
                <div class="adm-kpi-label">Sản phẩm</div>
                <div class="adm-kpi-val">${listProduct.size()}</div>
            </div>
        </div>
        <div class="col-6 col-md-3">
            <div class="adm-kpi">
                <div class="adm-kpi-label">Tổng đơn hàng</div>
                <div class="adm-kpi-val">${listOrder.size()}</div>
            </div>
        </div>
        <div class="col-6 col-md-3">
            <div class="adm-kpi">
                <div class="adm-kpi-label">Cần xử lý / Hoàn</div>
                <div class="adm-kpi-val text-warning">${pendingCount}</div>
            </div>
        </div>
        <div class="col-6 col-md-3">
            <div class="adm-kpi">
                <div class="adm-kpi-label">Doanh thu</div>
                <div class="adm-kpi-val text-success"><fmt:formatNumber value="${totalRevenue}" pattern="#,###"/> đ</div>
            </div>
        </div>
    </div>

    <!-- Tabs -->
    <ul class="nav adm-nav" id="adminTab" role="tablist">
        <li class="nav-item" role="presentation">
            <button class="nav-link ${activeTab != 'orders' ? 'active' : ''}" id="products-tab" data-bs-toggle="tab" data-bs-target="#products-pane" type="button" role="tab">
                Nhạc cụ (${listProduct.size()})
            </button>
        </li>
        <li class="nav-item" role="presentation">
            <button class="nav-link ${activeTab == 'orders' ? 'active' : ''}" id="orders-tab" data-bs-toggle="tab" data-bs-target="#orders-pane" type="button" role="tab">
                Đơn hàng (${listOrder.size()})
            </button>
        </li>
    </ul>

    <div class="tab-content" id="adminTabContent">
        <!-- TAB 1: NHẠC CỤ -->
        <div class="tab-pane fade ${activeTab != 'orders' ? 'show active' : ''}" id="products-pane" role="tabpanel">
            <div class="row g-4">
                <div class="col-lg-4">
                    <div class="adm-box">
                        <div class="adm-box-head">
                            <span>${editProduct != null ? 'Cập nhật nhạc cụ #' : 'Thêm nhạc cụ mới'}${editProduct != null ? editProduct.id : ''}</span>
                        </div>
                        <div class="p-3">
                            <form action="admin" method="post" enctype="multipart/form-data">
                                <input type="hidden" name="id" value="${editProduct.id}">
                                <input type="hidden" name="oldImage" value="${editProduct.image}">

                                <div class="mb-2">
                                    <label class="form-label small fw-semibold">Tên nhạc cụ</label>
                                    <input type="text" name="name" class="form-control form-control-sm" value="${editProduct.name}" required>
                                </div>
                                <div class="row g-2 mb-2">
                                    <div class="col-6">
                                        <label class="form-label small fw-semibold">Thương hiệu</label>
                                        <input type="text" name="brand" list="brandList" class="form-control form-control-sm" 
                                               value="${editProduct.brand}" placeholder="Chọn hoặc nhập mới..." autocomplete="off" required>

                                        <datalist id="brandList">
                                            <c:set var="addedBrands" value="," />
                                            <c:forEach items="${listProduct}" var="p">
                                                <c:set var="brandToken" value=",${p.brand}," />
                                                <c:if test="${not empty p.brand && !addedBrands.contains(brandToken)}">
                                                    <option value="${p.brand}">
                                                        <c:set var="addedBrands" value="${addedBrands}${p.brand}," />
                                                    </c:if>
                                                </c:forEach>
                                        </datalist>
                                    </div>
                                    <div class="col-6">
                                        <label class="form-label small fw-semibold">Danh mục</label>
                                        <select name="category_id" class="form-select form-select-sm">
                                            <c:forEach items="${listCategory}" var="c">
                                                <option value="${c.id}" ${editProduct.id_category == c.id ? 'selected' : ''}>${c.name}</option>
                                            </c:forEach>
                                        </select>
                                    </div>
                                </div>
                                <div class="row g-2 mb-2">
                                    <div class="col-7">
                                        <label class="form-label small fw-semibold">Giá bán (VNĐ)</label>
                                        <input type="number" name="price" class="form-control form-control-sm" value="${editProduct.price}" required>
                                    </div>
                                    <div class="col-5">
                                        <label class="form-label small fw-semibold">Tồn kho</label>
                                        <input type="number" name="quantity" class="form-control form-control-sm" value="${editProduct.quantity}" required>
                                    </div>
                                </div>
                                <div class="mb-2">
                                    <label class="form-label small fw-semibold">Hình ảnh</label>
                                    <input type="file" name="imageFile" class="form-control form-control-sm" accept="image/*" ${editProduct == null ? 'required' : ''}>
                                    <c:if test="${editProduct != null && not empty editProduct.image}">
                                        <div class="mt-2 d-flex align-items-center gap-2">
                                            <img src="${pageContext.request.contextPath}/asset/images/${editProduct.image}" width="40" height="40" class="border rounded" style="object-fit: contain;">
                                            <small class="text-muted">Ảnh hiện tại</small>
                                        </div>
                                    </c:if>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label small fw-semibold">Mô tả kỹ thuật</label>
                                    <textarea name="description" class="form-control form-control-sm" rows="3">${editProduct.description}</textarea>
                                </div>
                                <button type="submit" class="btn btn-dark btn-sm w-100 py-2 fw-semibold">
                                    ${editProduct != null ? 'Lưu thay đổi' : 'Thêm sản phẩm'}
                                </button>
                                <c:if test="${editProduct != null}">
                                    <a href="admin?tab=products" class="btn btn-light border btn-sm w-100 mt-2">Hủy sửa</a>
                                </c:if>
                            </form>
                        </div>
                    </div>
                </div>

                <div class="col-lg-8">
                    <div class="adm-box">
                        <div class="adm-box-head flex-wrap gap-2">
                            <span>Danh sách nhạc cụ</span>
                            <input type="text" id="productSearchInput" onkeyup="filterAdminProducts()" class="form-control form-control-sm" style="max-width: 220px;" placeholder="Tìm tên đàn, hãng...">
                        </div>
                        <div class="table-responsive">
                            <table class="table adm-table mb-0" id="adminProductTable">
                                <thead>
                                    <tr>
                                        <th>ID</th>
                                        <th>Ảnh</th>
                                        <th>Tên nhạc cụ</th>
                                        <th>Giá bán</th>
                                        <th>Kho</th>
                                        <th class="text-end">Thao tác</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach items="${listProduct}" var="p">
                                        <tr>
                                            <td class="text-muted">#${p.id}</td>
                                            <td><img src="${pageContext.request.contextPath}/asset/images/${p.image}" class="order-item-img"></td>
                                            <td>
                                                <div class="fw-semibold text-dark">${p.name}</div>
                                                <small class="text-muted">${p.brand}</small>
                                            </td>
                                            <td class="fw-semibold text-danger"><fmt:formatNumber value="${p.price}" pattern="#,###"/> đ</td>
                                            <td>
                                                <span class="badge ${p.quantity == 0 ? 'bg-danger-subtle text-danger' : 'bg-light text-dark border'}">
                                                    ${p.quantity}
                                                </span>
                                            </td>
                                            <td class="text-end text-nowrap">
                                                <a href="admin?action=editProduct&id=${p.id}" class="btn btn-sm btn-light border">Sửa</a>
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
        </div>

        <!-- TAB 2: ĐƠN HÀNG (CÓ CHI TIẾT SẢN PHẨM & KHÓA TRẠNG THÁI) -->
        <div class="tab-pane fade ${activeTab == 'orders' ? 'show active' : ''}" id="orders-pane" role="tabpanel">
            <div class="adm-box">
                <div class="adm-box-head">
                    <span>Danh sách đơn hàng</span>
                </div>
                <div class="table-responsive">
                    <table class="table adm-table mb-0">
                        <thead>
                            <tr>
                                <th>Mã đơn</th>
                                <th>Sản phẩm đã đặt</th>
                                <th>Khách hàng & Giao hàng</th>
                                <th>Tổng tiền</th>
                                <th>Trạng thái</th>
                                <th>Xử lý đơn</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${listOrder}" var="o">
                                <tr>
                                    <td>
                                        <div class="fw-bold text-dark">#${o.id}</div>
                                        <small class="text-muted"><fmt:formatDate value="${o.orderDate}" pattern="dd/MM/yyyy HH:mm"/></small>
                                    </td>
                                    <td style="min-width: 270px;">
                                        <c:forEach items="${o.details}" var="d">
                                            <div class="order-item-row">
                                                <img src="${pageContext.request.contextPath}/asset/images/${d.productImage}" class="order-item-img">
                                                <div class="small lh-sm">
                                                    <div class="fw-semibold text-dark">${d.productName}</div>
                                                    <div class="text-muted">
                                                        SL: <strong>x${d.quantity}</strong> · <fmt:formatNumber value="${d.price}" pattern="#,###"/> đ
                                                    </div>
                                                </div>
                                            </div>
                                        </c:forEach>
                                    </td>
                                    <td style="max-width: 220px;">
                                        <div class="fw-semibold text-dark">${o.phone}</div>
                                        <div class="small text-muted">${o.shippingAddress}</div>
                                    </td>
                                    <td class="fw-bold text-danger text-nowrap">
                                        <fmt:formatNumber value="${o.totalMoney}" pattern="#,###"/> đ
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${o.status == 'Chờ xử lý' || o.status == 'Chờ xác nhận'}">
                                                <span class="badge bg-warning-subtle text-warning-emphasis border border-warning-subtle">${o.status}</span>
                                            </c:when>
                                            <c:when test="${o.status == 'Đang giao hàng'}">
                                                <span class="badge bg-primary-subtle text-primary border border-primary-subtle">${o.status}</span>
                                            </c:when>
                                            <c:when test="${o.status == 'Đã giao'}">
                                                <span class="badge bg-success-subtle text-success border border-success-subtle">${o.status}</span>
                                            </c:when>
                                            <c:when test="${o.status == 'Yêu cầu hoàn hàng'}">
                                                <span class="badge bg-warning text-dark">${o.status}</span>
                                                <c:if test="${not empty o.returnReason}">
                                                    <div class="small text-danger mt-1" style="max-width: 210px; white-space: normal;">
                                                        <strong>Lý do:</strong> ${o.returnReason}
                                                    </div>
                                                </c:if>
                                            </c:when>
                                            <c:when test="${o.status == 'Đã hoàn tiền'}">
                                                <span class="badge bg-secondary">${o.status}</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-danger-subtle text-danger border border-danger-subtle">${o.status}</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <%-- 1. Đơn đã hủy hoặc đã hoàn tiền -> KHÓA CỨNG --%>
                                            <c:when test="${o.status == 'Đã hủy' || o.status == 'Đã hoàn tiền'}">
                                                <span class="text-muted small fst-italic">Đã đóng đơn</span>
                                            </c:when>

                                            <%-- 2. Khách gửi yêu cầu hoàn hàng -> Admin Duyệt hoàn (cộng kho) hoặc Từ chối --%>
                                            <c:when test="${o.status == 'Yêu cầu hoàn hàng'}">
                                                <div class="d-flex gap-1">
                                                    <form action="admin" method="post" onsubmit="return confirm('Xác nhận hoàn hàng & cộng lại tồn kho cho đơn #${o.id}?');">
                                                        <input type="hidden" name="action" value="updateOrder">
                                                        <input type="hidden" name="orderId" value="${o.id}">
                                                        <input type="hidden" name="status" value="Đã hoàn tiền">
                                                        <button type="submit" class="btn btn-sm btn-success">Duyệt hoàn</button>
                                                    </form>
                                                    <form action="admin" method="post" onsubmit="return confirm('Từ chối yêu cầu hoàn hàng đơn #${o.id}?');">
                                                        <input type="hidden" name="action" value="updateOrder">
                                                        <input type="hidden" name="orderId" value="${o.id}">
                                                        <input type="hidden" name="status" value="Đã giao">
                                                        <button type="submit" class="btn btn-sm btn-outline-secondary">Từ chối</button>
                                                    </form>
                                                </div>
                                            </c:when>

                                            <%-- 3. Đơn đang xử lý / giao -> Chỉ chọn tiến trình giao hàng --%>
                                            <c:otherwise>
                                                <form action="admin" method="post" class="d-flex gap-2">
                                                    <input type="hidden" name="action" value="updateOrder">
                                                    <input type="hidden" name="orderId" value="${o.id}">
                                                    <select name="status" class="form-select form-select-sm" style="min-width: 145px;">
                                                        <option value="Chờ xử lý" ${o.status == 'Chờ xử lý' ? 'selected' : ''}>Chờ xử lý</option>
                                                        <option value="Chờ xác nhận" ${o.status == 'Chờ xác nhận' ? 'selected' : ''}>Chờ xác nhận</option>
                                                        <option value="Đang giao hàng" ${o.status == 'Đang giao hàng' ? 'selected' : ''}>Đang giao hàng</option>
                                                        <option value="Đã giao" ${o.status == 'Đã giao' ? 'selected' : ''}>Đã giao</option>
                                                    </select>
                                                    <button type="submit" class="btn btn-sm btn-dark">Lưu</button>
                                                </form>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<c:import url="/views/inc/footer.jsp"/>