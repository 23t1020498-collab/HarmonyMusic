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

<c:set var="mainImgSrc" value="${product.image.startsWith('http') ? product.image : pageContext.request.contextPath.concat('/asset/images/').concat(product.image)}" />

<div class="container my-5">
    <nav aria-label="breadcrumb" class="mb-4">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="home" class="text-decoration-none">Trang chủ</a></li>
            <li class="breadcrumb-item active" aria-current="page">${product.name}</li>
        </ol>
    </nav>

    <div class="card shadow-sm border-0 p-4 rounded-4">
        <div class="row g-5">
            <!-- Cột ảnh sản phẩm + 4 ảnh con + 1 video review -->
            <div class="col-md-5">
                <!-- Khung hiển thị chính (Ảnh lớn hoặc Video) -->
                <div class="d-flex align-items-center justify-content-center bg-white border rounded-4 overflow-hidden p-3 position-relative" style="height: 390px;">
                    <img id="mainProductImage" src="${mainImgSrc}"
                         class="w-100 h-100"
                         style="max-height: 360px; object-fit: contain; transition: transform 0.35s ease, transform-origin 0.35s ease;"
                         onerror="this.src='https://placehold.co/400x400?text=Music+Instrument'"/>

                    <div id="mainVideoWrapper" class="w-100 h-100 d-none">
                        <iframe id="productYoutubeIframe" class="w-100 h-100 rounded-3"
                                src=""
                                data-src="https://www.youtube.com/embed/${demoYoutubeId}?autoplay=1&rel=0"
                                title="Video trải nghiệm âm thanh ${product.name}"
                                frameborder="0"
                                allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                                allowfullscreen></iframe>
                    </div>
                </div>

                <!-- Hàng 4 ảnh con + 1 nút Video ở phía dưới -->
                <div class="d-flex justify-content-between align-items-center gap-2 mt-3">
                    <!-- Ảnh 1: Toàn cảnh -->
                    <div class="gallery-thumb active p-1" onclick="showProductAngle(this, 'scale(1)', 'center center')" title="Toàn cảnh sản phẩm">
                        <img src="${mainImgSrc}" class="w-100 h-100" style="object-fit: contain;"
                             onerror="this.src='https://placehold.co/80x80?text=1'">
                    </div>

                    <!-- Ảnh 2: Góc cận đầu cần / chi tiết trên -->
                    <div class="gallery-thumb p-1" onclick="showProductAngle(this, 'scale(1.85)', 'top center')" title="Chi tiết phần trên">
                        <img src="${mainImgSrc}" class="w-100 h-100" style="object-fit: contain; transform: scale(1.7); transform-origin: top center;"
                             onerror="this.src='https://placehold.co/80x80?text=2'">
                    </div>

                    <!-- Ảnh 3: Góc cận thân đàn / trung tâm -->
                    <div class="gallery-thumb p-1" onclick="showProductAngle(this, 'scale(1.9)', 'center center')" title="Chi tiết thân & bề mặt">
                        <img src="${mainImgSrc}" class="w-100 h-100" style="object-fit: contain; transform: scale(1.8); transform-origin: center center;"
                             onerror="this.src='https://placehold.co/80x80?text=3'">
                    </div>

                    <!-- Ảnh 4: Góc cận phần dưới / thùng đàn -->
                    <div class="gallery-thumb p-1" onclick="showProductAngle(this, 'scale(1.85)', 'bottom center')" title="Chi tiết phần dưới">
                        <img src="${mainImgSrc}" class="w-100 h-100" style="object-fit: contain; transform: scale(1.7); transform-origin: bottom center;"
                             onerror="this.src='https://placehold.co/80x80?text=4'">
                    </div>

                    <!-- Ô thứ 5: Video Review & Test âm thanh -->
                    <div class="gallery-thumb d-flex flex-column align-items-center justify-content-center bg-dark text-white"
                         onclick="showProductVideo(this)" title="Xem video test âm thanh">
                        <i class="fa-brands fa-youtube text-danger fs-4"></i>
                        <span style="font-size: 0.65rem; font-weight: 700;">VIDEO</span>
                    </div>
                </div>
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

                <h2 class="fw-bold mb-2">${product.name}</h2>

                <!-- Tóm tắt điểm sao nhanh -->
                <div class="d-flex align-items-center gap-2 mb-3 small">
                    <span class="text-warning fw-bold">
                        <i class="fa-solid fa-star"></i> ${avgRating} / 5.0
                    </span>
                    <span class="text-muted">|</span>
                    <a href="#reviewSection" class="text-decoration-none text-secondary fw-semibold">
                        ${reviews.size()} đánh giá từ khách hàng
                    </a>
                </div>
                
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

    <!-- ================= KHU VỰC ĐÁNH GIÁ & NHẬN XÉT SẢN PHẨM ================= -->
    <div id="reviewSection" class="card shadow-sm border-0 p-4 rounded-4 mt-5">
        <h4 class="fw-bold border-bottom pb-3 mb-4">
            <i class="fa-solid fa-star text-warning me-2"></i>Đánh giá & Nhận xét (${reviews.size()})
        </h4>

        <c:if test="${param.reviewed == '1'}">
            <div class="alert alert-success py-2 small fw-semibold">
                <i class="fa-solid fa-circle-check me-1"></i> Cảm ơn bạn đã gửi đánh giá cho sản phẩm này!
            </div>
        </c:if>

        <div class="row g-4">
            <!-- Cột trái: Điểm tổng hợp + Form viết đánh giá -->
            <div class="col-lg-5">
                <div class="p-4 rounded-4 bg-light border text-center mb-4">
                    <div class="display-4 fw-bold text-warning mb-1">${avgRating}<span class="fs-4 text-muted">/5</span></div>
                    <div class="text-warning fs-5 mb-2">
                        <i class="fa-solid fa-star"></i>
                        <i class="fa-solid fa-star"></i>
                        <i class="fa-solid fa-star"></i>
                        <i class="fa-solid fa-star"></i>
                        <i class="fa-solid fa-star-half-stroke"></i>
                    </div>
                    <div class="small text-muted">Dựa trên <strong>${reviews.size()}</strong> lượt nhận xét thực tế</div>
                </div>

                <div class="p-4 rounded-4 border bg-white">
                    <h6 class="fw-bold mb-3">Gửi đánh giá của bạn</h6>
                    <c:choose>
                        <c:when test="${user == null}">
                            <p class="small text-muted mb-3">Vui lòng đăng nhập tài khoản để gửi đánh giá về nhạc cụ này.</p>
                            <a href="login" class="btn btn-outline-dark btn-sm rounded-pill px-4 fw-semibold">Đăng nhập ngay</a>
                        </c:when>
                        <c:otherwise>
                            <form action="detail" method="post">
                                <input type="hidden" name="action" value="review">
                                <input type="hidden" name="id_product" value="${product.id}">

                                <div class="mb-2">
                                    <label class="form-label small fw-semibold d-block mb-0">Chọn mức độ hài lòng:</label>
                                    <div class="star-selector d-inline-flex flex-row-reverse justify-content-end gap-1">
                                        <input type="radio" name="rating" id="star5" value="5" checked><label for="star5" title="5 sao - Tuyệt vời">&#9733;</label>
                                        <input type="radio" name="rating" id="star4" value="4"><label for="star4" title="4 sao - Rất tốt">&#9733;</label>
                                        <input type="radio" name="rating" id="star3" value="3"><label for="star3" title="3 sao - Bình thường">&#9733;</label>
                                        <input type="radio" name="rating" id="star2" value="2"><label for="star2" title="2 sao - Chưa ưng ý">&#9733;</label>
                                        <input type="radio" name="rating" id="star1" value="1"><label for="star1" title="1 sao - Kém">&#9733;</label>
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <textarea name="comment" rows="3" class="form-control" required
                                              placeholder="Chia sẻ cảm nhận về chất âm, độ hoàn thiện, phụ kiện đi kèm..."></textarea>
                                </div>

                                <button type="submit" class="btn btn-warning w-100 fw-bold rounded-pill">
                                    <i class="fa-solid fa-paper-plane me-1"></i> Gửi đánh giá
                                </button>
                            </form>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <!-- Cột phải: Danh sách bình luận của khách hàng -->
            <div class="col-lg-7">
                <c:if test="${empty reviews}">
                    <div class="text-center py-5 bg-light rounded-4 border">
                        <i class="fa-regular fa-comment-dots fs-1 text-muted mb-2"></i>
                        <p class="text-muted mb-0">Chưa có đánh giá nào cho sản phẩm này. Hãy là người đầu tiên nhận xét nhé!</p>
                    </div>
                </c:if>

                <div class="d-flex flex-column gap-3">
                    <c:forEach var="rev" items="${reviews}">
                        <div class="p-3 rounded-4 border bg-white">
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <div class="d-flex align-items-center gap-2">
                                    <div class="rounded-circle bg-dark text-warning fw-bold d-flex align-items-center justify-content-center"
                                         style="width: 38px; height: 38px;">
                                        ${rev.userName.substring(0, 1).toUpperCase()}
                                    </div>
                                    <div>
                                        <div class="fw-bold small">${rev.userName}</div>
                                        <span class="badge bg-success-subtle text-success" style="font-size: 0.68rem;">
                                            <i class="fa-solid fa-circle-check me-1"></i>Khách hàng Harmony Music
                                        </span>
                                    </div>
                                </div>
                                <div class="text-end">
                                    <div class="text-warning small">
                                        <c:forEach begin="1" end="${rev.rating}">
                                            <i class="fa-solid fa-star"></i>
                                        </c:forEach>
                                        <c:forEach begin="${rev.rating + 1}" end="5">
                                            <i class="fa-regular fa-star text-muted"></i>
                                        </c:forEach>
                                    </div>
                                    <small class="text-muted" style="font-size: 0.72rem;">
                                        <fmt:formatDate value="${rev.createdAt}" pattern="dd/MM/yyyy HH:mm"/>
                                    </small>
                                </div>
                            </div>
                            <p class="mb-0 small text-dark lh-base">${rev.comment}</p>
                        </div>
                    </c:forEach>
                </div>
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