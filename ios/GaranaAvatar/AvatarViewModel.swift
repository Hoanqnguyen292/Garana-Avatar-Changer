// Copyright (c) 2026 Hoanqnguyen292. All rights reserved.
// Proprietary source-available license — see LICENSE in the repository root.

import Combine
import CryptoKit
import Foundation
import ImageIO
import UIKit

struct CaptchaPrompt {
    let handle: UInt64
    let image: UIImage
    let errorCode: String?
}

struct CropSession: Identifiable {
    let id = UUID()
    let image: UIImage
}

struct HistoryItem: Identifiable {
    let id: String
    let image: UIImage
}

final class AvatarViewModel: ObservableObject {
    @Published var username = ""
    @Published var password = ""
    @Published var previewImage: UIImage?
    @Published var imageReady = false
    @Published var imageBusy = false
    @Published var busy = false
    @Published var errorCode: String?
    @Published var captcha: CaptchaPrompt?
    @Published var captchaBusy = false
    @Published var captchaAnswer = ""
    @Published var successVisible = false
    @Published var stage = 0

    @Published var cropSession: CropSession?
    @Published var history: [HistoryItem] = []
    @Published var savedAccounts: [String] = []
    @Published var saveAccountsEnabled = false
    @Published var updateStatus: UpdateStatus = .idle
    @Published var showUpdateDialog = false
    @Published var changelogVisible = false

    private var imageBytes: Data?
    private var pendingHandle: UInt64 = 0
    private var progressTimer: Timer?
    private let defaults = UserDefaults.standard
    private let historyDirectory: URL

    private static let maxImageBytes = 32 * 1024 * 1024
    private static let maxHistory = 8
    private static let maxSavedAccounts = 10
    private static let maxEditorEdge: CGFloat = 2048
    private static let avatarSize: CGFloat = 512
    private static let updateInterval: TimeInterval = 24 * 60 * 60

    private enum DefaultsKey {
        static let saveAccounts = "save_accounts_enabled"
        static let savedAccounts = "saved_accounts_v1"
        static let lastUpdateCheck = "last_update_check"
        static let latestRelease = "latest_release"
        static let skippedVersion = "skipped_version"
        static let lastSeenVersion = "last_seen_version"
    }

    init() {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        historyDirectory = base.appendingPathComponent("avatar_history", isDirectory: true)
        saveAccountsEnabled = defaults.bool(forKey: DefaultsKey.saveAccounts)
        savedAccounts = (defaults.stringArray(forKey: DefaultsKey.savedAccounts) ?? [])
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        loadHistory()
        maybeShowChangelogAfterUpdate()
        maybeAutoCheckUpdates()
    }

    deinit {
        progressTimer?.invalidate()
    }

    func onUsernameChange(_ value: String) {
        if busy { return }
        username = value
        if errorCode != nil { errorCode = nil }
    }

    func onPasswordChange(_ value: String) {
        if busy { return }
        password = value
        if errorCode != nil { errorCode = nil }
    }

    func selectSavedAccount(_ account: String) {
        if busy { return }
        username = account
        if errorCode != nil { errorCode = nil }
    }

    func removeSavedAccount(_ account: String) {
        savedAccounts.removeAll { $0 == account }
        persistSavedAccounts()
    }

    func clearSavedAccounts() {
        savedAccounts = []
        persistSavedAccounts()
    }

    func updateSaveAccountsEnabled(_ enabled: Bool) {
        saveAccountsEnabled = enabled
        defaults.set(enabled, forKey: DefaultsKey.saveAccounts)
    }

    private func persistSavedAccounts() {
        defaults.set(savedAccounts, forKey: DefaultsKey.savedAccounts)
    }

    private func rememberAccount(_ account: String) {
        guard saveAccountsEnabled else { return }
        let trimmed = account.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        var updated = savedAccounts.filter { $0.caseInsensitiveCompare(trimmed) != .orderedSame }
        updated.insert(trimmed, at: 0)
        savedAccounts = Array(updated.prefix(Self.maxSavedAccounts))
        persistSavedAccounts()
    }

    // MARK: - Updates

    private func maybeAutoCheckUpdates() {
        if let cached = ReleaseInfo.decodedJSON(defaults.string(forKey: DefaultsKey.latestRelease)),
           UpdateChecker.isNewer(latest: cached.version, current: AppInfo.version) {
            updateStatus = .available(cached)
        }
        let lastCheck = defaults.double(forKey: DefaultsKey.lastUpdateCheck)
        if Date().timeIntervalSince1970 - lastCheck >= Self.updateInterval {
            checkForUpdates(manual: false)
        }
    }

