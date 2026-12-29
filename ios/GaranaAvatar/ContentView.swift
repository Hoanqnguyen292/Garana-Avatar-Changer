import SwiftUI
import UIKit

private let sourceURL = URL(string: "https://github.com/Hoanqnguyen292/Garana-Avatar-Changer")!

private enum Field: Hashable {
    case username
    case password
}

private struct AppTheme {
    let scheme: ColorScheme

    var surface: Color {
        scheme == .dark
            ? Color(red: 13 / 255, green: 12 / 255, blue: 11 / 255)
            : Color(red: 247 / 255, green: 245 / 255, blue: 242 / 255)
    }

    var card: Color {
        scheme == .dark
            ? Color(red: 28 / 255, green: 27 / 255, blue: 26 / 255)
            : Color.white
    }

    var accent: Color {
        scheme == .dark
            ? Color(red: 255 / 255, green: 157 / 255, blue: 98 / 255)
            : Color(red: 196 / 255, green: 88 / 255, blue: 34 / 255)
    }

    var onAccent: Color {
        Color.white
    }

    var primary: Color {
        scheme == .dark
            ? Color.white
            : Color(red: 26 / 255, green: 23 / 255, blue: 21 / 255)
    }

    var secondary: Color {
        scheme == .dark
            ? Color(red: 166 / 255, green: 162 / 255, blue: 158 / 255)
            : Color(red: 108 / 255, green: 100 / 255, blue: 94 / 255)
    }

    var field: Color {
        scheme == .dark
            ? Color(red: 44 / 255, green: 42 / 255, blue: 40 / 255)
            : Color(red: 242 / 255, green: 239 / 255, blue: 235 / 255)
    }

    var outline: Color {
        scheme == .dark ? Color.white.opacity(0.14) : Color.black.opacity(0.10)
    }

    var errorBackground: Color {
        scheme == .dark
            ? Color(red: 70 / 255, green: 28 / 255, blue: 28 / 255)
            : Color(red: 253 / 255, green: 235 / 255, blue: 232 / 255)
    }

    var errorText: Color {
        scheme == .dark
            ? Color(red: 255 / 255, green: 180 / 255, blue: 170 / 255)
            : Color(red: 160 / 255, green: 44 / 255, blue: 30 / 255)
    }
}

struct ContentView: View {
    @StateObject private var vm = AvatarViewModel()
    @Environment(\.colorScheme) private var colorScheme
    @State private var showPicker = false
    @State private var passwordVisible = false
    @FocusState private var focusedField: Field?

    private let coreVersion = GaranaCore.shared.version

    var body: some View {
        let theme = AppTheme(scheme: colorScheme)
        ZStack {
            theme.surface.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 0) {
                    hero(theme)
                    sectionTitle("Ảnh đại diện", theme: theme)
                    avatarCard(theme)
                    sectionTitle("Tài khoản Garena", theme: theme)
                    accountCard(theme)
                    if let code = vm.errorCode {
                        errorBanner(code, theme: theme)
                    }
                    submitButton(theme)
                    footer(theme)
                }
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }

