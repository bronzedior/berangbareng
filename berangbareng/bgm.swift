//
//  bgm.swift
//  berangbareng
//
//  Created by Fransiscus Bronzedior Driandonny Noryon on 29/03/26.
//

import AVFoundation
import Combine

@MainActor
final class AudioManager: ObservableObject {

    static let shared = AudioManager()
    private init() {}

    private var player:      AVAudioPlayer?
    private var fadeTimer:   Timer?

    enum Track: String {
        case home     = "home"
        case level1   = "level1"
        case level2   = "level2"
        case level3   = "level3"
        case level4   = "level4"
        case level5   = "level5"
        case cutscene = "cutscene"

        static func forLevel(_ index: Int) -> Track {
            [.level1, .level2, .level3, .level4, .level5][safe: index] ?? .level1
        }
    }

    func play(_ track: Track, fadeDuration: Double = 1.2) {
        if let current = player,
           current.isPlaying,
           currentTrack == track { return }

        currentTrack = track

        guard let url = Bundle.main.url(forResource: track.rawValue, withExtension: "mp3") else {
            print("[AudioManager] ⚠️ Missing file: \(track.rawValue).mp3")
            return
        }

        if player?.isPlaying == true {
            fadeOut(duration: fadeDuration * 0.5) { [weak self] in
                self?.startPlayer(url: url, fadeDuration: fadeDuration * 0.5)
            }
        } else {
            startPlayer(url: url, fadeDuration: fadeDuration)
        }
    }

    func stop(fadeDuration: Double = 0.8) {
        currentTrack = nil
        fadeOut(duration: fadeDuration) { [weak self] in
            self?.player?.stop()
            self?.player = nil
        }
    }

    private var currentTrack: Track?

    private func startPlayer(url: URL, fadeDuration: Double) {
        do {
            let p = try AVAudioPlayer(contentsOf: url)
            p.numberOfLoops = -1
            p.volume = 0
            p.prepareToPlay()
            p.play()
            player = p
            fadeIn(player: p, duration: fadeDuration)
        } catch {
            print("[AudioManager] Failed to load \(url.lastPathComponent): \(error)")
        }
    }

    private func fadeIn(player: AVAudioPlayer, duration: Double) {
        cancelFade()
        let steps    = 30
        let interval = duration / Double(steps)
        var step     = 0

        fadeTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self, weak player] t in
            guard let player else { t.invalidate(); return }
            step += 1
            player.volume = Float(step) / Float(steps)
            if step >= steps { t.invalidate(); self?.fadeTimer = nil }
        }
    }

    private func fadeOut(duration: Double, completion: @escaping () -> Void) {
        cancelFade()
        guard let player, player.isPlaying else { completion(); return }

        let startVol = player.volume
        let steps    = 30
        let interval = duration / Double(steps)
        var step     = 0

        fadeTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self, weak player] t in
            guard let player else { t.invalidate(); completion(); return }
            step += 1
            player.volume = startVol * (1 - Float(step) / Float(steps))
            if step >= steps {
                t.invalidate()
                self?.fadeTimer = nil
                player.stop()
                completion()
            }
        }
    }

    private func cancelFade() {
        fadeTimer?.invalidate()
        fadeTimer = nil
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
