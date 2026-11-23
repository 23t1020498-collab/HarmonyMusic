<%-- 
    Document   : jumbotron
    Created on : 22 thg 11, 2026, 19:17:50
    Author     : macbookair
--%>

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<!-- Hero Banner Tông Nâu Gỗ Mahogany & Vàng Hổ Phách -->
<div class="position-relative text-white overflow-hidden" 
     style="background: url('https://images.unsplash.com/photo-1511379938547-c1f69419868d?auto=format&fit=crop&w=1920&q=80') center/cover no-repeat;">
    
    <!-- Lớp phủ Gradient Nâu Gỗ Đỏ ấm áp + Ánh đèn sân khấu vàng -->
    <div style="background: linear-gradient(120deg, rgba(42, 20, 14, 0.94) 0%, rgba(74, 34, 21, 0.82) 55%, rgba(180, 83, 9, 0.45) 100%);">
        <div class="container py-5">
            <div class="row py-4 align-items-center g-5">
                
                <!-- Cột Trái: Tiêu đề & Nút hành động -->
                <div class="col-lg-7">
                    <span class="badge fw-bold px-3 py-2 rounded-pill mb-3" 
                          style="background: rgba(245, 158, 11, 0.2); color: #fbbf24; border: 1px solid rgba(251, 191, 36, 0.4);">
                        <i class="fa-solid fa-crown me-1"></i> SHOWROOM NHẠC CỤ CHÍNH HÃNG
                    </span>
                    
                    <h1 class="display-4 fw-bold mb-3" style="line-height: 1.18;">
                        Đánh Thức Đam Mê <br>
                        <span style="background: linear-gradient(90deg, #fbbf24, #f59e0b); -webkit-background-clip: text; -webkit-text-fill-color: transparent;">
                            Âm Nhạc Của Bạn
                        </span>
                    </h1>
                    
                    <p class="lead text-light opacity-75 mb-4" style="font-size: 1.08rem;">
                        Khám phá bộ sưu tập Guitar, Piano, Trống và thiết bị phòng thu tuyển chọn từ những thương hiệu huyền thoại: <strong>Yamaha, Fender, Roland, Taylor</strong>.
                    </p>
                    
                    <div class="d-flex flex-wrap gap-3 mb-4">
                        <a href="#san-pham" class="btn btn-gold btn-lg px-4 rounded-pill shadow-lg">
                            Khám phá ngay <i class="fa-solid fa-arrow-down ms-2"></i>
                        </a>
                        <a href="home?id_category=1#san-pham" class="btn btn-outline-light btn-lg px-4 rounded-pill" style="backdrop-filter: blur(4px);">
                            <i class="fa-solid fa-guitar me-2 text-warning"></i> Bộ sưu tập Guitar
                        </a>
                    </div>

                    <!-- Chỉ số uy tín (Tạo điểm nhấn chuyên nghiệp) -->
                    <div class="d-flex gap-4 pt-3 border-top border-light border-opacity-10">
                        <div>
                            <h4 class="fw-bold text-warning mb-0">500+</h4>
                            <small class="text-light opacity-75">Nhạc cụ chính hãng</small>
                        </div>
                        <div class="vr bg-light opacity-25"></div>
                        <div>
                            <h4 class="fw-bold text-warning mb-0">100%</h4>
                            <small class="text-light opacity-75">Bảo hành toàn quốc</small>
                        </div>
                        <div class="vr bg-light opacity-25"></div>
                        <div>
                            <h4 class="fw-bold text-warning mb-0">4.9 <i class="fa-solid fa-star fs-6"></i></h4>
                            <small class="text-light opacity-75">Đánh giá từ nhạc công</small>
                        </div>
                    </div>
                </div>

                <!-- Cột Phải: Thẻ Kính Mờ Nổi Bật (Lấp đầy khoảng trống bên phải) -->
                <div class="col-lg-5 d-none d-lg-block">
                    <div class="p-4 rounded-4 shadow-lg text-white position-relative" 
                         style="background: rgba(255, 255, 255, 0.08); backdrop-filter: blur(14px); -webkit-backdrop-filter: blur(14px); border: 1px solid rgba(255, 255, 255, 0.2);">
                        
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <span class="badge bg-danger rounded-pill px-3 py-1">
                                <i class="fa-solid fa-fire me-1"></i> BÁN CHẠY NHẤT THÁNG
                            </span>
                            <span class="text-warning small fw-bold">Giảm 15% phụ kiện</span>
                        </div>

                        <div class="text-center my-3 p-3 rounded-3" style="background: rgba(0,0,0,0.25);">
                            <i class="fa-solid fa-guitar text-warning" style="font-size: 4.5rem;"></i>
                            <h5 class="fw-bold mt-3 mb-1">Combo Khởi Đầu Hoàn Hảo</h5>
                            <p class="small text-light opacity-75 mb-0">Tặng bao đàn da 3 lớp, Capo, Pick gảy & khóa học cơ bản khi mua đàn bất kỳ.</p>
                        </div>

                        <div class="d-flex justify-content-between align-items-center pt-2">
                            <div class="small">
                                <i class="fa-solid fa-headphones text-warning me-1"></i> Tư vấn 24/7: <strong>0905 123 456</strong>
                            </div>
                            <a href="#san-pham" class="btn btn-sm btn-warning fw-bold rounded-pill px-3">Xem ngay &rarr;</a>
                        </div>
                    </div>
                </div>

            </div>
        </div>
    </div>
</div>

<!-- Thanh cam kết chất lượng -->
<div class="bg-white border-bottom shadow-sm">
    <div class="container py-3">
        <div class="row g-3 text-center text-md-start">
            <div class="col-md-4 d-flex align-items-center justify-content-center justify-content-md-start gap-3">
                <div class="rounded-circle d-flex align-items-center justify-content-center" style="width: 46px; height: 46px; background: #fef3c7; color: #d97706;">
                    <i class="fa-solid fa-shield-halved fs-5"></i>
                </div>
                <div>
                    <h6 class="fw-bold mb-0">Chính hãng 100%</h6>
                    <small class="text-muted">Bảo hành 12 - 24 tháng toàn quốc</small>
                </div>
            </div>
            <div class="col-md-4 d-flex align-items-center justify-content-center justify-content-md-start gap-3">
                <div class="rounded-circle d-flex align-items-center justify-content-center" style="width: 46px; height: 46px; background: #fef3c7; color: #d97706;">
                    <i class="fa-solid fa-truck-fast fs-5"></i>
                </div>
                <div>
                    <h6 class="fw-bold mb-0">Giao hàng an toàn</h6>
                    <small class="text-muted">Đóng gói chống sốc, kiểm tra trước khi nhận</small>
                </div>
            </div>
            <div class="col-md-4 d-flex align-items-center justify-content-center justify-content-md-start gap-3">
                <div class="rounded-circle d-flex align-items-center justify-content-center" style="width: 46px; height: 46px; background: #fef3c7; color: #d97706;">
                    <i class="fa-solid fa-sliders fs-5"></i>
                </div>
                <div>
                    <h6 class="fw-bold mb-0">Căn chỉnh miễn phí</h6>
                    <small class="text-muted">Hỗ trợ setup & bảo dưỡng trọn đời</small>
                </div>
            </div>
        </div>
    </div>
</div>