    func checkForUpdates(manual: Bool = true) {
        if case .checking = updateStatus { return }
        let previous = updateStatus
        updateStatus = .checking
        UpdateChecker.fetchLatest { [weak self] result in
            guard let self = self else { return }
            let now = Date()
            switch result {
            case .success(let release):
                self.defaults.set(now.timeIntervalSince1970, forKey: DefaultsKey.lastUpdateCheck)
                if let json = release.encodedJSON() {
                    self.defaults.set(json, forKey: DefaultsKey.latestRelease)
                }
                if UpdateChecker.isNewer(latest: release.version, current: AppInfo.version) {
                    self.updateStatus = .available(release)
                    if self.defaults.string(forKey: DefaultsKey.skippedVersion) != release.version {
                        self.showUpdateDialog = true
                    }
                } else {
                    self.updateStatus = .upToDate(now)
                }
            case .failure:
                self.defaults.set(now.timeIntervalSince1970, forKey: DefaultsKey.lastUpdateCheck)
                if manual {
                    self.updateStatus = .failed
                } else {
                    self.updateStatus = previous
                }
            }
        }
    }

    func dismissUpdateDialog() {
        showUpdateDialog = false
    }

    func skipAvailableVersion() {
        guard case .available(let release) = updateStatus else { return }
        defaults.set(release.version, forKey: DefaultsKey.skippedVersion)
        showUpdateDialog = false
    }

    func isVersionSkipped(_ version: String) -> Bool {
        defaults.string(forKey: DefaultsKey.skippedVersion) == version
    }

    var updateStatusText: String {
        switch updateStatus {
        case .idle:
            return "Chạm để kiểm tra GitHub Releases"
        case .checking:
            return "Đang kiểm tra…"
        case .upToDate:
            return "Bạn đang dùng bản mới nhất"
        case .available(let release):
            if isVersionSkipped(release.version) {
                return "Đã có phiên bản \(release.version) (đã bỏ qua)"
            }
            return "Đã có phiên bản \(release.version)"
        case .failed:
            return "Không thể kiểm tra. Chạm để thử lại."
        }
    }

    private func maybeShowChangelogAfterUpdate() {
        if let lastSeen = defaults.string(forKey: DefaultsKey.lastSeenVersion),
           lastSeen != AppInfo.version {
            changelogVisible = true
        }
        defaults.set(AppInfo.version, forKey: DefaultsKey.lastSeenVersion)
    }

    func openChangelog() {
        changelogVisible = true
    }

    func dismissChangelog() {
        changelogVisible = false
    }

    // MARK: - Image history

    private func loadHistory() {
        let fm = FileManager.default
        let keys: [URLResourceKey] = [.contentModificationDateKey]
        let urls = (try? fm.contentsOfDirectory(
            at: historyDirectory,
            includingPropertiesForKeys: keys,
            options: [.skipsHiddenFiles]
        )) ?? []
        let sorted = urls
            .filter { $0.pathExtension.lowercased() == "img" }
            .sorted { left, right in
                let l = (try? left.resourceValues(forKeys: Set(keys)).contentModificationDate) ?? .distantPast
                let r = (try? right.resourceValues(forKeys: Set(keys)).contentModificationDate) ?? .distantPast
                return l > r
            }
        var items: [HistoryItem] = []
        for url in sorted.prefix(Self.maxHistory) {
            guard let data = try? Data(contentsOf: url),
                  let image = UIImage(data: data) else { continue }
            items.append(HistoryItem(id: url.lastPathComponent, image: image))
        }
        history = items
    }

