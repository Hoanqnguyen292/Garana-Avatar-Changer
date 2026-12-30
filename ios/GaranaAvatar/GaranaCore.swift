// Copyright (c) 2026 Hoanqnguyen292. All rights reserved.
// Proprietary source-available license — see LICENSE in the repository root.

import Foundation

struct CoreResponse: Decodable {
    let ok: Bool
    let code: String
    let handle: UInt64?
    let captchaImage: String?

    enum CodingKeys: String, CodingKey {
        case ok
        case code
        case handle
        case captchaImage = "captcha_image"
    }

    init(ok: Bool, code: String, handle: UInt64? = nil, captchaImage: String? = nil) {
        self.ok = ok
        self.code = code
        self.handle = handle
        self.captchaImage = captchaImage
    }
}

struct PrepareResponse: Decodable {
    let ok: Bool
    let code: String
    let image: String?

    init(ok: Bool, code: String, image: String? = nil) {
        self.ok = ok
        self.code = code
        self.image = image
    }
}

/// Thin Swift wrapper around the Rust C ABI in `include/garana.h`.
final class GaranaCore {
    static let shared = GaranaCore()

    private init() {}

    var version: String {
        takeString(garana_version()) ?? "unknown"
    }

    var progress: Int {
        Int(garana_progress())
    }

    func prepareImage(_ data: Data) -> PrepareResponse {
        let pointer: UnsafeMutablePointer<CChar>? = data.withUnsafeBytes { buffer in
            garana_prepare_image(
                buffer.bindMemory(to: UInt8.self).baseAddress,
                data.count
            )
        }
        guard let json = takeString(pointer),
              let response = try? JSONDecoder().decode(PrepareResponse.self, from: Data(json.utf8)) else {
            return PrepareResponse(ok: false, code: "internal_error")
        }
        return response
    }

    func changeAvatar(account: String, password: String, image: Data, model: String) -> CoreResponse {
        let pointer: UnsafeMutablePointer<CChar>? = account.withCString { accountPtr in
            password.withCString { passwordPtr in
                model.withCString { modelPtr in
                    image.withUnsafeBytes { buffer in
                        garana_change_avatar(
                            accountPtr,
                            passwordPtr,
                            buffer.bindMemory(to: UInt8.self).baseAddress,
                            image.count,
                            modelPtr
                        )
                    }
                }
            }
        }
        return decodeChange(pointer)
    }

    func continueCaptcha(handle: UInt64, answer: String) -> CoreResponse {
        let pointer: UnsafeMutablePointer<CChar>? = answer.withCString { answerPtr in
            garana_continue_captcha(handle, answerPtr)
        }
        return decodeChange(pointer)
    }

    func cancel(handle: UInt64) {
        garana_cancel(handle)
    }

    private func decodeChange(_ pointer: UnsafeMutablePointer<CChar>?) -> CoreResponse {
        guard let json = takeString(pointer),
              let response = try? JSONDecoder().decode(CoreResponse.self, from: Data(json.utf8)) else {
            return CoreResponse(ok: false, code: "internal_error")
        }
        return response
    }

    private func takeString(_ pointer: UnsafeMutablePointer<CChar>?) -> String? {
        guard let pointer = pointer else { return nil }
        defer { garana_free_string(pointer) }
        return String(cString: pointer)
    }
}