            if let prompt = vm.captcha {
                CaptchaOverlay(prompt: prompt, vm: vm, theme: theme)
            }
            if vm.successVisible {
                SuccessOverlay(image: vm.previewImage, vm: vm, theme: theme)
            }
        }
        .sheet(isPresented: $showPicker) {
            PhotoPicker { data in
                showPicker = false
                vm.onImagePicked(data)
            }
        }
    }

    private func hero(_ theme: AppTheme) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 16) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("AVATAR STUDIO")
                        .font(.system(size: 12, weight: .bold))
                        .tracking(1.6)
                        .foregroundColor(theme.accent)
                    Text("Garana Avatar Changer")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(theme.primary)
                }
                Spacer(minLength: 0)
                Image("AppAvatar")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 78, height: 78)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(theme.outline, lineWidth: 1)
                    )
                    .accessibilityLabel("Ảnh đại diện của ứng dụng")
            }
            Text("Đổi ảnh đại diện Garena. Gọn nhẹ, không cần cài thêm gì.")
                .font(.system(size: 14))
                .foregroundColor(theme.secondary)
        }
        .padding(.horizontal, 24)
        .padding(.top, 14)
        .padding(.bottom, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func sectionTitle(_ title: String, theme: AppTheme) -> some View {
        Text(title)
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(theme.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 6)
    }

    private func avatarCard(_ theme: AppTheme) -> some View {
        let controlsEnabled = !vm.busy && !vm.imageBusy
        let title: String = vm.imageBusy ? "Đang xử lý ảnh…" : (vm.imageReady ? "Ảnh đã sẵn sàng" : "Chưa có ảnh")
        let hint: String = vm.imageBusy
            ? "Tự động căn giữa và tối ưu kích thước"
            : (vm.imageReady ? "512 × 512 px · Tự động căn giữa" : "JPG, PNG hoặc WEBP · tối đa 32 MB")

        return HStack(alignment: .center, spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(theme.field)
                if let preview = vm.previewImage {
                    Image(uiImage: preview)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 96, height: 96)
                        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            ZStack {
                                Circle()
                                    .fill(theme.accent)
                                    .frame(width: 28, height: 28)
                                if vm.imageBusy {
                                    ProgressView()
                                        .scaleEffect(0.55)
                                        .tint(Color.white)
                                } else {
                                    Image(systemName: "square.and.pencil")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(.white)
                                }
                            }
                            .padding(6)
                        }
                    }
                    .frame(width: 96, height: 96)
                } else if vm.imageBusy {
                    ProgressView().tint(theme.accent)
                } else {
                    Image(systemName: "photo.on.rectangle")
                        .font(.system(size: 28))
                        .foregroundColor(theme.accent)
                }
            }
            .frame(width: 96, height: 96)
            .contentShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .onTapGesture {
                if controlsEnabled { showPicker = true }
            }
            .accessibilityLabel(vm.imageReady ? "Đổi ảnh đại diện" : "Chọn ảnh đại diện")
            .accessibilityAddTraits(.isButton)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(theme.primary)
                    .lineLimit(1)
                Text(hint)
                    .font(.system(size: 13))
                    .foregroundColor(theme.secondary)
                    .lineLimit(2)
                Button(action: { showPicker = true }) {
                    HStack(spacing: 6) {
                        if vm.imageBusy {
                            ProgressView()
                                .scaleEffect(0.55)
                                .tint(theme.accent)
                        } else {
                            Image(systemName: vm.imageReady ? "square.and.pencil" : "photo")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(theme.accent)
                        }
                        Text(vm.imageBusy ? "Đang xử lý…" : (vm.imageReady ? "Đổi ảnh" : "Chọn ảnh"))
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(theme.accent)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(theme.field)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .disabled(!controlsEnabled)
                .padding(.top, 6)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal, 12)
    }

    private func accountCard(_ theme: AppTheme) -> some View {
        let enabled = !vm.busy && !vm.imageBusy
        let usernameBinding = Binding<String>(
            get: { vm.username },
            set: { vm.onUsernameChange($0) }
        )
        let passwordBinding = Binding<String>(
            get: { vm.password },
            set: { vm.onPasswordChange($0) }
        )

        return VStack(spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "person.crop.circle")
                    .foregroundColor(theme.secondary)
                TextField("Tài khoản", text: usernameBinding)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focusedField, equals: .username)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .password }
                    .foregroundColor(theme.primary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(theme.field)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .disabled(!enabled)

            HStack(spacing: 10) {
                Image(systemName: "lock")
                    .foregroundColor(theme.secondary)
                Group {
                    if passwordVisible {
                        TextField("Mật khẩu", text: passwordBinding)
                    } else {
                        SecureField("Mật khẩu", text: passwordBinding)
                    }
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($focusedField, equals: .password)
                .submitLabel(.done)
                .onSubmit { submit() }
                .foregroundColor(theme.primary)
                Button(action: { passwordVisible.toggle() }) {
                    Image(systemName: passwordVisible ? "eye.slash" : "eye")
                        .foregroundColor(theme.secondary)
                        .frame(width: 28, height: 28)
                }
                .disabled(!enabled)
                .accessibilityLabel(passwordVisible ? "Ẩn mật khẩu" : "Hiện mật khẩu")
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(theme.field)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .disabled(!enabled)
        }
        .padding(14)
        .background(theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal, 12)
    }

    private func errorBanner(_ code: String, theme: AppTheme) -> some View {
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: "info.circle.fill")
                .foregroundColor(theme.errorText)
            Text(errorMessage(code))
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(theme.errorText)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(theme.errorBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.top, 14)
    }

    private func submitButton(_ theme: AppTheme) -> some View {
        Button(action: submit) {
            HStack(spacing: 10) {
                if vm.busy {
                    ProgressView().tint(theme.onAccent)
                }
                Text(vm.busy ? "Đang xử lý…" : "Đổi avatar")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(theme.onAccent)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(theme.accent)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .disabled(vm.busy || vm.imageBusy)
        .opacity(vm.busy || vm.imageBusy ? 0.75 : 1)
        .padding(.horizontal, 16)
        .padding(.top, 18)
    }

    private func footer(_ theme: AppTheme) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 5) {
                Image(systemName: "lock")
                    .font(.system(size: 11))
                Text("Không lưu mật khẩu · Kết nối trực tiếp đến Garena")
                    .font(.system(size: 11))
                    .multilineTextAlignment(.center)
            }
            .foregroundColor(theme.secondary)
            Link(destination: sourceURL) {
                HStack(spacing: 5) {
                    Image(systemName: "link")
                        .font(.system(size: 12, weight: .medium))
                    Text("Mã nguồn mở trên GitHub")
                        .font(.system(size: 13, weight: .medium))
                }
                .foregroundColor(theme.accent)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
            Text("Rust core \(coreVersion) · Giao thức Garena 1.0")
                .font(.system(size: 11))
                .foregroundColor(theme.secondary.opacity(0.8))
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .frame(maxWidth: .infinity)
    }

    private func submit() {
        focusedField = nil
        vm.submit()
    }
}

