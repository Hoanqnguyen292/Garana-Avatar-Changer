// Copyright (c) 2026 Hoanqnguyen292. All rights reserved.
// Proprietary source-available license — see LICENSE in the repository root.

import Foundation
import SwiftUI
import UIKit

private let sourceURL = URL(string: "https://github.com/Hoanqnguyen292/Garana-Avatar-Changer")!

private func openExternalURL(_ string: String) {
    guard let url = URL(string: string), !string.isEmpty else { return }
    UIApplication.shared.open(url)
}

private struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.78), value: configuration.isPressed)
    }
}

private struct OverlayAppearModifier: ViewModifier {
    @State private var appeared = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(appeared ? 1 : 0.92)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 16)
            .onAppear {
                withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                    appeared = true
                }
            }
    }
}

private extension View {
    func overlayAppear() -> some View {
        modifier(OverlayAppearModifier())
    }
}

private func currentAvailableRelease(_ vm: AvatarViewModel) -> ReleaseInfo? {
    if case .available(let release) = vm.updateStatus { return release }
    return nil
}

private func stageLabel(_ stage: Int) -> String {
    switch stage {
    case 1: return "Đang đăng nhập"
    case 2: return "Đang ký gói tin"
    case 3: return "Đang tải ảnh"
    case 4: return "Hoàn tất"
    default: return "Đang xử lý…"
    }
}

private enum Field: Hashable {
    case username
    case password
}

// Palette sampled from icon-android.png / icon-apple.png: deep black-teal,
// neon mint/cyan, lime highlight and soft warm pink.
private struct AppTheme {
    let scheme: ColorScheme

    var surface: Color {
        scheme == .dark
            ? Color(red: 5 / 255, green: 10 / 255, blue: 11 / 255)
            : Color(red: 241 / 255, green: 250 / 255, blue: 248 / 255)
    }

    var card: Color {
        scheme == .dark
            ? Color(red: 13 / 255, green: 24 / 255, blue: 26 / 255)
            : Color.white
    }

    var accent: Color {
        scheme == .dark
            ? Color(red: 59 / 255, green: 232 / 255, blue: 194 / 255)
            : Color(red: 0 / 255, green: 121 / 255, blue: 107 / 255)
    }

    var onAccent: Color {
        scheme == .dark
            ? Color(red: 0 / 255, green: 32 / 255, blue: 27 / 255)
            : Color.white
    }

    var primary: Color {
        scheme == .dark
            ? Color(red: 234 / 255, green: 247 / 255, blue: 244 / 255)
            : Color(red: 10 / 255, green: 31 / 255, blue: 30 / 255)
    }

    var secondary: Color {
        scheme == .dark
            ? Color(red: 159 / 255, green: 184 / 255, blue: 180 / 255)
            : Color(red: 78 / 255, green: 107 / 255, blue: 104 / 255)
    }

    var field: Color {
        scheme == .dark
            ? Color(red: 18 / 255, green: 33 / 255, blue: 36 / 255)
            : Color(red: 228 / 255, green: 243 / 255, blue: 240 / 255)
    }

    var outline: Color {
        scheme == .dark ? Color.white.opacity(0.14) : Color.black.opacity(0.10)
    }

    var errorBackground: Color {
        scheme == .dark
            ? Color(red: 59 / 255, green: 18 / 255, blue: 16 / 255)
            : Color(red: 255 / 255, green: 233 / 255, blue: 230 / 255)
    }

    var errorText: Color {
        scheme == .dark
            ? Color(red: 255 / 255, green: 180 / 255, blue: 171 / 255)
            : Color(red: 160 / 255, green: 44 / 255, blue: 30 / 255)
    }
}

struct ContentView: View {
    @StateObject private var vm = AvatarViewModel()
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("themeMode") private var themeMode = "system"
    @State private var showPicker = false
    @State private var showSettings = false
    @State private var passwordVisible = false
    @State private var contentAppeared = false
    @FocusState private var focusedField: Field?