    private func rememberHistoryImage(_ bytes: Data) {
        guard !bytes.isEmpty else { return }
        let directory = historyDirectory
        let name = String(Self.sha256(bytes).prefix(24)) + ".img"
        DispatchQueue.global(qos: .userInitiated).async {
            let fm = FileManager.default
            do {
                try fm.createDirectory(at: directory, withIntermediateDirectories: true)
                var directoryURL = directory
                var values = URLResourceValues()
                values.isExcludedFromBackup = true
                try? directoryURL.setResourceValues(values)
                let file = directory.appendingPathComponent(String(name))
                if fm.fileExists(atPath: file.path) {
                    try? fm.setAttributes([.modificationDate: Date()], ofItemAtPath: file.path)
                } else {
                    try bytes.write(to: file, options: .atomic)
                    let others = (try? fm.contentsOfDirectory(
                        at: directory,
                        includingPropertiesForKeys: [.contentModificationDateKey],
                        options: [.skipsHiddenFiles]
                    ))?
                        .filter { $0.pathExtension.lowercased() == "img" && $0.lastPathComponent != name }
                        .sorted { left, right in
                            let l = (try? left.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                            let r = (try? right.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                            return l > r
                        } ?? []
                    for old in others.dropFirst(Self.maxHistory - 1) {
                        try? fm.removeItem(at: old)
                    }
                }
            } catch {
                // History is best-effort and never blocks avatar changes.
            }
            DispatchQueue.main.async { [weak self] in
                self?.loadHistory()
            }
        }
    }

    func useHistoryImage(_ id: String) {
        if busy || imageBusy { return }
        let safeId = URL(fileURLWithPath: id).lastPathComponent
        guard safeId == id && safeId.lowercased().hasSuffix(".img") else {
            errorCode = "image_unreadable"
            return
        }
        let file = historyDirectory.appendingPathComponent(safeId)
        DispatchQueue.global(qos: .userInitiated).async {
            let data = try? Data(contentsOf: file)
            let image = data.flatMap { UIImage(data: $0) }
            if data != nil {
                try? FileManager.default.setAttributes([.modificationDate: Date()], ofItemAtPath: file.path)
            }
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                if let data = data, let image = image {
                    self.imageBytes = data
                    self.previewImage = image
                    self.imageReady = true
                    self.cropSession = nil
                    self.errorCode = nil
                    self.loadHistory()
                } else {
                    self.errorCode = "image_unreadable"
                }
            }
        }
    }

    func clearHistory() {
        history = []
        let directory = historyDirectory
        DispatchQueue.global(qos: .userInitiated).async {
            try? FileManager.default.removeItem(at: directory)
        }
    }

    private static func sha256(_ bytes: Data) -> String {
        SHA256.hash(data: bytes).map { String(format: "%02x", $0) }.joined()
    }

    // MARK: - Image picking and manual cropper

    func onImagePicked(_ data: Data?) {
        if busy || imageBusy { return }
        guard let raw = data, !raw.isEmpty else {
            errorCode = "image_unreadable"
            return
        }
        if raw.count > Self.maxImageBytes {
            errorCode = "image_too_large"
            return
        }
        imageBusy = true
        errorCode = nil
        DispatchQueue.global(qos: .userInitiated).async {
            let image = Self.decodeForEditing(raw)
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.imageBusy = false
                if let image = image {
                    self.cropSession = CropSession(image: image)
                    self.errorCode = nil
                } else {
                    self.errorCode = "image_loading"
                }
            }
        }
    }

    func cancelCrop() {
        if imageBusy { return }
        cropSession = nil
        errorCode = nil
    }