private struct CaptchaOverlay: View {
    let prompt: CaptchaPrompt
    @ObservedObject var vm: AvatarViewModel
    let theme: AppTheme
    @FocusState private var answerFocused: Bool

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture { vm.cancelCaptcha() }

            VStack(alignment: .leading, spacing: 0) {
                Text("Xác minh Garena")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(theme.primary)
                Text("Garena yêu cầu mã xác minh. Nhập mã trong ảnh để tiếp tục.")
                    .font(.system(size: 14))
                    .foregroundColor(theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)

                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white)
                    Image(uiImage: prompt.image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .frame(height: 72)
                        .padding(.horizontal, 14)
                        .accessibilityLabel("Ảnh mã xác minh Garena")
                }
                .frame(height: 82)
                .padding(.top, 14)

                TextField(
                    "Mã xác minh",
                    text: Binding(
                        get: { vm.captchaAnswer },
                        set: { vm.updateCaptchaAnswer($0) }
                    )
                )
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.asciiCapable)
                .submitLabel(.done)
                .focused($answerFocused)
                .onSubmit { vm.submitCaptcha() }
                .disabled(vm.captchaBusy)
                .foregroundColor(theme.primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 13)
                .background(theme.field)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .padding(.top, 14)

                if let code = prompt.errorCode {
                    Text(errorMessage(code))
                        .font(.system(size: 13))
                        .foregroundColor(theme.errorText)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                }

                HStack(spacing: 10) {
                    Button(action: { vm.cancelCaptcha() }) {
                        Text("Hủy")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(theme.primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(theme.field)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .disabled(vm.captchaBusy)

                    Button(action: { vm.submitCaptcha() }) {
                        HStack(spacing: 8) {
                            if vm.captchaBusy {
                                ProgressView()
                                    .scaleEffect(0.7)
                                    .tint(theme.onAccent)
                            }
                            Text(vm.captchaBusy ? "Đang xác minh…" : "Xác minh")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(theme.onAccent)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(theme.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .disabled(vm.captchaBusy)
                }
                .padding(.top, 16)
            }
            .padding(20)
            .background(theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(.horizontal, 24)
            .frame(maxWidth: 420)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                answerFocused = true
            }
        }
    }
}

private struct SuccessOverlay: View {
    let image: UIImage?
    @ObservedObject var vm: AvatarViewModel
    let theme: AppTheme

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture { vm.dismissSuccess() }

            VStack(alignment: .leading, spacing: 0) {
                Text("Đã đổi avatar!")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(theme.primary)
                Text("Garena đã nhận ảnh mới. Mở Garena và tải lại trang cá nhân để xem thay đổi.")
                    .font(.system(size: 14))
                    .foregroundColor(theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)

                VStack(spacing: 14) {
                    if let image = image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 112, height: 112)
                            .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 32, style: .continuous)
                                    .stroke(theme.outline, lineWidth: 2)
                            )
                            .accessibilityLabel("Ảnh đại diện mới")
                    }
                    HStack(spacing: 6) {
                        Image(systemName: "lock")
                            .font(.system(size: 13))
                        Text("Mật khẩu đã được xoá khỏi màn hình.")
                            .font(.system(size: 13))
                            .multilineTextAlignment(.center)
                    }
                    .foregroundColor(theme.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 16)

                Button(action: { vm.dismissSuccess() }) {
                    Text("Xong")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(theme.onAccent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(theme.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .padding(.top, 18)
            }
            .padding(20)
            .background(theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(.horizontal, 24)
            .frame(maxWidth: 420)
        }
    }
}

