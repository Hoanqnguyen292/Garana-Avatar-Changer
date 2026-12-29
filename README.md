# Garana Avatar Changer

Đổi avatar Garena trên **Android và iPhone** — gọn nhẹ, không cần root, jailbreak, Termux, Node.js hay cài thêm gói nào.

[![Tải APK](https://img.shields.io/badge/APK-v1.2.1-E8894A?logo=android&logoColor=white)](https://github.com/Hoanqnguyen292/Garana-Avatar-Changer/releases/latest)
[![Tải IPA](https://img.shields.io/badge/IPA-v1.2.1-0A84FF?logo=apple&logoColor=white)](https://github.com/Hoanqnguyen292/Garana-Avatar-Changer/releases/latest)
![Android 7+](https://img.shields.io/badge/Android-7%2B%20(API%2024)-3DDC84?logo=android&logoColor=white)
![iOS 15+](https://img.shields.io/badge/iOS-15%2B-000000?logo=apple&logoColor=white)
![Rust core](https://img.shields.io/badge/Core-Rust-B7410E?logo=rust&logoColor=white)
![UI](https://img.shields.io/badge/UI-Compose%20%2B%20Miuix%20%7C%20SwiftUI-2EE6C5)
![License](https://img.shields.io/badge/License-MIT-blue)

<img src="docs/app-avatar.jpg" width="150" align="right" alt="Ảnh đại diện của Garana Avatar Changer" />

**Một dự án, hai ứng dụng.** Mở app, chọn ảnh, nhập tài khoản và mật khẩu Garena, bấm
**Đổi avatar**. Toàn bộ phần khó — đăng nhập, ký gói tin, tải ảnh lên Garena — nằm trong lõi
Rust biên dịch sẵn trong APK/IPA. Giao diện Android dùng Jetpack Compose và thư viện
[Miuix](https://github.com/compose-miuix-ui/miuix) theo phong cách HyperOS; giao diện iOS dùng
SwiftUI tối giản, cùng bố cục và luồng thao tác.

> [!WARNING]
> **Đây là dự án không chính thức**, không liên kết với Garena. Chỉ dùng với tài khoản của chính
> bạn. Giao thức có thể thay đổi bất cứ lúc nào và việc dùng công cụ không chính thức có thể
> không nằm trong Điều khoản dịch vụ của Garena — hãy cân nhắc trước khi dùng.

<p align="center">
  <img src="Screenshot-android.jpg" width="270" alt="Giao diện Garana Avatar Changer trên Android, chế độ tối" />
  &nbsp;&nbsp;
  <img src="Screenshot-iphone.jpg" width="270" alt="Giao diện Garana Avatar Changer trên iPhone, chế độ tối" />
  <br />
  <sub>Giao diện Garana Avatar Changer: Android (trái) và iPhone (phải), chế độ tối.</sub>
</p>

## Tính năng

- **Chỉ một tệp cài đặt**: APK cho Android hoặc IPA cho iPhone; không cần Python, Node.js, Termux hay module root.
- **Ba bước**: chọn ảnh → nhập tài khoản/mật khẩu → đổi avatar.
- **Tối ưu ảnh tự động**: xoay theo EXIF, cắt vuông ở giữa, đưa về 512 × 512 px trước khi tải lên.
  Android hỗ trợ JPG, PNG, WebP, GIF, BMP; ảnh HEIC/HEIF hoặc ảnh quá lớn được xử lý qua bộ giải mã
  của hệ điều hành (Android 9+ dùng `ImageDecoder`, iOS dùng `ImageIO`).
- **Xác minh Garena**: nếu máy chủ yêu cầu captcha, app hiện đúng ảnh xác minh và cho nhập lại.
- **Giao diện đồng bộ với biểu tượng**: bảng màu xanh ngọc/đen lấy từ `icon-android.png` và
  `icon-apple.png`; Android dùng Miuix (thẻ bo tròn, trường nhập, nút, hộp thoại), iOS dùng SwiftUI
  cùng bố cục. Có sẵn chế độ sáng và tối.
- **Trang Cài đặt trong app**: chọn giao diện **Theo hệ thống / Sáng / Tối**, xem phiên bản, mở mã
  nguồn GitHub và đọc ghi chú quyền riêng tư. Biểu tượng bánh răng ở góc trên màn hình chính.
- **Không lưu thông tin đăng nhập xuống thiết bị**: không ghi tài khoản/mật khẩu ra tệp, không dùng
  Keychain, không log, không analytics, không quảng cáo. Chỉ lựa chọn giao diện được lưu cục bộ
  (SharedPreferences trên Android, UserDefaults trên iOS). Mật khẩu bị xoá khỏi màn hình sau khi
  thành công.
- **Không xin quyền thừa**: Android chỉ xin `INTERNET` và dùng trình chọn ảnh hệ thống; iOS dùng
  `PHPickerViewController` nên không cần quyền thư viện ảnh.

## Tải và dùng

### Android

1. Tải APK ở mục [**Releases**](https://github.com/Hoanqnguyen292/Garana-Avatar-Changer/releases/latest).
2. Mở APK và cho phép cài đặt từ nguồn này nếu Android hỏi.
3. Mở **Garana Avatar Changer**, chạm **Chọn ảnh** và chọn ảnh đại diện.
4. Nhập tài khoản và mật khẩu Garena, bấm **Đổi avatar**.
5. Nếu Garena yêu cầu mã xác minh, nhập mã trong ảnh rồi bấm **Xác minh**.
6. Khi thấy **Đã đổi avatar!**, mở Garena và tải lại trang cá nhân để xem ảnh mới.

### iPhone

1. Tải tệp **IPA** (bản **chưa ký**) ở mục [**Releases**](https://github.com/Hoanqnguyen292/Garana-Avatar-Changer/releases/latest).
2. Tự ký và cài bằng Sideloadly, AltStore Classic hoặc iPASide trên Windows (qua cáp USB/Wi-Fi),
   hoặc AltStore/SideStore trên iOS. Xem thêm mục **Giai đoạn 5** bên dưới.
3. Mở **Garana Avatar Changer** và dùng các bước 3–6 giống bản Android.

**Yêu cầu:** Android 7.0 trở lên (API 24) hoặc iOS 15 trở lên, có kết nối Internet. APK hỗ trợ
đủ 4 kiến trúc: `arm64-v8a`, `armeabi-v7a` (Android 32-bit), `x86_64` và `x86` (giả lập BlueStacks,
LDPlayer, Nox, Android Emulator...). IPA chỉ chứa `arm64` cho iPhone thật.

> [!NOTE]
> Ảnh đại diện mới có thể cần một lúc hoặc cần đăng nhập lại Garena mới hiển thị. Nếu tài khoản
> của bạn có xác minh hai lớp/OTP riêng của Garena, luồng đăng nhập này có thể không đi qua được.

## Quyền riêng tư và bảo mật

- Tài khoản, mật khẩu và ảnh chỉ được gửi **trực tiếp từ máy bạn đến các máy chủ Garena**:
  `mconnect.gxx.garenanow.com:19000`, `f.gxx.garenanow.com` và `captcha.garena.com`.
  Không có máy chủ trung gian, không telemetry, không SDK quảng cáo.
- Mật khẩu nằm trong bộ nhớ trong lúc đang đổi avatar và bị xoá khỏi ô nhập sau khi thành công.
  Ứng dụng không ghi tài khoản/mật khẩu xuống tệp, không sao lưu dữ liệu app (`allowBackup=false` trên
  Android, không dùng Keychain trên iOS). Riêng lựa chọn giao diện (Theo hệ thống/Sáng/Tối) được lưu
  cục bộ bằng SharedPreferences (Android) hoặc UserDefaults (iOS) và không chứa thông tin đăng nhập.
- Lõi Rust chỉ mở kết nối mạng đến các địa chỉ trên. Module ký WebAssembly chạy trong trình thông
  dịch Wasmi và chỉ được cấp hai hàm host: nguồn ngẫu nhiên của hệ điều hành và đồng hồ. Nó không
  có quyền truy cập tệp, tiến trình hay mạng.
- APK phát hành được ký bằng khóa release (APK Signature Scheme v3, RSA 4096-bit) khi cấu hình đủ
  4 secret GitHub Actions. Chứng thư SHA-256 của khóa gốc:
  `71:E3:B7:55:15:59:B6:F8:35:53:83:FB:73:4C:0E:8B:A3:E6:E0:70:CE:41:86:D3:FC:11:4A:E9:66:78:23:52`.
  IPA phát hành ở dạng **chưa ký** (`CODE_SIGNING_ALLOWED=NO`); người dùng tự ký khi cài.
- **Lưu ý về giao thức Garena:** theo luồng gốc, hai endpoint tải ảnh và captcha dùng HTTP (không
  TLS); đăng nhập đi qua giao thức nhị phân GXX. Android chỉ cho phép cleartext đến đúng ba tên miền
  Garena ở trên (`network_security_config.xml`); iOS khai báo `NSAppTransportSecurity` →
  `NSExceptionDomains` tương ứng trong `Info.plist`. Dữ liệu ảnh/captcha trên đường truyền phụ thuộc
  vào hạ tầng Garena.
- Bạn có thể tự kiểm tra mã nguồn và tự build APK/IPA; không có mã nhị phân đóng nào ngoài
  `vendor/sign_cos.wasm` được ghi rõ trong [NOTICE](NOTICE).

## Cách hoạt động

| Lớp | Vai trò |
| --- | --- |
| `android/` | Activity, ViewModel, giao diện Compose + Miuix, chọn ảnh, hộp thoại captcha/thành công, lớp JNI mỏng `Native.java`. |
| `ios/` | Ứng dụng SwiftUI: chọn ảnh bằng PHPicker, `ImageIO` cho HEIC/ảnh lớn, hộp thoại captcha/thành công, gọi lõi Rust qua C ABI. |
| `src/` | Lõi Rust: đọc/chuẩn hoá ảnh, HTTP upload/captcha, khung TCP GXX, máy trạng thái đăng nhập → đổi avatar, phiên captcha, cầu JNI (`jni_bridge.rs`) và cầu C cho iOS (`ffi.rs`). |
| `include/garana.h` | Header C cho các hàm `garana_prepare_image`, `garana_change_avatar`, `garana_continue_captcha`, `garana_cancel`, `garana_version`, `garana_free_string`. |
| `vendor/sign_cos.wasm` | Module ký/dựng gói tin Garena có sẵn, được nạp bằng Wasmi (không thực thi mã máy lạ). |

Luồng: ảnh → Rust cắt vuông 512 × 512 → đăng nhập GXX (3 vòng, module WASM ký) → chuẩn bị form
upload → tải lên `f.gxx.garenanow.com` → gửi yêu cầu cập nhật qua GXX → nhận `upload_complete`.
Nếu Garena trả `captcha_required`, phiên được giữ lại theo handle và tiếp tục sau khi bạn nhập captcha.
Android gọi lõi qua JNI; iOS gọi cùng các hàm đó qua `src/ffi.rs` (trả JSON giống `ChangeResponse`).

## Tự build

### Android

Yêu cầu: Rust ≥ 1.88, `cargo-ndk` 4.1.2, JDK 17, Python 3.10+, Android SDK Platform `37.0`,
Build-Tools `36.1.0`, NDK `29.0.14206865`.

```bash
rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android i686-linux-android
cargo install cargo-ndk --version 4.1.2 --locked

export ANDROID_HOME=/duong/dan/Android/Sdk
export ANDROID_NDK_HOME="$ANDROID_HOME/ndk/29.0.14206865"
export JAVA_HOME=/duong/dan/jdk-17

python3 scripts/build_android.py --release \
  --out Final/GaranaAvatarChanger-v1.2.1.apk
```

Script tự build `.so` cho bốn ABI (`arm64-v8a`, `armeabi-v7a`, `x86_64`, `x86`) bằng `cargo ndk`,
gọi Gradle wrapper (Compose + Miuix) và sao chép
APK ra thư mục đích. Trên Windows cần MSVC Build Tools (Desktop development with C++) hoặc toolchain
GNU + MinGW64. Nếu không đặt biến môi trường ký, bản release sẽ được ký bằng debug keystore và
script sẽ cảnh báo.

### iOS (cần macOS hoặc CI)

Yêu cầu: macOS có Xcode + Rust (`rustup target add aarch64-apple-ios`).

```bash
bash ios/build_ios.sh v1.2.1
# hoặc chỉ build Rust cho iOS:
cargo build --release --locked --target aarch64-apple-ios
# rồi mở ios/GaranaAvatar.xcodeproj trong Xcode để chạy trên máy thật.
```

`ios/build_ios.sh` build `libgarena_avatar_core.a`, gọi `xcodebuild` với `CODE_SIGNING_ALLOWED=NO`
rồi đóng gói `Payload/GaranaAvatar.app` thành `dist/GaranaAvatarChanger-v1.2.1.ipa`.
Trên Windows không build hay chạy thử được bản iOS; mọi lỗi biên dịch Rust/Swift chỉ thấy trên CI.

### Ký bản phát hành Android

```bash
export ANDROID_KEYSTORE_PATH=/duong/dan/release.jks
export ANDROID_KEYSTORE_PASSWORD=...
export ANDROID_KEY_ALIAS=garana-avatar
export ANDROID_KEY_PASSWORD=...
python3 scripts/build_android.py --release --out Final/GaranaAvatarChanger-v1.2.1.apk
```

Không commit keystore hay mật khẩu. Workflow GitHub Actions dùng các secret
`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`,
`ANDROID_KEY_PASSWORD` khi build tag `v*`.

### Phát hành APK + IPA lên GitHub Releases

Mỗi lần gắn tag `v*`, workflow `.github/workflows/release.yml` chạy 3 job: `android`
(`ubuntu-latest`), `ios` (`macos-latest`) và `release`. Kết quả là một GitHub Release có đủ hai tệp
`GaranaAvatarChanger-<tag>.apk` và `GaranaAvatarChanger-<tag>.ipa`.

**Chuẩn bị một lần:**

1. Tạo keystore ký APK (nếu chưa có):

   ```bash
   keytool -genkeypair -v -keystore release.jks -alias garana-avatar \
     -keyalg RSA -keysize 4096 -validity 10000
   ```

2. Mã hoá keystore sang base64:

   ```bash
   # Git Bash / Linux / macOS
   base64 -w0 release.jks > release.b64

   # Windows PowerShell
   [Convert]::ToBase64String([IO.File]::ReadAllBytes("release.jks")) | Set-Content -NoNewline release.b64
   ```

3. Mở repo GitHub → **Settings → Secrets and variables → Actions → New repository secret**, thêm đủ 4 secret:
   - `ANDROID_KEYSTORE_BASE64`: nội dung tệp `release.b64`
   - `ANDROID_KEYSTORE_PASSWORD`: mật khẩu keystore
   - `ANDROID_KEY_ALIAS`: ví dụ `garana-avatar`
   - `ANDROID_KEY_PASSWORD`: mật khẩu khóa (thường giống mật khẩu keystore)

4. Đảm bảo workflow và mã nguồn đã được push lên nhánh `main`.

**Phát hành một phiên bản:**

1. Nếu đổi phiên bản, cập nhật đồng bộ: `versionCode`/`versionName` và `CURRENT_PROJECT_VERSION`/
   `MARKETING_VERSION` trong `android/app/build.gradle.kts` + `ios/GaranaAvatar.xcodeproj/project.pbxproj`,
   `version` trong `Cargo.toml` + `Cargo.lock`, `VERSION` trong `scripts/build_android.py`, và chuỗi
   `footer_version` trong `android/app/src/main/res/values/strings.xml`. Bản v1.2.1 đã đồng bộ sẵn.
2. Commit và push `main`:

   ```bash
   git add -A
   git commit -m "release: Garana Avatar Changer v1.2.1"
   git push origin main
   ```

   Push thường chỉ tạo artifact kiểm thử, chưa tạo Release.

3. Tạo tag và push tag:

   ```bash
   git tag -a v1.2.1 -m "Garana Avatar Changer v1.2.1"
   git push origin v1.2.1
   ```

4. Vào tab **Actions** theo dõi workflow **Release**. Khi cả `android` và `ios` xanh, job `release`
   tự tạo/cập nhật Release và tải lên cả APK lẫn IPA.
5. Mở tab **Releases** kiểm tra có đủ 2 tệp. Nếu job lỗi, xem log job tương ứng; sửa xong có thể
   xoá tag cũ rồi tạo lại:

   ```bash
   git tag -d v1.2.1
   git push origin :refs/tags/v1.2.1
   ```

Không cần secret Apple cho IPA không ký. Runner macOS miễn phí với repo công khai; repo riêng tốn
khoảng 0,062 USD mỗi phút.

### Kiểm thử

```bash
cargo test --locked
```

Repo có 22 unit test cho backend WASM, khung GXX, HTTP (Content-Length/chunked), xử lý ảnh, JSON
API, xoá phiên captcha và cầu C cho iOS (`ffi.rs`). Quá trình phát triển còn gọi thử đăng nhập tới
Garena bằng tài khoản giả và nhận đúng phản hồi `login_rejected`; APK được kiểm tra
manifest/quyền/JNI/chữ ký.

**Đã kiểm thử end-to-end trên máy thật** (Xiaomi Mi 10S, Android 15, arm64-v8a, bản v1.0.0): chọn
ảnh JPG → đăng nhập → upload header và 3 chunk ảnh → Garena trả `upload_complete` → giao diện báo
thành công và xoá mật khẩu khỏi ô nhập. Nhánh captcha đã được hiện thực theo client gốc nhưng chưa
xuất hiện trong lần kiểm thử này. Bản iOS chưa được chạy thử trên máy thật.

## Cấu trúc repo

```text
src/                 lõi Rust (backend, client, api, image_processing, http, gxx, jni_bridge, ffi)
include/             garana.h — header C cho iOS gọi lõi Rust
vendor/              sign_cos.wasm (binary có sẵn — xem NOTICE)
android/             ứng dụng Android: Kotlin + Jetpack Compose + Miuix
ios/                 ứng dụng iOS: SwiftUI + Xcode project + build_ios.sh
scripts/             build_android.py, gen_icons.py
tests/fixtures/      ảnh mẫu cho unit test
docs/                ảnh đại diện nguồn
Screenshot-android.jpg, Screenshot-iphone.jpg  ảnh chụp màn hình cho README
icon-android.png     artwork nguồn cho icon/ảnh Android
icon-apple.png       artwork nguồn cho icon/ảnh iOS
.github/workflows/   release.yml: test Rust → build APK + IPA song song → ký → release khi gắn tag
```

## Hướng phát triển tiếp theo: iOS và đổi tên

Mục tiêu: cùng một repo, một workflow GitHub Actions tạo ra **hai tệp cài đặt** trong một lần build —
APK cho Android và IPA cho iPhone — không cần thuê hay sở hữu máy Mac. Ứng dụng đổi tên và biểu tượng
thành **Garana Avatar Changer**.

### Giai đoạn 1 — Đổi tên và biểu tượng

- [x] Đổi tên app thành `Garana Avatar Changer` trong `strings.xml` (`app_name`, `hero_title`),
  tên package thành `io.github.hoanqnguyen292.garanaavatar` (đổi cả `applicationId` trong
  `android/app/build.gradle.kts`), nâng `versionName` lên `1.2.1` (`versionCode` 5).
- [x] Vẽ bộ biểu tượng mới từ `icon-android.png` / `icon-apple.png`: `ic_launcher_foreground.png`,
  `app_avatar.jpg`, ảnh trong `docs/`, icon iOS `AppIcon-1024.png` (xem `scripts/gen_icons.py`).
- [x] Giữ nguyên `LICENSE` gốc và dòng bản quyền của Yakayna; thêm dòng bản quyền của bạn cho
  phần sửa đổi vào `NOTICE` và README.
- [x] Cập nhật ảnh chụp màn hình Android và iPhone cùng mô tả trong README
  (`Screenshot-android.jpg`, `Screenshot-iphone.jpg`).

### Giai đoạn 2 — Cầu nối iOS cho lõi Rust

- [x] `Cargo.toml`: thêm `staticlib` vào `crate-type`; giữ `src/jni_bridge.rs` chỉ build trên Android
  (`cfg(target_os = "android")`).
- [x] Thêm `src/ffi.rs` (chỉ cho iOS, kèm unit test trên desktop) với các hàm `extern "C"`: `garana_prepare_image`,
  `garana_change_avatar`, `garana_continue_captcha`, `garana_cancel`, `garana_version`,
  `garana_free_string`. Các hàm trả JSON giống `ChangeResponse` để Swift dùng chung logic với Android.
- [x] Thêm header C `include/garana.h` để Swift gọi trực tiếp qua bridging header.
- Các module `net.rs`, `http.rs`, `gxx.rs`, `backend.rs`, `image_processing.rs` không phải sửa:
  `image` và Wasmi chạy được trên iOS.

### Giai đoạn 3 — Ứng dụng iOS (SwiftUI)

- [x] Tạo thư mục `ios/` với Xcode project tối giản: màn chọn ảnh, ô tài khoản/mật khẩu, nút đổi
  avatar, hộp thoại captcha, hộp thoại thành công — giống bản Android.
- [x] Chọn ảnh bằng `PHPickerViewController` (không cần quyền thư viện ảnh).
- [x] Ảnh HEIC/HEIF và ảnh lớn: giải mã bằng `ImageIO` (`CGImageSource`), xuất PNG 512 × 512 rồi
  đưa vào lõi Rust (thay cho `ImageDecoder` của Android).
- [x] `Info.plist`: thêm `NSAppTransportSecurity` → `NSExceptionDomains` cho đúng ba máy chủ Garena,
  tương tự `android/app/src/main/res/xml/network_security_config.xml`.
- [x] Build **không ký** (`CODE_SIGNING_ALLOWED=NO`); người dùng tự ký khi cài. Không lưu gì vào
  Keychain; xoá mật khẩu sau khi thành công.
- [x] Trang **Cài đặt** trên cả Android và iOS: chọn giao diện Theo hệ thống/Sáng/Tối, xem phiên bản,
  mở mã nguồn GitHub và ghi chú quyền riêng tư; bảng màu sáng/tối đồng bộ với biểu tượng app.

### Giai đoạn 4 — GitHub Actions build cả APK và IPA

- [x] Một workflow duy nhất (`.github/workflows/release.yml`), chạy khi gắn tag `v*`, gồm hai job
  song song:
  - `android` trên `ubuntu-latest`: như hiện tại, xuất `GaranaAvatarChanger-<tag>.apk`.
  - `ios` trên `macos-latest` (có sẵn Xcode): build `aarch64-apple-ios`, gọi
    `xcodebuild -project ios/GaranaAvatar.xcodeproj -scheme GaranaAvatar -sdk iphoneos -configuration Release CODE_SIGNING_ALLOWED=NO`,
    rồi nén `Payload/GaranaAvatar.app` thành `.ipa` (`ios/build_ios.sh`).
- [x] Job `release`: tải cả hai artifact và gắn vào GitHub Release của tag. Kết quả mỗi tag là hai
  tệp `GaranaAvatarChanger-<tag>.apk` và `GaranaAvatarChanger-<tag>.ipa`.
- Không cần secret Apple cho bản IPA không ký. Runner macOS miễn phí với repo công khai; repo
  riêng tốn khoảng 0,062 USD mỗi phút.

### Giai đoạn 5 — Cài lên iPhone từ Windows

- Dùng Sideloadly, AltStore Classic hoặc iPASide trên Windows, ký bằng Apple ID miễn phí qua cáp
  USB/Wi-Fi.
- Giới hạn Apple ID miễn phí: app hết hạn sau 7 ngày, tối đa 3 app ngoài App Store, 10 App ID mỗi
  7 ngày. AltStore/SideStore/iPASide tự ký lại trước khi hết hạn.
- Apple Developer Program (99 USD/năm): app sống 1 năm, không cần ký lại.
- Không đưa lên App Store: app không chính thức nên khả năng bị từ chối rất cao.

### Kiểm thử cần làm khi có bản build

- [ ] CI xanh và tạo đủ cả APK lẫn IPA.
- [ ] Cài IPA, mở app, chọn ảnh, đăng nhập bằng tài khoản thật, nhận `upload_complete`.
- [ ] Thử nhánh captcha (chưa từng chạy thực tế ở bản Android).
- [ ] Kiểm tra mật khẩu bị xoá khỏi ô nhập sau khi thành công.
- [ ] Xác nhận không có lỗi ATS hay HTTP bị chặn trên iPhone.
- [x] Chụp ảnh màn hình Android và iPhone với tên app mới cho README
  (`Screenshot-android.jpg`, `Screenshot-iphone.jpg`).

### Rủi ro

- Máy Windows không build hay chạy thử được bản iOS; mọi lỗi biên dịch Rust/Swift chỉ thấy trên CI.
- `vendor/sign_cos.wasm` không thuộc MIT; vẫn phải giữ nguyên như hiện tại và cân nhắc trước khi
  phát hành.
- Giao thức Garena thay đổi là app có thể ngừng hoạt động.

## Giới hạn đã biết

- Phụ thuộc giao thức và máy chủ Garena; Garena thay đổi là app có thể ngừng hoạt động.
- Tài khoản có xác minh bổ sung, OTP riêng hoặc bị Garena yêu cầu bước khác có thể không đổi được.
- Nhánh captcha được hiện thực theo client gốc nhưng chưa được kiểm thử thực tế.
- App không chạy nền: hãy giữ app mở đến khi có thông báo thành công.
- Bản iOS phát hành dưới dạng IPA chưa ký; cần tự ký lại (Apple ID miễn phí hết hạn sau 7 ngày).
- Giao diện hiện bằng tiếng Việt.

## Contributors

<p align="left">
  <a href="https://github.com/Hoanqnguyen292">
    <img src="https://github.com/Hoanqnguyen292.png" width="96" alt="Hoanqnguyen292" />
  </a>
</p>

- **[Hoanqnguyen292](https://github.com/Hoanqnguyen292)** — chủ dự án, phát triển ứng dụng Android/iOS, giao diện, CI và phát hành.
- **[Yakayna](https://github.com/Yakayna)** — tác giả mã nguồn gốc.

## Giấy phép và ghi công

Mã nguồn gốc trong repo này theo giấy phép [MIT](LICENSE). **Ngoại lệ:** `vendor/sign_cos.wasm`
được cung cấp dưới dạng binary từ tài liệu gốc, không kèm mã nguồn/giấy phép và không thuộc MIT;
các tệp artwork trong `NOTICE` (gồm `icon-android.png`, `icon-apple.png` và ảnh phái sinh) do chủ
dự án cung cấp. Xem [NOTICE](NOTICE) để biết chi tiết.

Phần sửa đổi cho **Garana Avatar Changer** (đổi tên, biểu tượng mới, cổng iOS, CI) bản quyền
thuộc các cộng tác viên Garana Avatar Changer; mã nguồn gốc vẫn giữ bản quyền của Yakayna.

Giao diện Android sử dụng [Miuix](https://github.com/compose-miuix-ui/miuix) (Apache-2.0 — xem
[licenses/Miuix-APACHE-2.0.txt](licenses/Miuix-APACHE-2.0.txt)). Các thư viện Rust: `image`,
`wasmi`, `jni`, `serde`, `serde_json`, `base64`, `getrandom` (giấy phép trong crate tương ứng,
phiên bản khoá trong `Cargo.lock`). Garena là thương hiệu của Garena Online; dự án này độc lập và
không được Garena bảo trợ.

---

**English:** An unofficial Android 7+ (arm64-v8a, armeabi-v7a, x86_64, x86) and iOS 15+ app that changes your Garena avatar using a shared
Rust core. Android uses Compose + Miuix; iOS uses SwiftUI and calls the same core through the C ABI in
`include/garana.h`. No root, jailbreak, Termux or Node.js is required. Credentials are sent directly to
Garena and are not persisted. Download the APK and unsigned IPA from Releases, or build them yourself
with `scripts/build_android.py` and `ios/build_ios.sh`. See [NOTICE](NOTICE) for the prebuilt signing
module and artwork.