    private var preferredScheme: ColorScheme? {
        switch themeMode {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }

    var body: some View {
        let theme = AppTheme(scheme: colorScheme)
        ZStack {
            theme.surface.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 0) {
                    hero(theme, onOpenSettings: { showSettings = true })
                        .opacity(contentAppeared ? 1 : 0)
                        .offset(y: contentAppeared ? 0 : -10)
                    sectionTitle("Ảnh đại diện", theme: theme)
                        .opacity(contentAppeared ? 1 : 0)
                    avatarCard(theme)
                        .opacity(contentAppeared ? 1 : 0)
                        .offset(y: contentAppeared ? 0 : 16)
                    if !vm.history.isEmpty {
                        historySection(theme)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                    sectionTitle("Tài khoản Garena", theme: theme)
                        .opacity(contentAppeared ? 1 : 0)
                    accountCard(theme)
                        .opacity(contentAppeared ? 1 : 0)
                        .offset(y: contentAppeared ? 0 : 16)
                    if let code = vm.errorCode {
                        ErrorBannerView(vm: vm, code: code, theme: theme)
                            .id(code)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                    submitButton(theme)
                        .opacity(contentAppeared ? 1 : 0)
                        .offset(y: contentAppeared ? 0 : 16)
                    footer(theme)
                        .opacity(contentAppeared ? 1 : 0)
                }
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.86), value: vm.history.map(\.id))
            .animation(.spring(response: 0.4, dampingFraction: 0.86), value: vm.savedAccounts)
            .animation(.spring(response: 0.36, dampingFraction: 0.84), value: vm.errorCode)
            .animation(.spring(response: 0.36, dampingFraction: 0.84), value: vm.busy)

            if let prompt = vm.captcha {
                CaptchaOverlay(prompt: prompt, vm: vm, theme: theme)
                    .transition(.opacity)
            }
            if vm.successVisible {
                SuccessOverlay(image: vm.previewImage, vm: vm, theme: theme)
                    .transition(.opacity)
            }
            if vm.showUpdateDialog, let release = currentAvailableRelease(vm) {
                UpdateOverlay(
                    release: release,
                    theme: theme,
                    onDismiss: vm.dismissUpdateDialog,
                    onSkip: vm.skipAvailableVersion
                )
                .transition(.opacity)
            }
            if vm.changelogVisible {
                ChangelogOverlay(theme: theme, onDone: vm.dismissChangelog)
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.36, dampingFraction: 0.84), value: vm.captcha?.handle)
        .animation(.spring(response: 0.36, dampingFraction: 0.84), value: vm.successVisible)
        .animation(.easeOut(duration: 0.24), value: vm.showUpdateDialog)
        .animation(.easeOut(duration: 0.24), value: vm.changelogVisible)
        .sheet(isPresented: $showPicker) {
            PhotoPicker { data in
                showPicker = false
                vm.onImagePicked(data)
            }
        }
        .fullScreenCover(item: $vm.cropSession) { session in
            CropView(vm: vm, session: session)
        }
        .fullScreenCover(isPresented: $showSettings) {
            SettingsView(vm: vm, themeMode: $themeMode)
        }
        .preferredColorScheme(preferredScheme)
        .onAppear {
            withAnimation(.easeOut(duration: 0.46)) {
                contentAppeared = true
            }
        }
        .onChange(of: vm.successVisible) { visible in
            if visible { HapticManager.shared.play(.success) }
        }
        .onChange(of: vm.errorCode) { code in
            if code != nil { HapticManager.shared.play(.error) }
        }
        .onChange(of: vm.captcha?.handle) { handle in
            if handle != nil { HapticManager.shared.play(.warning) }
        }
        .onChange(of: vm.showUpdateDialog) { show in
            if show { HapticManager.shared.play(.medium) }
        }
        .onChange(of: vm.stage) { stage in
            if vm.busy && stage > 0 { HapticManager.shared.play(.selection) }
        }
    }