private func errorMessage(_ code: String?) -> String {
    switch code {
    case "missing_username": return "Nhập tài khoản Garena của bạn."
    case "missing_password": return "Nhập mật khẩu Garena của bạn."
    case "missing_image": return "Chọn một ảnh đại diện trước đã."
    case "image_loading": return "Không đọc được ảnh này. Hãy thử một ảnh khác."
    case "image_unreadable": return "Không thể đọc tệp ảnh đã chọn."
    case "image_picker_unavailable": return "Không tìm thấy ứng dụng chọn ảnh trên thiết bị."
    case "image_busy": return "Ảnh đang được xử lý. Chờ một chút nhé."
    case "image_too_large": return "Ảnh quá lớn. Hãy chọn ảnh dưới 32 MB hoặc ảnh có độ phân giải thấp hơn."
    case "unsupported_format": return "Định dạng ảnh chưa được hỗ trợ. Hãy chọn JPG, PNG hoặc WEBP."
    case "captcha_empty": return "Nhập mã xác minh trước đã."
    case "captcha_wrong": return "Mã xác minh chưa đúng. Hãy nhập mã mới bên dưới."
    case "captcha_fetch_failed": return "Không tải được mã xác minh từ Garena. Vui lòng thử lại."
    case "captcha_required": return "Garena yêu cầu xác minh lại. Vui lòng thử lại."
    case "login_rejected": return "Tài khoản hoặc mật khẩu không đúng. Vui lòng kiểm tra lại."
    case "network_error": return "Không kết nối được đến Garena. Kiểm tra mạng và thử lại."
    case "server_error": return "Garena đang gặp sự cố. Vui lòng thử lại sau ít phút."
    case "http_error": return "Không thể tải ảnh lên Garena. Vui lòng thử lại."
    case "invalid_image": return "Ảnh không hợp lệ. Hãy chọn ảnh JPG, PNG hoặc WEBP khác."
    case "invalid_state": return "Phiên đổi avatar đã hết hạn. Vui lòng thử lại."
    case "integrity_error": return "Dữ liệu từ Garena không hợp lệ. Vui lòng thử lại."
    case "invalid_argument": return "Thiếu thông tin. Vui lòng nhập đầy đủ tài khoản, mật khẩu và chọn ảnh."
    case "not_logged_in": return "Phiên đăng nhập chưa sẵn sàng. Vui lòng thử lại."
    case "internal_error": return "Không thể đổi avatar lúc này. Vui lòng thử lại."
    default: return "Không thể đổi avatar. Vui lòng thử lại."
    }
}
