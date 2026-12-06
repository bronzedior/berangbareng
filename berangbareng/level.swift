//
//  level.swift
//  berangbareng
//
//  Created by Fransiscus Bronzedior Driandonny Noryon on 24/03/26.
//

import Foundation
import Combine

struct Level {
    let index: Int
    let name: String
    let subtitle: String
    let assetName: String
    let requiredTaps: Int
    let spawnInterval: TimeInterval
    let ringDuration: TimeInterval
    let narration: String
}

extension Level {
    static let all: [Level] = [
        Level(index: 0, name: "Awake", subtitle: "Level 1", assetName: "Awake", requiredTaps: 6, spawnInterval: 1.2, ringDuration: 1.2, narration: "Your eyes open for the first time.\nThe world is blurry. Cold. Strange.\nBut you are here — and you are hungry."),
        Level(index: 1, name: "Gnaw", subtitle: "Level 2", assetName: "Tree", requiredTaps: 8, spawnInterval: 1, ringDuration: 1, narration: "A great oak stands before you.\nYour teeth know what to do\nbefore your mind does."),
        Level(index: 2, name: "Shipwright", subtitle: "Level 3", assetName: "Ship", requiredTaps: 9, spawnInterval: 0.8, ringDuration: 0.8, narration: "The logs are yours now.\nSomething inside you remembers\nhow to build a way out."),
        Level(index: 3, name: "Sailor's Tailor", subtitle: "Level 4", assetName: "Weave", requiredTaps: 10, spawnInterval: 0.65, ringDuration: 0.65, narration: "A sailor without a uniform\nis just someone lost at sea.\nYou begin to stitch yourself together."),
        Level(index: 4, name: "Part of the crew", subtitle: "Level 5", assetName: "Crew", requiredTaps: 12, spawnInterval: 0.5, ringDuration: 0.5, narration: "The flag rises.\nThe wind fills the sail.\nYou were never just a beaver.")
    ]
}

enum TapQuality {
    case perfect
    case imperfect
}

@MainActor
final class LevelProgress: ObservableObject {
    @Published var currentLevelIndex: Int = 0
    @Published var tapAccumulator: Double = 0
    
    var currentLevel: Level { Level.all[currentLevelIndex] }
    
    var percentComplete: Double {
        min(tapAccumulator / Double(currentLevel.requiredTaps) * 100, 100)
    }
    
    @discardableResult
    func registerTap(quality: TapQuality) -> Bool {
        let value: Double = quality == .perfect ? 1.0 : 0.5
        tapAccumulator = min(tapAccumulator + value, Double(currentLevel.requiredTaps))
        return tapAccumulator >= Double(currentLevel.requiredTaps)
    }
     
    func advanceLevel() -> Bool {
        guard currentLevelIndex < Level.all.count - 1 else { return false }
        currentLevelIndex += 1
        tapAccumulator = 0
        return true
    }
     
    func reset() {
        currentLevelIndex = 0
        tapAccumulator    = 0
    }
}
