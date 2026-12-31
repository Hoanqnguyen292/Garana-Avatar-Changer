// Copyright (c) 2026 Hoanqnguyen292. All rights reserved.
// Proprietary source-available license — see LICENSE in the repository root.

import CoreHaptics
import Foundation
import UIKit

enum HapticStyle: String, CaseIterable, Identifiable {
    case subtle
    case standard
    case strong
    case wave

    var id: String { rawValue }

    var title: String {
        switch self {
        case .subtle: return "Tinh tế"
        case .standard: return "Tiêu chuẩn"
        case .strong: return "Mạnh mẽ"
        case .wave: return "Gợn sóng"
        }
    }

    var detail: String {
        switch self {
        case .subtle: return "Chạm rất nhẹ và ngắn"
        case .standard: return "Cân bằng, rõ và tự nhiên"
        case .strong: return "Dứt khoát, dễ nhận biết"
        case .wave: return "Nhịp rung nối tiếp như sóng"
        }
    }

    var symbol: String {
        switch self {
        case .subtle: return "hand.tap"
        case .standard: return "circle.circle"
        case .strong: return "bolt.fill"
        case .wave: return "waveform"
        }
    }
}

enum HapticEvent {
    case selection
    case light
    case medium
    case success
    case warning
    case error
    case rotate
    case snap
}

/// Plays custom Core Haptics patterns on the iPhone Taptic Engine and falls
/// back to UIKit feedback generators where Core Haptics is unavailable.
final class HapticManager {
    static let shared = HapticManager()
    static let enabledKey = "haptic_enabled"
    static let styleKey = "haptic_style"

    private var engine: CHHapticEngine?
    private let hardwareSupportsHaptics = CHHapticEngine.capabilitiesForHardware().supportsHaptics

    var isSupported: Bool { hardwareSupportsHaptics }

    private init() {}

    private var isEnabled: Bool {
        let defaults = UserDefaults.standard
        guard defaults.object(forKey: Self.enabledKey) != nil else { return true }
        return defaults.bool(forKey: Self.enabledKey)
    }

    private var style: HapticStyle {
        let raw = UserDefaults.standard.string(forKey: Self.styleKey) ?? ""
        return HapticStyle(rawValue: raw) ?? .standard
    }

