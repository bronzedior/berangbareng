//
//  haptic.swift
//  berangbareng
//
//  Created by Fransiscus Bronzedior Driandonny Noryon on 29/03/26.
//

import CoreHaptics

final class HapticManager {

    static let shared = HapticManager()
    private init() { prepare() }

    private var engine: CHHapticEngine?

    private func prepare() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            engine?.isAutoShutdownEnabled = true
            try engine?.start()

            engine?.stoppedHandler = { [weak self] _ in
                try? self?.engine?.start()
            }
            engine?.resetHandler = { [weak self] in
                try? self?.engine?.start()
            }
        } catch {
            print("[HapticManager] Engine init failed: \(error)")
        }
    }

    func playHit() {
        play(events: [
            CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    .init(parameterID: .hapticIntensity, value: 1.0),
                    .init(parameterID: .hapticSharpness, value: 0.9),
                ],
                relativeTime: 0
            )
        ])
    }

    func playMiss() {
        play(events: [
            CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    .init(parameterID: .hapticIntensity, value: 0.28),
                    .init(parameterID: .hapticSharpness, value: 0.1),
                ],
                relativeTime: 0
            )
        ])
    }

    private func play(events: [CHHapticEvent]) {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics,
              let engine else { return }
        do {
            if engine.currentTime == 0 { try engine.start() }
            let pattern = try CHHapticPattern(events: events, parameterCurves: [])
            try engine.makePlayer(with: pattern).start(atTime: CHHapticTimeImmediate)
        } catch {
            print("[HapticManager] Playback error: \(error)")
        }
    }
}