    func confirmCrop(zoom: CGFloat, offsetX: CGFloat, offsetY: CGFloat, rotationDegrees: Int) {
        guard let session = cropSession else { return }
        if busy || imageBusy { return }
        imageBusy = true
        errorCode = nil
        let clampedZoom = min(max(zoom, 1), 5)
        DispatchQueue.global(qos: .userInitiated).async {
            var preparedBytes: Data?
            if let rendered = Self.renderCroppedAvatar(
                session.image,
                zoom: clampedZoom,
                offsetX: offsetX,
                offsetY: offsetY,
                rotationDegrees: rotationDegrees
            ) {
                let response = GaranaCore.shared.prepareImage(rendered)
                if response.ok,
                   let base64 = response.image,
                   let bytes = Data(base64Encoded: base64),
                   UIImage(data: bytes) != nil {
                    preparedBytes = bytes
                }
            }
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.imageBusy = false
                if let bytes = preparedBytes, let image = UIImage(data: bytes) {
                    self.imageBytes = bytes
                    self.previewImage = image
                    self.imageReady = true
                    self.cropSession = nil
                    self.errorCode = nil
                } else {
                    self.errorCode = "image_loading"
                }
            }
        }
    }

    private static func decodeForEditing(_ data: Data) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: Int(maxEditorEdge),
            kCGImageSourceShouldCacheImmediately: true,
        ]
        if let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) {
            return UIImage(cgImage: cgImage, scale: 1, orientation: .up)
        }
        guard let image = UIImage(data: data) else { return nil }
        let largest = max(image.size.width, image.size.height)
        guard largest > 0 else { return nil }
        let ratio = min(1, maxEditorEdge / largest)
        let target = CGSize(
            width: max(1, (image.size.width * ratio).rounded()),
            height: max(1, (image.size.height * ratio).rounded())
        )
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: target, format: format)
        return renderer.image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: target))
            image.draw(in: CGRect(origin: .zero, size: target))
        }
    }

    private static func renderCroppedAvatar(
        _ image: UIImage,
        zoom: CGFloat,
        offsetX: CGFloat,
        offsetY: CGFloat,
        rotationDegrees: Int
    ) -> Data? {
        let side = avatarSize
        let width = image.size.width
        let height = image.size.height
        guard width > 0, height > 0 else { return nil }
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format)
        let output = renderer.image { context in
            let cg = context.cgContext
            UIColor.white.setFill()
            cg.fill(CGRect(x: 0, y: 0, width: side, height: side))
            let fit = max(side / width, side / height)
            let scale = fit * zoom
            cg.translateBy(x: side / 2 + offsetX * side, y: side / 2 + offsetY * side)
            cg.rotate(by: CGFloat(rotationDegrees) * .pi / 180)
            cg.scaleBy(x: scale, y: scale)
            cg.translateBy(x: -width / 2, y: -height / 2)
            image.draw(in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        return output.pngData()
    }

    // MARK: - Change avatar flow

    func submit() {
        if busy || imageBusy { return }
        let account = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let pass = password
        if account.isEmpty {
            errorCode = "missing_username"
            return
        }
        if pass.isEmpty {
            errorCode = "missing_password"
            return
        }
        guard let image = imageBytes, imageReady else {
            errorCode = "missing_image"
            return
        }

        errorCode = nil
        busy = true
        stage = 0
        startProgressPolling()
        let model = UIDevice.current.model
        DispatchQueue.global(qos: .userInitiated).async {
            let response = GaranaCore.shared.changeAvatar(
                account: account,
                password: pass,
                image: image,
                model: model
            )
            DispatchQueue.main.async {
                self.handleResponse(response, fromCaptcha: false)
            }
        }
    }

    func updateCaptchaAnswer(_ value: String) {
        captchaAnswer = value
        if captcha?.errorCode == "captcha_empty" {
            captcha = captcha.map { CaptchaPrompt(handle: $0.handle, image: $0.image, errorCode: nil) }
        }
    }

    func submitCaptcha() {
        guard let prompt = captcha, !captchaBusy else { return }
        let answer = captchaAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        if answer.isEmpty {
            captcha = CaptchaPrompt(handle: prompt.handle, image: prompt.image, errorCode: "captcha_empty")
            return
        }
        captchaBusy = true
        stage = 0
        captcha = CaptchaPrompt(handle: prompt.handle, image: prompt.image, errorCode: nil)
        startProgressPolling()
        DispatchQueue.global(qos: .userInitiated).async {
            let response = GaranaCore.shared.continueCaptcha(handle: prompt.handle, answer: answer)
            DispatchQueue.main.async {
                self.captchaBusy = false
                self.handleResponse(response, fromCaptcha: true)
            }
        }
    }

    private func startProgressPolling() {
        stopProgressPolling()
        let timer = Timer(timeInterval: 0.12, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let current = GaranaCore.shared.progress
            if current >= 1 && current <= 4 && self.stage != current {
                self.stage = current
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        progressTimer = timer
    }

    private func stopProgressPolling() {
        progressTimer?.invalidate()
        progressTimer = nil
    }

    func cancelCaptcha() {
        if captchaBusy { return }
        let handle = captcha?.handle ?? pendingHandle
        stopProgressPolling()
        captcha = nil
        pendingHandle = 0
        busy = false
        captchaBusy = false
        captchaAnswer = ""
        stage = 0
        errorCode = nil
        if handle > 0 {
            DispatchQueue.global(qos: .userInitiated).async {
                GaranaCore.shared.cancel(handle: handle)
            }
        }
    }

    func dismissSuccess() {
        successVisible = false
        if stage == 4 { stage = 0 }
    }

    func buildDiagnostics(code: String, message: String) -> String {
        AppInfo.diagnostics(errorCode: code, message: message)
    }

    private func handleResponse(_ response: CoreResponse, fromCaptcha: Bool) {
        stopProgressPolling()
        if response.ok {
            captcha = nil
            pendingHandle = 0
            busy = false
            captchaBusy = false
            captchaAnswer = ""
            errorCode = nil
            password = ""
            stage = 4
            rememberAccount(username)
            if let bytes = imageBytes {
                rememberHistoryImage(bytes)
            }
            successVisible = true
            return
        }

        if response.code == "captcha_required",
           let handle = response.handle,
           handle > 0,
           let base64 = response.captchaImage,
           let data = Data(base64Encoded: base64),
           let image = UIImage(data: data) {
            pendingHandle = handle
            busy = true
            stage = 0
            captchaAnswer = ""
            captcha = CaptchaPrompt(
                handle: handle,
                image: image,
                errorCode: fromCaptcha ? "captcha_wrong" : nil
            )
            return
        }

        pendingHandle = 0
        captcha = nil
        busy = false
        captchaBusy = false
        captchaAnswer = ""
        stage = 0
        if response.code == "captcha_required" && response.captchaImage != nil {
            errorCode = "captcha_fetch_failed"
        } else {
            errorCode = response.code.isEmpty ? "internal_error" : response.code
        }
    }
}