    func play(_ event: HapticEvent) {
        guard isEnabled else { return }
        if Thread.isMainThread {
            perform(event)
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.perform(event)
            }
        }
    }

    private func perform(_ event: HapticEvent) {
        guard isEnabled else { return }
        if hardwareSupportsHaptics, playCore(event) { return }
        playFallback(event)
    }

    private func ensureEngine() -> CHHapticEngine? {
        if let engine = engine { return engine }
        guard hardwareSupportsHaptics else { return nil }
        do {
            let created = try CHHapticEngine()
            created.isAutoShutdownEnabled = true
            created.stoppedHandler = { [weak self] _ in
                DispatchQueue.main.async { self?.engine = nil }
            }
            created.resetHandler = { [weak self] in
                DispatchQueue.main.async {
                    guard let self = self, let engine = self.engine else { return }
                    try? engine.start()
                }
            }
            try created.start()
            engine = created
            return created
        } catch {
            engine = nil
            return nil
        }
    }

    private func playCore(_ event: HapticEvent) -> Bool {
        guard let engine = ensureEngine() else { return false }
        do {
            let events = makeEvents(for: event, style: style)
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
            return true
        } catch {
            self.engine = nil
            return false
        }
    }

    private func clamp(_ value: Float) -> Float {
        min(max(value, 0), 1)
    }

    private func transient(at time: TimeInterval, intensity: Float, sharpness: Float) -> CHHapticEvent {
        CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: clamp(intensity)),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: clamp(sharpness)),
            ],
            relativeTime: time
        )
    }

    private func continuous(
        at time: TimeInterval,
        duration: TimeInterval,
        intensity: Float,
        sharpness: Float
    ) -> CHHapticEvent {
        CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: clamp(intensity)),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: clamp(sharpness)),
            ],
            relativeTime: time,
            duration: duration
        )
    }

    private func makeEvents(for event: HapticEvent, style: HapticStyle) -> [CHHapticEvent] {
        if style == .wave {
            switch event {
            case .selection, .rotate:
                return [
                    continuous(at: 0, duration: 0.14, intensity: 0.35, sharpness: 0.35),
                    continuous(at: 0.12, duration: 0.18, intensity: 0.55, sharpness: 0.45),
                ]
            case .light, .snap:
                return [
                    continuous(at: 0, duration: 0.16, intensity: 0.35, sharpness: 0.35),
                    continuous(at: 0.13, duration: 0.2, intensity: 0.65, sharpness: 0.5),
                ]
            case .medium:
                return [
                    continuous(at: 0, duration: 0.14, intensity: 0.45, sharpness: 0.4),
                    continuous(at: 0.12, duration: 0.16, intensity: 0.75, sharpness: 0.55),
                    continuous(at: 0.26, duration: 0.18, intensity: 0.5, sharpness: 0.45),
                ]
            case .success:
                return [
                    continuous(at: 0, duration: 0.16, intensity: 0.4, sharpness: 0.4),
                    continuous(at: 0.13, duration: 0.18, intensity: 0.7, sharpness: 0.55),
                    continuous(at: 0.28, duration: 0.22, intensity: 0.95, sharpness: 0.65),
                ]
            case .warning:
                return [
                    continuous(at: 0, duration: 0.2, intensity: 0.55, sharpness: 0.65),
                    continuous(at: 0.2, duration: 0.22, intensity: 0.75, sharpness: 0.7),
                ]
            case .error:
                return [
                    continuous(at: 0, duration: 0.22, intensity: 0.7, sharpness: 0.75),
                    continuous(at: 0.16, duration: 0.22, intensity: 0.85, sharpness: 0.8),
                    continuous(at: 0.32, duration: 0.2, intensity: 0.6, sharpness: 0.7),
                ]
            }
        }

        let scale: Float
        let sharp: Float
        switch style {
        case .subtle:
            scale = 0.55
            sharp = 0.35
        case .strong:
            scale = 1.0
            sharp = 0.85
        default:
            scale = 0.82
            sharp = 0.55
        }

        switch event {
        case .selection:
            return [transient(at: 0, intensity: 0.28 * scale, sharpness: 0.35 * sharp)]
        case .light:
            return [transient(at: 0, intensity: 0.38 * scale, sharpness: 0.4 * sharp)]
        case .snap:
            return [
                transient(at: 0, intensity: 0.45 * scale, sharpness: 0.6 * sharp),
                transient(at: 0.05, intensity: 0.28 * scale, sharpness: 0.35 * sharp),
            ]
        case .rotate:
            return [
                transient(at: 0, intensity: 0.35 * scale, sharpness: 0.45 * sharp),
                transient(at: 0.075, intensity: 0.55 * scale, sharpness: 0.55 * sharp),
            ]
        case .medium:
            return [transient(at: 0, intensity: 0.65 * scale, sharpness: 0.5 * sharp)]
        case .success:
            return [
                transient(at: 0, intensity: 0.45 * scale, sharpness: 0.4 * sharp),
                transient(at: 0.11, intensity: 0.65 * scale, sharpness: 0.5 * sharp),
                transient(at: 0.24, intensity: 0.85 * scale, sharpness: 0.6 * sharp),
            ]
        case .warning:
            return [
                transient(at: 0, intensity: 0.6 * scale, sharpness: 0.65 * sharp),
                transient(at: 0.14, intensity: 0.6 * scale, sharpness: 0.65 * sharp),
            ]
        case .error:
            return [
                transient(at: 0, intensity: 0.8 * scale, sharpness: 0.75 * sharp),
                transient(at: 0.1, intensity: 0.6 * scale, sharpness: 0.6 * sharp),
                transient(at: 0.2, intensity: 0.75 * scale, sharpness: 0.7 * sharp),
            ]
        }
    }

    private func playFallback(_ event: HapticEvent) {
        switch event {
        case .success:
            let generator = UINotificationFeedbackGenerator()
            generator.prepare()
            generator.notificationOccurred(.success)
        case .warning:
            let generator = UINotificationFeedbackGenerator()
            generator.prepare()
            generator.notificationOccurred(.warning)
        case .error:
            let generator = UINotificationFeedbackGenerator()
            generator.prepare()
            generator.notificationOccurred(.error)
        default:
            let impactStyle: UIImpactFeedbackGenerator.FeedbackStyle
            let intensity: CGFloat
            switch style {
            case .subtle:
                impactStyle = .light
                intensity = 0.55
            case .strong:
                impactStyle = .heavy
                intensity = 1.0
            case .wave:
                impactStyle = .soft
                intensity = 0.7
            default:
                impactStyle = .medium
                intensity = 0.85
            }

            let generator = UIImpactFeedbackGenerator(style: impactStyle)
            generator.prepare()
            if style == .wave {
                generator.impactOccurred(intensity: event == .selection ? intensity * 0.55 : intensity)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                    let second = UIImpactFeedbackGenerator(style: .medium)
                    second.prepare()
                    second.impactOccurred(intensity: min(1, intensity + 0.2))
                }
            } else if event == .rotate || event == .snap {
                generator.impactOccurred(intensity: intensity)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.07) {
                    let second = UIImpactFeedbackGenerator(style: impactStyle)
                    second.prepare()
                    second.impactOccurred(intensity: intensity * 0.7)
                }
            } else {
                generator.impactOccurred(intensity: event == .selection ? intensity * 0.55 : intensity)
            }
        }
    }
}
