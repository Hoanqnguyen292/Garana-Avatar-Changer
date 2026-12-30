// Copyright (c) 2026 Hoanqnguyen292. All rights reserved.
// Proprietary source-available license — see LICENSE in the repository root.

import Foundation
import UIKit

enum AppInfo {
    static var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "unknown"
    }

    static var coreVersion: String {
        GaranaCore.shared.version
    }

    static func diagnostics(errorCode: String, message: String) -> String {
        let device = UIDevice.current
        return [
            "Garana Avatar Changer diagnostics",
            "App: \(version) (\(device.systemName) \(device.systemVersion))",
            "Core: \(coreVersion)",
            "Error: \(errorCode)",
            "Message: \(message)",
        ].joined(separator: "\n")
    }
}

enum LegalDocument: String, Identifiable {
    case privacy
    case license

    var id: String { rawValue }

    var title: String {
        switch self {
        case .privacy: return "Chính sách quyền riêng tư"
        case .license: return "Giấy phép"
        }
    }

    var body: String {
        switch self {
        case .privacy: return LegalTexts.privacyPolicy
        case .license: return LegalTexts.license
        }
    }
}

enum LegalTexts {
    static let privacyPolicy = """
    Chính sách quyền riêng tư — Garana Avatar Changer

    1. Dữ liệu đăng nhập
    • Tài khoản và mật khẩu chỉ được dùng trong bộ nhớ để đăng nhập trực tiếp tới Garena. App không lưu mật khẩu, không ghi log, không dùng Keychain và không sao lưu mật khẩu.
    • Mật khẩu bị xoá khỏi ô nhập sau khi đổi avatar thành công.

    2. Tên tài khoản đã lưu (tuỳ chọn)
    • Mặc định tắt. Khi bạn chủ động bật trong Cài đặt, app chỉ lưu tên tài khoản sau khi đổi avatar thành công vào UserDefaults trên thiết bị.
    • Không bao giờ lưu mật khẩu. Bạn có thể xoá từng tên hoặc toàn bộ danh sách bất cứ lúc nào.

    3. Lịch sử ảnh
    • Tối đa 8 ảnh đã đổi thành công được lưu cục bộ trong thư mục riêng của app để dùng lại. Ảnh chỉ được gửi tới Garena khi bạn bấm Đổi avatar.
    • Dùng Cài đặt → Xoá lịch sử ảnh để xoá ngay; gỡ app cũng xoá toàn bộ dữ liệu cục bộ.

    4. Kiểm tra cập nhật
    • App gọi API công khai https://api.github.com/repos/Hoanqnguyen292/Garana-Avatar-Changer/releases/latest tối đa một lần mỗi ngày (và khi bạn bấm Kiểm tra cập nhật). Yêu cầu chỉ gồm User-Agent phiên bản app, không gửi tài khoản, mật khẩu, ảnh hay mã thiết bị.
    • Khi bạn chọn mở bản phát hành, trang GitHub được mở bằng trình duyệt hệ thống. iOS không thể tự cài đặt tệp IPA không dấu.

    5. Mạng và bên thứ ba
    • Dữ liệu đăng nhập/ảnh/captcha chỉ gửi trực tiếp đến các máy chủ Garena: mconnect.gxx.garenanow.com:19000, f.gxx.garenanow.com, captcha.garena.com.
    • Không có máy chủ trung gian, không analytics, không quảng cáo, không SDK theo dõi.

    6. Quyền và kiểm soát
    • iOS dùng trình chọn ảnh hệ thống nên không cần quyền thư viện ảnh.
    • Bạn có thể xoá lịch sử ảnh, danh sách tài khoản đã lưu hoặc gỡ cài đặt để xoá mọi dữ liệu cục bộ.
    """

    static let license = """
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
    """

    static let changelog = """
    Phiên bản 1.3.0

    • Kiểm tra cập nhật từ GitHub Releases: tự động kiểm tra tối đa 1 lần/ngày, hiện thông báo trong app và cho phép bỏ qua phiên bản.
    • Trình cắt ảnh thủ công: kéo, thu phóng, xoay 90° và xem trước khung vuông 512 × 512.
    • Lịch sử ảnh gần đây: lưu tối đa 8 ảnh đã dùng thành công trong bộ nhớ riêng của app, có nút xoá.
    • Quản lý tên tài khoản: tuỳ chọn lưu tên tài khoản (không lưu mật khẩu) để chọn nhanh.
    • Tiến trình theo bước: Đang đăng nhập → Đang ký gói tin → Đang tải ảnh → Hoàn tất.
    • Chẩn đoán lỗi: hiển thị mã lỗi và nút sao chép chẩn đoán (không gồm tài khoản, mật khẩu, ảnh hay captcha).
    • Cài đặt mở rộng: Chính sách quyền riêng tư, Giấy phép, phiên bản Rust core, nhật ký thay đổi.
    • Tương thích Android 7.0+ với 4 kiến trúc và iOS 15+ (IPA không dấu).
    """
}

