// Copyright (c) 2026 Hoanqnguyen292. All rights reserved.
// Proprietary source-available license — see LICENSE in the repository root.

package io.github.hoanqnguyen292.garanaavatar

/** In-app privacy policy, license notice and changelog. */
object LegalTexts {
    val PRIVACY_POLICY: String = """
        Chính sách quyền riêng tư — Garana Avatar Changer

        1. Dữ liệu đăng nhập
        • Tài khoản và mật khẩu chỉ được dùng trong bộ nhớ để đăng nhập trực tiếp tới Garena. App không lưu mật khẩu, không ghi log, không dùng Keychain và không sao lưu mật khẩu.
        • Mật khẩu bị xoá khỏi ô nhập sau khi đổi avatar thành công.

        2. Tên tài khoản đã lưu (tuỳ chọn)
        • Mặc định tắt. Khi bạn chủ động bật trong Cài đặt, app chỉ lưu tên tài khoản sau khi đổi avatar thành công vào SharedPreferences (Android) hoặc UserDefaults (iOS) trên thiết bị.
        • Không bao giờ lưu mật khẩu. Bạn có thể xoá từng tên hoặc toàn bộ danh sách bất cứ lúc nào.

        3. Lịch sử ảnh
        • Tối đa 8 ảnh đã đổi thành công được lưu cục bộ trong thư mục riêng tư của app để dùng lại. Ảnh chỉ được gửi tới Garena khi bạn bấm Đổi avatar.
        • Dùng Cài đặt → Xoá lịch sử ảnh để xoá ngay; gỡ app cũng xoá toàn bộ dữ liệu cục bộ.

        4. Kiểm tra cập nhật
        • App gọi API công khai https://api.github.com/repos/Hoanqnguyen292/Garana-Avatar-Changer/releases/latest tối đa một lần mỗi ngày (và khi bạn bấm Kiểm tra cập nhật). Yêu cầu chỉ gồm User-Agent phiên bản app, không gửi tài khoản, mật khẩu, ảnh hay mã thiết bị.
        • Khi bạn chọn mở bản phát hành, trang GitHub được mở bằng trình duyệt hệ thống.

        5. Mạng và bên thứ ba
        • Dữ liệu đăng nhập/ảnh/captcha chỉ gửi trực tiếp đến các máy chủ Garena: mconnect.gxx.garenanow.com:19000, f.gxx.garenanow.com, captcha.garena.com.
        • Không có máy chủ trung gian, không analytics, không quảng cáo, không SDK theo dõi.

        6. Quyền và kiểm soát
        • Android chỉ xin quyền Internet; iOS dùng trình chọn ảnh hệ thống nên không cần quyền thư viện ảnh.
        • Bạn có thể xoá lịch sử ảnh, danh sách tài khoản đã lưu hoặc gỡ cài đặt để xoá mọi dữ liệu cục bộ.
    """.trimIndent()

    val LICENSE: String = """
        Giấy phép mã nguồn (Source-available)

        Bản quyền mã nguồn mới và hình ảnh
        Copyright (c) 2026 Hoanqnguyen292. Bảo lưu mọi quyền.

        Phần mã nguồn mới do Hoanqnguyen292 tạo cho Garana Avatar Changer (từ sau bản gốc v1.0.0), gồm iOS, src/ffi.rs, include/garana.h, AppPreferences.kt, LegalTexts.kt, UpdateChecker.kt, các thay đổi trong Android/Rust/script/CI/tài liệu, ảnh chụp màn hình, biểu tượng và artwork, chỉ được phép:
        • Tải về và sử dụng cho mục đích cá nhân, phi thương mại.
        • Không được sao chép, sửa đổi, tạo sản phẩm phái sinh, đăng lại, phát tán, bán, cho thuê hoặc cấp phép lại khi chưa có sự đồng ý bằng văn bản.
        • Không được dùng ảnh chụp màn hình, biểu tượng hoặc artwork trong repo, ứng dụng hay trang web khác khi chưa được phép.
        • Không được xoá hoặc che thông báo bản quyền/giấy phép.
        • Vi phạm sẽ chấm dứt quyền sử dụng; bạn phải ngừng sử dụng và xoá mọi bản sao.

        Mã nguồn gốc và bên thứ ba
        • Mã nguồn gốc v1.0.0 của Yakayna vẫn theo giấy phép MIT (xem LICENSE-MIT trong repo).
        • vendor/sign_cos.wasm là binary có sẵn, không kèm mã nguồn/giấy phép và không thuộc các giấy phép trên.
        • Giao diện Android dùng Miuix theo Apache License 2.0; các thư viện Rust theo giấy phép tương ứng trong Cargo.lock.
        • Garena là thương hiệu của Garena Online. Đây là dự án không chính thức, không liên kết hay được Garena bảo trợ.
        • Văn bản đầy đủ: tệp LICENSE và LICENSE-MIT trong repo GitHub.
    """.trimIndent()

    val CHANGELOG: String = """
        Phiên bản 1.3.0

        • Kiểm tra cập nhật từ GitHub Releases: tự động kiểm tra tối đa 1 lần/ngày, hiện thông báo trong app và cho phép bỏ qua phiên bản.
        • Trình cắt ảnh thủ công: kéo, thu phóng, xoay 90° và xem trước khung vuông 512 × 512.
        • Lịch sử ảnh gần đây: lưu tối đa 8 ảnh đã dùng thành công trong bộ nhớ riêng của app, có nút xoá.
        • Quản lý tên tài khoản: tuỳ chọn lưu tên tài khoản (không lưu mật khẩu) để chọn nhanh.
        • Tiến trình theo bước: Đang đăng nhập → Đang ký gói tin → Đang tải ảnh → Hoàn tất.
        • Chẩn đoán lỗi: hiển thị mã lỗi và nút sao chép chẩn đoán (không gồm tài khoản, mật khẩu, ảnh hay captcha).
        • Cài đặt mở rộng: Chính sách quyền riêng tư, Giấy phép, phiên bản Rust core, nhật ký thay đổi.
        • Tương thích Android 7.0+ với 4 kiến trúc: arm64-v8a, armeabi-v7a, x86_64, x86.
    """.trimIndent()
}