    private func hero(_ theme: AppTheme, onOpenSettings: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 12) {
                Text("AVATAR STUDIO")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.6)
                    .foregroundColor(theme.accent)
                Spacer(minLength: 0)
                Button(action: {
                    HapticManager.shared.play(.light)
                    onOpenSettings()
                }) {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(theme.accent)
                        .frame(width: 38, height: 38)
                        .background(theme.field)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(theme.outline, lineWidth: 1))
                }
                .buttonStyle(PressableButtonStyle())
                .accessibilityLabel("Cài đặt")
            }
            HStack(alignment: .center, spacing: 16) {
                Text("Garana Avatar Changer")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(theme.primary)
                    .fixedSize(horizontal: false, vertical: true)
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
                    .scaleEffect(contentAppeared ? 1 : 0.84)
                    .rotationEffect(.degrees(contentAppeared ? 0 : -8))
                    .accessibilityLabel("Ảnh đại diện của ứng dụng")
            }
            Text("Đổi ảnh đại diện Garena. Gọn nhẹ, không cần cài thêm gì.")
                .font(.system(size: 14))
                .foregroundColor(theme.secondary)
        }
        .padding(.horizontal, 24)
        .padding(.top, 10)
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
            : (vm.imageReady ? "512 × 512 px · Có thể kéo, thu phóng, xoay" : "JPG, PNG hoặc WEBP · tối đa 32 MB")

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
                        .transition(.scale(scale: 0.86).combined(with: .opacity))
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
                                        .tint(theme.onAccent)
                                        .transition(.opacity)
                                } else {
                                    Image(systemName: "square.and.pencil")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(theme.onAccent)
                                        .transition(.opacity)
                                }
                            }
                            .padding(6)
                        }
                    }
                    .frame(width: 96, height: 96)
                } else if vm.imageBusy {
                    ProgressView().tint(theme.accent)
                        .transition(.opacity)
                } else {
                    Image(systemName: "photo.on.rectangle")
                        .font(.system(size: 28))
                        .foregroundColor(theme.accent)
                        .transition(.scale(scale: 0.8).combined(with: .opacity))
                }
            }
            .frame(width: 96, height: 96)
            .animation(.spring(response: 0.4, dampingFraction: 0.82), value: vm.previewImage != nil)
            .animation(.easeInOut(duration: 0.2), value: vm.imageBusy)
            .contentShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .onTapGesture {
                if controlsEnabled {
                    HapticManager.shared.play(.light)
                    showPicker = true
                }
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
                Button(action: {
                    if controlsEnabled {
                        HapticManager.shared.play(.light)
                        showPicker = true
                    }
                }) {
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
                .buttonStyle(PressableButtonStyle())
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

    private func historySection(_ theme: AppTheme) -> some View {
        let enabled = !vm.busy && !vm.imageBusy
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Ảnh gần đây")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(theme.secondary)
                    Text("Ảnh đã đổi thành công · tối đa 8 ảnh")
                        .font(.system(size: 11))
                        .foregroundColor(theme.secondary)
                }
                Spacer(minLength: 0)
                Button(action: {
                    HapticManager.shared.play(.warning)
                    withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                        vm.clearHistory()
                    }
                }) {
                    Text("Xoá")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(theme.accent)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(theme.field)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(!enabled)
                .opacity(enabled ? 1 : 0.5)
            }
            .padding(.horizontal, 24)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(vm.history) { item in
                        Button(action: {
                            HapticManager.shared.play(.selection)
                            vm.useHistoryImage(item.id)
                        }) {
                            Image(uiImage: item.image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 68, height: 68)
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .stroke(theme.outline, lineWidth: 1)
                                )
                        }
                        .buttonStyle(PressableButtonStyle())
                        .transition(.scale(scale: 0.8).combined(with: .opacity))
                        .disabled(!enabled)
                        .accessibilityLabel("Dùng lại ảnh đại diện đã lưu")
                    }
                }
                .padding(.horizontal, 16)
                .animation(.spring(response: 0.36, dampingFraction: 0.82), value: vm.history.map(\.id))
            }
        }
        .padding(.top, 14)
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
            if !vm.savedAccounts.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Tài khoản đã lưu")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(theme.secondary)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(vm.savedAccounts, id: \.self) { account in
                                Button(action: {
                                    HapticManager.shared.play(.selection)
                                    vm.selectSavedAccount(account)
                                }) {
                                    HStack(spacing: 5) {
                                        Image(systemName: "person.fill")
                                            .font(.system(size: 11, weight: .semibold))
                                        Text(account)
                                            .font(.system(size: 13))
                                            .lineLimit(1)
                                    }
                                    .foregroundColor(theme.primary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(theme.field)
                                    .clipShape(Capsule())
                                }
                                .buttonStyle(PressableButtonStyle())
                                .transition(.scale(scale: 0.85).combined(with: .opacity))
                                .disabled(!enabled)
                            }
                        }
                    }
                    Text("Chạm để điền nhanh · không lưu mật khẩu")
                        .font(.system(size: 11))
                        .foregroundColor(theme.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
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
                Button(action: {
                    HapticManager.shared.play(.selection)
                    withAnimation(.easeInOut(duration: 0.18)) {
                        passwordVisible.toggle()
                    }
                }) {
                    Image(systemName: passwordVisible ? "eye.slash" : "eye")
                        .foregroundColor(theme.secondary)
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(PressableButtonStyle())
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

    private func submitButton(_ theme: AppTheme) -> some View {
        VStack(spacing: 0) {
            Button(action: submit) {
                HStack(spacing: 10) {
                    if vm.busy {
                        ProgressView().tint(theme.onAccent)
                    }
                    Text(vm.busy ? stageLabel(vm.stage) : "Đổi avatar")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(theme.onAccent)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(theme.accent)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(vm.busy || vm.imageBusy)
            .opacity(vm.busy || vm.imageBusy ? 0.75 : 1)
            .padding(.horizontal, 16)
            .padding(.top, 18)

            if vm.busy {
                ProgressStepsView(stage: vm.stage, theme: theme)
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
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
                    Text("Mã nguồn trên GitHub")
                        .font(.system(size: 13, weight: .medium))
                }
                .foregroundColor(theme.accent)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
            Text("Rust core \(AppInfo.coreVersion) · Giao thức Garena 1.0")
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
        HapticManager.shared.play(.light)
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
                .onTapGesture {
                    HapticManager.shared.play(.light)
                    vm.cancelCaptcha()
                }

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
                    Button(action: {
                        HapticManager.shared.play(.light)
                        vm.cancelCaptcha()
                    }) {
                        Text("Hủy")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(theme.primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(theme.field)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(PressableButtonStyle())
                    .disabled(vm.captchaBusy)

                    Button(action: {
                        HapticManager.shared.play(.medium)
                        vm.submitCaptcha()
                    }) {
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
                    .buttonStyle(PressableButtonStyle())
                    .disabled(vm.captchaBusy)
                }
                .padding(.top, 16)
            }
            .padding(20)
            .background(theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(.horizontal, 24)
            .frame(maxWidth: 420)
            .overlayAppear()
        }
        .onChange(of: prompt.errorCode) { code in
            if code != nil { HapticManager.shared.play(.error) }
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
                .onTapGesture {
                    HapticManager.shared.play(.light)
                    vm.dismissSuccess()
                }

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
                    ProgressStepsView(stage: 4, theme: theme)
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

                Button(action: {
                    HapticManager.shared.play(.light)
                    vm.dismissSuccess()
                }) {
                    Text("Xong")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(theme.onAccent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(theme.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(PressableButtonStyle())
                .padding(.top, 18)
            }
            .padding(20)
            .background(theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(.horizontal, 24)
            .frame(maxWidth: 420)
            .overlayAppear()
        }
    }
}

private struct ThemeOption: Identifiable {
    let id: String
    let title: String
    let hint: String
    let icon: String
}

private struct SettingsView: View {
    @ObservedObject var vm: AvatarViewModel
    @Binding var themeMode: String
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var legalDocument: LegalDocument?
    @State private var showChangelog = false
    @State private var selectedIcon: AppIconOption = .defaultIcon
    @State private var showIconError = false
    @AppStorage("haptic_enabled") private var hapticEnabled = true
    @AppStorage("haptic_style") private var hapticStyle = HapticStyle.standard.rawValue

    private let options: [ThemeOption] = [
        ThemeOption(id: "system", title: "Theo hệ thống", hint: "Tự đổi sáng/tối theo cài đặt máy", icon: "circle.lefthalf.fill"),
        ThemeOption(id: "light", title: "Sáng", hint: "Nền sáng xanh ngọc, chữ tối", icon: "sun.max.fill"),
        ThemeOption(id: "dark", title: "Tối", hint: "Nền tối xanh đen, hợp với biểu tượng app", icon: "moon.fill"),
    ]

    private var preferredScheme: ColorScheme? {
        switch themeMode {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }

    private var appVersion: String {
        AppInfo.version == "unknown" ? "—" : AppInfo.version
    }

    var body: some View {
        let theme = AppTheme(scheme: colorScheme)
        ZStack {
            theme.surface.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header(theme)
                    sectionTitle("Giao diện", theme: theme)
                    themeCard(theme)
                    sectionTitle("Biểu tượng ứng dụng", theme: theme)
                    appIconCard(theme)
                    Text("Chọn biểu tượng hiển thị trên màn hình chính. Một số launcher có thể cần vài giây để cập nhật.")
                        .font(.system(size: 12))
                        .foregroundColor(theme.secondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 24)
                        .padding(.top, 6)
                    sectionTitle("Phản hồi rung", theme: theme)
                    hapticCard(theme)
                    Text(HapticManager.shared.isSupported
                        ? "Dùng Taptic Engine và Core Haptics để tạo kiểu rung riêng. Chạm một kiểu để chọn và cảm nhận ngay."
                        : "Thiết bị này không hỗ trợ Taptic Engine; app dùng phản hồi rung hệ thống khi có.")
                        .font(.system(size: 12))
                        .foregroundColor(theme.secondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 24)
                        .padding(.top, 6)
                    sectionTitle("Cập nhật", theme: theme)
                    updatesCard(theme)
                    sectionTitle("Ảnh & lịch sử", theme: theme)
                    historyCard(theme)
                    sectionTitle("Tài khoản", theme: theme)
                    accountsCard(theme)
                    sectionTitle("Thông tin", theme: theme)
                    infoCard(theme)
                    Text("Rust core \(AppInfo.coreVersion) · Giao thức Garena 1.0")
                        .font(.system(size: 11))
                        .foregroundColor(theme.secondary.opacity(0.8))
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .padding(.top, 18)
                }
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 24)
            }
            if showChangelog {
                ChangelogOverlay(theme: theme, onDone: { showChangelog = false })
                    .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.22), value: showChangelog)
        .preferredColorScheme(preferredScheme)
        .sheet(item: $legalDocument) { document in
            LegalDocumentView(document: document)
        }
        .onAppear {
            selectedIcon = AppIconOption.current
        }
        .alert("Không thể đổi biểu tượng", isPresented: $showIconError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Thiết bị không cho phép đổi biểu tượng lúc này.")
        }
    }

    private func selectIcon(_ option: AppIconOption) {
        HapticManager.shared.play(.selection)
        guard option != selectedIcon else { return }
        UIApplication.shared.setAlternateIconName(option.alternateName) { error in
            DispatchQueue.main.async {
                if error == nil {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.76)) {
                        selectedIcon = option
                    }
                    HapticManager.shared.play(.success)
                } else {
                    selectedIcon = AppIconOption.current
                    HapticManager.shared.play(.error)
                    showIconError = true
                }
            }
        }
    }

    private func appIconCard(_ theme: AppTheme) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(AppIconOption.allCases.enumerated()), id: \.element.id) { index, option in
                Button(action: { selectIcon(option) }) {
                    HStack(spacing: 12) {
                        Image(option.previewAsset)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 42, height: 42)
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                            .scaleEffect(selectedIcon == option ? 1.06 : 1)
                        Text(option.title)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(theme.primary)
                        Spacer(minLength: 8)
                        Image(systemName: selectedIcon == option ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 21))
                            .foregroundColor(selectedIcon == option ? theme.accent : theme.secondary.opacity(0.5))
                            .scaleEffect(selectedIcon == option ? 1.08 : 1)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressableButtonStyle())
                if index < AppIconOption.allCases.count - 1 {
                    Rectangle()
                        .fill(theme.outline)
                        .frame(height: 1)
                        .padding(.horizontal, 16)
                }
            }
        }
        .padding(.vertical, 6)
        .background(theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal, 12)
        .animation(.spring(response: 0.32, dampingFraction: 0.76), value: selectedIcon)
    }

    private func hapticCard(_ theme: AppTheme) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "iphone.radiowaves.left.and.right")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(theme.accent)
                    .frame(width: 26)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Rung phản hồi")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(theme.primary)
                    Text("Bật để cảm nhận phản hồi khi chọn, xoay ảnh, thành công hoặc lỗi.")
                        .font(.system(size: 12))
                        .foregroundColor(theme.secondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Toggle("", isOn: Binding(
                    get: { hapticEnabled },
                    set: { newValue in
                        hapticEnabled = newValue
                        if newValue { HapticManager.shared.play(.selection) }
                    }
                ))
                .labelsHidden()
                .tint(theme.accent)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            if hapticEnabled {
                divider(theme)
                ForEach(Array(HapticStyle.allCases.enumerated()), id: \.element.id) { index, style in
                    Button(action: {
                        hapticStyle = style.rawValue
                        HapticManager.shared.play(.selection)
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: style.symbol)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(hapticStyle == style.rawValue ? theme.accent : theme.secondary)
                                .frame(width: 26)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(style.title)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(theme.primary)
                                Text(style.detail)
                                    .font(.system(size: 12))
                                    .foregroundColor(theme.secondary)
                            }
                            Spacer(minLength: 8)
                            Image(systemName: hapticStyle == style.rawValue ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 21))
                                .foregroundColor(hapticStyle == style.rawValue ? theme.accent : theme.secondary.opacity(0.5))
                                .scaleEffect(hapticStyle == style.rawValue ? 1.08 : 1)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 11)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PressableButtonStyle())
                    if index < HapticStyle.allCases.count - 1 {
                        divider(theme)
                    }
                }
                divider(theme)
                Button(action: {
                    HapticManager.shared.play(.success)
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(theme.accent)
                            .frame(width: 26)
                        Text("Thử kiểu rung hiện tại")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(theme.primary)
                        Spacer(minLength: 8)
                        Image(systemName: "waveform")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(theme.secondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 13)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressableButtonStyle())
                .transition(.opacity)
            }
        }
        .padding(.vertical, 6)
        .background(theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal, 12)
        .animation(.spring(response: 0.34, dampingFraction: 0.84), value: hapticEnabled)
        .animation(.spring(response: 0.3, dampingFraction: 0.76), value: hapticStyle)
    }

    private func header(_ theme: AppTheme) -> some View {
        HStack(spacing: 8) {
            Button(action: {
                HapticManager.shared.play(.light)
                dismiss()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.primary)
                    .frame(width: 40, height: 40)
                    .background(theme.field)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(theme.outline, lineWidth: 1))
            }
            .buttonStyle(PressableButtonStyle())
            .accessibilityLabel("Quay lại")
            Text("Cài đặt")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(theme.primary)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 4)
    }

    private func sectionTitle(_ title: String, theme: AppTheme) -> some View {
        Text(title)
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(theme.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 18)
            .padding(.bottom, 6)
    }

    private func themeCard(_ theme: AppTheme) -> some View {
        VStack(spacing: 0) {
            ForEach(options.indices, id: \.self) { index in
                let option = options[index]
                Button(action: {
                    HapticManager.shared.play(.selection)
                    withAnimation(.easeInOut(duration: 0.25)) {
                        themeMode = option.id
                    }
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: option.icon)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(themeMode == option.id ? theme.accent : theme.secondary)
                            .frame(width: 26)
                            .scaleEffect(themeMode == option.id ? 1.08 : 1)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(option.title)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(theme.primary)
                            Text(option.hint)
                                .font(.system(size: 12))
                                .foregroundColor(theme.secondary)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 8)
                        Image(systemName: themeMode == option.id ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 21))
                            .foregroundColor(themeMode == option.id ? theme.accent : theme.secondary.opacity(0.5))
                            .scaleEffect(themeMode == option.id ? 1.08 : 1)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressableButtonStyle())
                if index < options.count - 1 {
                    Rectangle()
                        .fill(theme.outline)
                        .frame(height: 1)
                        .padding(.horizontal, 16)
                }
            }
        }
        .padding(.vertical, 6)
        .background(theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal, 12)
        .animation(.spring(response: 0.3, dampingFraction: 0.76), value: themeMode)
    }

    private func updatesCard(_ theme: AppTheme) -> some View {
        VStack(spacing: 0) {
            Button(action: {
                HapticManager.shared.play(.light)
                vm.checkForUpdates(manual: true)
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(theme.accent)
                        .frame(width: 26)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Kiểm tra cập nhật")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(theme.primary)
                        Text(vm.updateStatusText)
                            .font(.system(size: 12))
                            .foregroundColor(theme.secondary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 8)
                    if case .checking = vm.updateStatus {
                        ProgressView().tint(theme.accent)
                    } else {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(theme.secondary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(isCheckingUpdate)

            if let release = currentAvailableRelease(vm) {
                divider(theme)
                Button(action: {
                    HapticManager.shared.play(.light)
                    let url = release.releaseUrl.isEmpty ? (release.apkUrl ?? "") : release.releaseUrl
                    openExternalURL(url)
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: "arrow.up.right.square")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(theme.accent)
                            .frame(width: 26)
                        Text("Xem bản phát hành \(release.version)")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(theme.primary)
                        Spacer(minLength: 8)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(theme.secondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressableButtonStyle())
            }

            divider(theme)

            Button(action: {
                HapticManager.shared.play(.light)
                showChangelog = true
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "list.bullet.rectangle")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(theme.accent)
                        .frame(width: 26)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Nhật ký thay đổi")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(theme.primary)
                        Text("Xem thay đổi của phiên bản hiện tại")
                            .font(.system(size: 12))
                            .foregroundColor(theme.secondary)
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(theme.secondary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressableButtonStyle())
        }
        .padding(.vertical, 6)
        .background(theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal, 12)
    }

    private var isCheckingUpdate: Bool {
        if case .checking = vm.updateStatus { return true }
        return false
    }

    private func historyCard(_ theme: AppTheme) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "photo.stack")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(theme.accent)
                    .frame(width: 26)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Lịch sử ảnh")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(theme.primary)
                    Text("Tối đa 8 ảnh đã đổi thành công, lưu cục bộ")
                        .font(.system(size: 12))
                        .foregroundColor(theme.secondary)
                }
                Spacer(minLength: 8)
                Text(vm.history.isEmpty ? "Trống" : "\(vm.history.count) ảnh")
                    .font(.system(size: 14))
                    .foregroundColor(theme.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            divider(theme)

            Button(action: {
                HapticManager.shared.play(.warning)
                withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                    vm.clearHistory()
                }
            }) {
                Text("Xoá lịch sử ảnh")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(vm.history.isEmpty ? theme.secondary.opacity(0.6) : theme.accent)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(vm.history.isEmpty)
        }
        .padding(.vertical, 6)
        .background(theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal, 12)
    }

    private func accountsCard(_ theme: AppTheme) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(theme.accent)
                    .frame(width: 26)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Lưu tên tài khoản")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(theme.primary)
                    Text("Chỉ lưu tên tài khoản sau khi đổi avatar thành công. Không bao giờ lưu mật khẩu.")
                        .font(.system(size: 12))
                        .foregroundColor(theme.secondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Toggle("", isOn: Binding(
                    get: { vm.saveAccountsEnabled },
                    set: { vm.updateSaveAccountsEnabled($0) }
                ))
                .labelsHidden()
                .tint(theme.accent)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            divider(theme)

            VStack(alignment: .leading, spacing: 8) {
                Text("Tài khoản đã lưu")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(theme.secondary)
                if vm.savedAccounts.isEmpty {
                    Text("Chưa có")
                        .font(.system(size: 14))
                        .foregroundColor(theme.secondary)
                } else {
                    ForEach(vm.savedAccounts, id: \.self) { account in
                        HStack(spacing: 10) {
                            Image(systemName: "person.fill")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(theme.accent)
                            Text(account)
                                .font(.system(size: 15))
                                .foregroundColor(theme.primary)
                                .lineLimit(1)
                            Spacer(minLength: 8)
                            Button(action: {
                                HapticManager.shared.play(.warning)
                                withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                                    vm.removeSavedAccount(account)
                                }
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 19))
                                    .foregroundColor(theme.secondary)
                            }
                            .buttonStyle(PressableButtonStyle())
                            .accessibilityLabel("Xoá \(account)")
                        }
                    }
                    Button(action: {
                        HapticManager.shared.play(.warning)
                        withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                            vm.clearSavedAccounts()
                        }
                    }) {
                        Text("Xoá tất cả tên đã lưu")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(theme.accent)
                            .padding(.top, 4)
                    }
                    .buttonStyle(PressableButtonStyle())
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .padding(.vertical, 6)
        .background(theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal, 12)
    }

    private func infoCard(_ theme: AppTheme) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text("Phiên bản")
                    .font(.system(size: 16))
                    .foregroundColor(theme.primary)
                Spacer(minLength: 12)
                Text(appVersion)
                    .font(.system(size: 14))
                    .foregroundColor(theme.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            divider(theme)

            HStack {
                Text("Rust core")
                    .font(.system(size: 16))
                    .foregroundColor(theme.primary)
                Spacer(minLength: 12)
                Text(AppInfo.coreVersion)
                    .font(.system(size: 14))
                    .foregroundColor(theme.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            divider(theme)

            Link(destination: sourceURL) {
                HStack(spacing: 12) {
                    Image(systemName: "link")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(theme.accent)
                        .frame(width: 26)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Mã nguồn trên GitHub")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(theme.primary)
                        Text("github.com/Hoanqnguyen292/Garana-Avatar-Changer")
                            .font(.system(size: 11))
                            .foregroundColor(theme.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(theme.secondary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .contentShape(Rectangle())
            }

            divider(theme)

            Button(action: {
                HapticManager.shared.play(.light)
                legalDocument = .privacy
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "hand.raised.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(theme.accent)
                        .frame(width: 26)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Chính sách quyền riêng tư")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(theme.primary)
                        Text("Cách app xử lý dữ liệu của bạn")
                            .font(.system(size: 12))
                            .foregroundColor(theme.secondary)
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(theme.secondary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressableButtonStyle())

            divider(theme)

            Button(action: {
                HapticManager.shared.play(.light)
                legalDocument = .license
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "doc.text.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(theme.accent)
                        .frame(width: 26)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Giấy phép")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(theme.primary)
                        Text("Điều khoản sử dụng, MIT gốc và ghi công")
                            .font(.system(size: 12))
                            .foregroundColor(theme.secondary)
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(theme.secondary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressableButtonStyle())

            divider(theme)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Image(systemName: "lock")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(theme.secondary)
                    Text("Quyền riêng tư")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(theme.primary)
                }
                Text("Không lưu mật khẩu. Tên tài khoản (tuỳ chọn) và tối đa 8 ảnh lịch sử chỉ được lưu cục bộ trên thiết bị.")
                    .font(.system(size: 13))
                    .foregroundColor(theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .padding(.vertical, 6)
        .background(theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal, 12)
    }

    private func divider(_ theme: AppTheme) -> some View {
        Rectangle()
            .fill(theme.outline)
            .frame(height: 1)
            .padding(.horizontal, 16)
    }
}

private struct ErrorBannerView: View {
    @ObservedObject var vm: AvatarViewModel
    let code: String
    let theme: AppTheme
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "info.circle.fill")
                    .foregroundColor(theme.errorText)
                Text(errorMessage(code))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.errorText)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            HStack(spacing: 10) {
                Text("Mã lỗi: \(code)")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(theme.errorText.opacity(0.85))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                Button(action: copyDiagnostics) {
                    Text(copied ? "Đã sao chép" : "Sao chép chẩn đoán")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(theme.accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(theme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(PressableButtonStyle())
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(theme.errorBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.top, 14)
        .animation(.easeInOut(duration: 0.2), value: copied)
    }

    private func copyDiagnostics() {
        HapticManager.shared.play(.snap)
        UIPasteboard.general.string = vm.buildDiagnostics(code: code, message: errorMessage(code))
        withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
            copied = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation(.easeInOut(duration: 0.2)) {
                copied = false
            }
        }
    }
}

private struct StageStep: Identifiable {
    let id: Int
    let title: String
}

private let stageSteps: [StageStep] = [
    StageStep(id: 1, title: "Đang đăng nhập"),
    StageStep(id: 2, title: "Đang ký gói tin"),
    StageStep(id: 3, title: "Đang tải ảnh"),
    StageStep(id: 4, title: "Hoàn tất"),
]

private struct ProgressStepsView: View {
    let stage: Int
    let theme: AppTheme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(stageSteps) { step in
                let done = stage >= 4 || stage > step.id
                let active = (stage == step.id && stage < 4) || (stage < 1 && step.id == 1)
                HStack(spacing: 8) {
                    ZStack {
                        Image(systemName: active ? "circle.inset.filled" : "circle")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(done || active ? theme.accent : theme.secondary.opacity(0.6))
                        if done {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(theme.accent)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .frame(width: 18, height: 18)
                    .scaleEffect(active ? 1.1 : 1)
                    Text(step.title)
                        .font(.system(size: 13, weight: active ? .semibold : .regular))
                        .foregroundColor(done || active ? theme.primary : theme.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .animation(.spring(response: 0.32, dampingFraction: 0.72), value: stage)
    }
}

private struct CropView: View {
    @ObservedObject var vm: AvatarViewModel
    let session: CropSession
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var zoom: CGFloat = 1
    @State private var zoomStart: CGFloat = 1
    @State private var offset = CGSize.zero
    @State private var offsetStart = CGSize.zero
    @State private var rotation = 0

    var body: some View {
        let theme = AppTheme(scheme: colorScheme)
        ZStack {
            theme.surface.ignoresSafeArea()
            VStack(spacing: 12) {
                header(theme)
                GeometryReader { geo in
                    let side = max(120, min(geo.size.width - 32, geo.size.height - 8))
                    cropPreview(theme: theme, side: side)
                        .frame(width: side, height: side)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                Text("Kéo để di chuyển · Chạm hai ngón để thu phóng · Khung vuông 512 × 512 px")
                    .font(.system(size: 12))
                    .foregroundColor(theme.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 22)
                if let code = vm.errorCode {
                    Text(errorMessage(code))
                        .font(.system(size: 13))
                        .foregroundColor(theme.errorText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 22)
                }
                controls(theme)
                actionRow(theme)
            }
            .padding(.vertical, 8)
            if vm.imageBusy {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .transition(.opacity)
                ProgressView()
                    .tint(theme.accent)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.22), value: vm.imageBusy)
    }

    private func header(_ theme: AppTheme) -> some View {
        HStack(spacing: 10) {
            Button(action: cancel) {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(theme.primary)
                    .frame(width: 40, height: 40)
                    .background(theme.field)
                    .clipShape(Circle())
            }
            .buttonStyle(PressableButtonStyle())
            .accessibilityLabel("Hủy")
            Text("Cắt ảnh đại diện")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(theme.primary)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
    }

    private func cropPreview(theme: AppTheme, side: CGFloat) -> some View {
        let image = session.image
        let width = max(1, image.size.width)
        let height = max(1, image.size.height)
        let fit = max(side / width, side / height)
        return ZStack {
            Color.white
            Image(uiImage: image)
                .resizable()
                .frame(width: width * fit * zoom, height: height * fit * zoom)
                .rotationEffect(.degrees(Double(rotation)))
                .offset(x: offset.width * side, y: offset.height * side)
        }
        .frame(width: side, height: side)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(theme.accent, lineWidth: 2)
        )
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 1)
                .onChanged { value in
                    offset = CGSize(
                        width: offsetStart.width + value.translation.width / side,
                        height: offsetStart.height + value.translation.height / side
                    )
                }
                .onEnded { _ in offsetStart = offset }
        )
        .simultaneousGesture(
            MagnificationGesture()
                .onChanged { value in
                    zoom = min(max(zoomStart * value, 1), 5)
                }
                .onEnded { _ in zoomStart = zoom }
        )
        .accessibilityLabel("Khung cắt ảnh đại diện")
    }

    private func controls(_ theme: AppTheme) -> some View {
        HStack(spacing: 10) {
            Button(action: {
                guard !vm.imageBusy else { return }
                HapticManager.shared.play(.rotate)
                withAnimation(.spring(response: 0.34, dampingFraction: 0.8)) {
                    rotation = (rotation + 90) % 360
                }
            }) {
                HStack(spacing: 6) {
                    Image(systemName: "rotate.right")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Xoay 90°")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(theme.primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(vm.imageBusy)

            Button(action: resetTransform) {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Đặt lại")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(theme.primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(vm.imageBusy)
        }
        .padding(.horizontal, 16)
    }

    private func actionRow(_ theme: AppTheme) -> some View {
        HStack(spacing: 10) {
            Button(action: cancel) {
                Text("Hủy")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(theme.field)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(vm.imageBusy)

            Button(action: confirm) {
                Text("Dùng ảnh này")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(theme.onAccent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(theme.accent)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(vm.imageBusy)
        }
        .padding(.horizontal, 16)
    }

    private func resetTransform() {
        guard !vm.imageBusy else { return }
        HapticManager.shared.play(.light)
        withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
            zoom = 1
            zoomStart = 1
            offset = .zero
            offsetStart = .zero
            rotation = 0
        }
    }

    private func cancel() {
        if vm.imageBusy { return }
        HapticManager.shared.play(.light)
        vm.cancelCrop()
        dismiss()
    }

    private func confirm() {
        if vm.imageBusy { return }
        HapticManager.shared.play(.snap)
        vm.confirmCrop(
            zoom: zoom,
            offsetX: offset.width,
            offsetY: offset.height,
            rotationDegrees: rotation
        )
    }
}

private struct UpdateOverlay: View {
    let release: ReleaseInfo
    let theme: AppTheme
    let onDismiss: () -> Void
    let onSkip: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture {
                    HapticManager.shared.play(.light)
                    onDismiss()
                }

            VStack(alignment: .leading, spacing: 0) {
                Text("Đã có phiên bản mới")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(theme.primary)
                Text("Phiên bản \(release.version) đã sẵn sàng trên GitHub Releases.")
                    .font(.system(size: 14))
                    .foregroundColor(theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)

                ScrollView {
                    Text(release.notes.isEmpty ? "Bản phát hành này không có ghi chú thay đổi." : release.notes)
                        .font(.system(size: 13))
                        .foregroundColor(theme.primary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                }
                .frame(maxHeight: 170)
                .background(theme.field)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .padding(.top, 14)

                if !release.releaseUrl.isEmpty {
                    Button(action: {
                        HapticManager.shared.play(.light)
                        openExternalURL(release.releaseUrl)
                        onDismiss()
                    }) {
                        Text("Xem bản phát hành")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(theme.onAccent)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(theme.accent)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(PressableButtonStyle())
                    .padding(.top, 16)
                }

                Button(action: {
                    HapticManager.shared.play(.light)
                    onDismiss()
                }) {
                    Text("Để sau")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(theme.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(theme.field)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(PressableButtonStyle())
                .padding(.top, 10)

                Button(action: {
                    HapticManager.shared.play(.selection)
                    onSkip()
                }) {
                    Text("Bỏ qua phiên bản này")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(theme.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(PressableButtonStyle())
                .padding(.top, 4)
            }
            .padding(20)
            .background(theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(.horizontal, 24)
            .frame(maxWidth: 420)
            .overlayAppear()
        }
    }
}

private struct ChangelogOverlay: View {
    let theme: AppTheme
    let onDone: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture {
                    HapticManager.shared.play(.light)
                    onDone()
                }

            VStack(alignment: .leading, spacing: 0) {
                Text("Có gì mới")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(theme.primary)
                Text("Phiên bản \(AppInfo.version)")
                    .font(.system(size: 14))
                    .foregroundColor(theme.secondary)
                    .padding(.top, 4)
                ScrollView {
                    Text(LegalTexts.changelog)
                        .font(.system(size: 13))
                        .foregroundColor(theme.primary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxHeight: 300)
                .padding(.top, 12)
                Button(action: {
                    HapticManager.shared.play(.light)
                    onDone()
                }) {
                    Text("Xong")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(theme.onAccent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(theme.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(PressableButtonStyle())
                .padding(.top, 14)
            }
            .padding(20)
            .background(theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(.horizontal, 24)
            .frame(maxWidth: 420)
            .overlayAppear()
        }
    }
}

private struct LegalDocumentView: View {
    let document: LegalDocument
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let theme = AppTheme(scheme: colorScheme)
        ZStack {
            theme.surface.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(document.title)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(theme.primary)
                        .lineLimit(2)
                    Spacer(minLength: 12)
                    Button(action: {
                        HapticManager.shared.play(.light)
                        dismiss()
                    }) {
                        Text("Xong")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(theme.accent)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(theme.field)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(PressableButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 10)

                ScrollView {
                    Text(document.body)
                        .font(.system(size: 13))
                        .foregroundColor(theme.primary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                }
            }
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