enum AppIconOption: String, CaseIterable, Identifiable {
    case defaultIcon = "default"
    case android = "AppIconAndroid"
    case violet = "AppIconViolet"

    var id: String { rawValue }

    var alternateName: String? {
        self == .defaultIcon ? nil : rawValue
    }

    var title: String {
        switch self {
        case .defaultIcon: return "Mặc định"
        case .android: return "Android"
        case .violet: return "Tím neon"
        }
    }

    var previewAsset: String {
        switch self {
        case .defaultIcon: return "IconPreviewDefault"
        case .android: return "IconPreviewAndroid"
        case .violet: return "IconPreviewViolet"
        }
    }

    static var current: AppIconOption {
        guard let name = UIApplication.shared.alternateIconName else { return .defaultIcon }
        return AppIconOption(rawValue: name) ?? .defaultIcon
    }
}

struct ReleaseInfo: Codable, Equatable {
    let tagName: String
    let version: String
    let releaseUrl: String
    let notes: String
    let apkUrl: String?
    let ipaUrl: String?
    let publishedAt: String?

    private enum CodingKeys: String, CodingKey {
        case tagName = "tag_name"
        case version
        case releaseUrl = "release_url"
        case notes
        case apkUrl = "apk_url"
        case ipaUrl = "ipa_url"
        case publishedAt = "published_at"
    }

    func encodedJSON() -> String? {
        guard let data = try? JSONEncoder().encode(self) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func decodedJSON(_ text: String?) -> ReleaseInfo? {
        guard let text = text, let data = text.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(ReleaseInfo.self, from: data)
    }
}

enum UpdateFetchResult {
    case success(ReleaseInfo)
    case failure
}

enum UpdateStatus {
    case idle
    case checking
    case upToDate(Date)
    case available(ReleaseInfo)
    case failed
}

/// Queries the public GitHub Releases API without any account or token.
enum UpdateChecker {
    static let latestReleaseURL = URL(
        string: "https://api.github.com/repos/Hoanqnguyen292/Garana-Avatar-Changer/releases/latest"
    )!

    static func fetchLatest(completion: @escaping (UpdateFetchResult) -> Void) {
        var request = URLRequest(url: latestReleaseURL)
        request.httpMethod = "GET"
        request.timeoutInterval = 10
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("GaranaAvatarChanger/\(AppInfo.version)", forHTTPHeaderField: "User-Agent")

        URLSession.shared.dataTask(with: request) { data, response, _ in
            guard let data = data,
                  let http = response as? HTTPURLResponse,
                  http.statusCode == 200,
                  let json = try? JSONSerialization.jsonObject(with: data),
                  let object = json as? [String: Any],
                  let tagName = (object["tag_name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !tagName.isEmpty else {
                DispatchQueue.main.async { completion(.failure) }
                return
            }
            let version = stripVersionPrefix(tagName)
            if version.isEmpty {
                DispatchQueue.main.async { completion(.failure) }
                return
            }

            var apkUrl: String?
            var ipaUrl: String?
            if let assets = object["assets"] as? [[String: Any]] {
                for asset in assets {
                    guard let name = asset["name"] as? String,
                          let download = asset["browser_download_url"] as? String else { continue }
                    if name.lowercased().hasSuffix(".apk") {
                        apkUrl = download
                    } else if name.lowercased().hasSuffix(".ipa") {
                        ipaUrl = download
                    }
                }
            }

            let release = ReleaseInfo(
                tagName: tagName,
                version: version,
                releaseUrl: object["html_url"] as? String ?? "",
                notes: (object["body"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
                apkUrl: apkUrl?.isEmpty == false ? apkUrl : nil,
                ipaUrl: ipaUrl?.isEmpty == false ? ipaUrl : nil,
                publishedAt: object["published_at"] as? String
            )
            DispatchQueue.main.async { completion(.success(release)) }
        }.resume()
    }

    static func stripVersionPrefix(_ value: String) -> String {
        var trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasPrefix("v") || trimmed.hasPrefix("V") {
            trimmed.removeFirst()
        }
        return trimmed.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func isNewer(latest: String, current: String) -> Bool {
        let left = parseVersion(latest)
        let right = parseVersion(current)
        let count = max(left.count, right.count)
        for index in 0..<count {
            let a = index < left.count ? left[index] : 0
            let b = index < right.count ? right[index] : 0
            if a != b { return a > b }
        }
        let latestPre = stripVersionPrefix(latest).contains("-")
        let currentPre = stripVersionPrefix(current).contains("-")
        return !latestPre && currentPre
    }

    private static func parseVersion(_ value: String) -> [Int] {
        let core = stripVersionPrefix(value)
            .split(separator: "-", maxSplits: 1, omittingEmptySubsequences: false)[0]
            .split(separator: "+", maxSplits: 1, omittingEmptySubsequences: false)[0]
        return core.split(separator: ".").map { part in
            let digits = part.prefix { $0.isNumber }
            return Int(digits) ?? 0
        }
    }
}
