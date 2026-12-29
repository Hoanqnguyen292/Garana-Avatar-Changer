import Combine
import Foundation
import ImageIO
import UIKit

struct CaptchaPrompt {
    let handle: UInt64
    let image: UIImage
    let errorCode: String?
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

    private var imageBytes: Data?
    private var pendingHandle: UInt64 = 0
    private static let maxImageBytes = 32 * 1024 * 1024

    private enum LoadResult {
        case ready(Data, UIImage)
        case failed(String)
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
            let result = Self.loadImage(raw)
            DispatchQueue.main.async {
                self.imageBusy = false
                switch result {
                case .ready(let bytes, let image):
                    self.imageBytes = bytes
                    self.previewImage = image
                    self.imageReady = true
                    self.errorCode = nil
                case .failed(let code):
                    self.errorCode = code
                }
            }
        }
    }

    func submit() {
        if busy || imageBusy { return }
        let account = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let pass = password
        let image = imageBytes
        if account.isEmpty {
            errorCode = "missing_username"
            return
        }
        if pass.isEmpty {
            errorCode = "missing_password"
            return
        }
        guard let image = image, imageReady else {
            errorCode = "missing_image"
            return
        }

        errorCode = nil
        busy = true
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
        captcha = CaptchaPrompt(handle: prompt.handle, image: prompt.image, errorCode: nil)
        DispatchQueue.global(qos: .userInitiated).async {
            let response = GaranaCore.shared.continueCaptcha(handle: prompt.handle, answer: answer)
            DispatchQueue.main.async {
                self.captchaBusy = false
                self.handleResponse(response, fromCaptcha: true)
            }
        }
    }

    func cancelCaptcha() {
        if captchaBusy { return }
        let handle = captcha?.handle ?? pendingHandle
        captcha = nil
        pendingHandle = 0
        busy = false
        captchaBusy = false
        captchaAnswer = ""
        errorCode = nil
        if handle > 0 {
            DispatchQueue.global(qos: .userInitiated).async {
                GaranaCore.shared.cancel(handle: handle)
            }
        }
    }

    func dismissSuccess() {
        successVisible = false
    }

    private func handleResponse(_ response: CoreResponse, fromCaptcha: Bool) {
        if response.ok {
            captcha = nil
            pendingHandle = 0
            busy = false
            captchaBusy = false
            captchaAnswer = ""
            errorCode = nil
            password = ""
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
        errorCode = response.code.isEmpty ? "internal_error" : response.code
    }

    private static func loadImage(_ raw: Data) -> LoadResult {
        let core = GaranaCore.shared
        var prepared = core.prepareImage(raw)
        if !prepared.ok {
            guard let normalized = normalizeWithImageIO(raw) else {
                return .failed(prepared.code.isEmpty ? "image_loading" : prepared.code)
            }
            prepared = core.prepareImage(normalized)
            if !prepared.ok {
                return .failed(prepared.code.isEmpty ? "image_loading" : prepared.code)
            }
        }
        guard let base64 = prepared.image,
              let bytes = Data(base64Encoded: base64),
              let image = UIImage(data: bytes) else {
            return .failed("image_loading")
        }
        return .ready(bytes, image)
    }

    /// Decode HEIC/HEIF or very large photos with ImageIO, centre-crop to a
    /// square and render a 512x512 PNG for the Rust core.
    private static func normalizeWithImageIO(_ data: Data) -> Data? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 2048,
            kCGImageSourceShouldCacheImmediately: true,
        ]
        guard let thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        let width = thumbnail.width
        let height = thumbnail.height
        guard width > 0, height > 0 else { return nil }
        let side = min(width, height)
        let cropRect = CGRect(
            x: (width - side) / 2,
            y: (height - side) / 2,
            width: side,
            height: side
        )
        guard let cropped = thumbnail.cropping(to: cropRect) else { return nil }
        let target = CGSize(width: 512, height: 512)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: target, format: format)
        let output = renderer.image { context in
            let cg = context.cgContext
            cg.setFillColor(UIColor.white.cgColor)
            cg.fill(CGRect(origin: .zero, size: target))
            UIImage(cgImage: cropped).draw(in: CGRect(origin: .zero, size: target))
        }
        return output.pngData()
    }
}
