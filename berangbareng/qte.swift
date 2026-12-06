//
//  qte.swift
//  berangbareng
//
//  Created by Fransiscus Bronzedior Driandonny Noryon on 24/03/26.
//

import SpriteKit
import SwiftUI
import Combine

protocol GameSceneDelegate: AnyObject {
    @MainActor func sceneDidRegisterHit()
    @MainActor func sceneDidCompleteFinalLevel()
    @MainActor func sceneDidAdvanceToLevel(_ level: Level)
}

private enum QTE {
    static let circleRadius:  CGFloat     = 36
    static let ringMaxRadius: CGFloat     = 64
    static let spawnPadding:  CGFloat     = 90
    static let perfectThreshold: Double   = 0.45
}

final class GameScene: SKScene {
    var gameDelegate: GameSceneDelegate?
    var levelProgress:     LevelProgress?
//    var isPausedForNarration: Bool = true

    private var activeCircles:    [QTECircle]    = []
    private var spawnTimer:       TimeInterval   = 0
    private var isAdvancing:      Bool           = false
    private var beaverAssetNode:  SKSpriteNode?
    private var currentSpawnInterval: TimeInterval {
        let idx = levelProgress?.currentLevelIndex ?? 0
        return Level.all[safe: idx]?.spawnInterval ?? 1.4
    }

    private var currentRingDuration: TimeInterval {
            let idx = levelProgress?.currentLevelIndex ?? 0
            return Level.all[safe: idx]?.ringDuration ?? 1.2
        }
    
    private var currentLifetime: TimeInterval {
        currentRingDuration
    }
    
    override func didMove(to view: SKView) {
        scaleMode      = .resizeFill
        backgroundColor = UIColor(Color(hex: "#F9EAB0"))

        buildScene()
        loadAsset(for: Level.all[0])
        Task { @MainActor in AudioManager.shared.play(.forLevel(0)) }
    }

    private func buildScene() {
        let node = SKSpriteNode()
        node.size      = CGSize(width: 400, height: 400)
        node.position  = CGPoint(x: frame.midX, y: frame.midY + 60)
        node.zPosition = 1
        beaverAssetNode = node
        addChild(node)
    }

    func loadAsset(for level: Level) {
        guard let node = beaverAssetNode else { return }

        let texture: SKTexture

        if UIImage(named: level.assetName) != nil {
            texture = SKTexture(imageNamed: level.assetName)
        } else {
            texture = SKTexture(imageNamed: level.assetName)
        }

        let fadeOut = SKAction.fadeOut(withDuration: 0.18)
        let swap    = SKAction.run { node.texture = texture }
        let fadeIn  = SKAction.fadeIn(withDuration: 0.22)
        node.run(.sequence([fadeOut, swap, fadeIn]))
    }

    override func update(_ currentTime: TimeInterval) {
        guard !isAdvancing else { return }
    
        spawnTimer += 1.0 / 60.0
        if spawnTimer >= currentSpawnInterval {
            spawnTimer = 0
            spawnQTECircle()
        }
        
        for circle in activeCircles where circle.age >= currentLifetime {
            expireCircle(circle)
        }
        activeCircles.forEach { $0.age += 1.0 / 60.0 }
    }

    private func spawnQTECircle() {
        let topPad:    CGFloat = frame.height * 0.52
        let bottomPad: CGFloat = QTE.spawnPadding + 80
        let x = CGFloat.random(in: QTE.spawnPadding...(frame.width - QTE.spawnPadding))
        let y = CGFloat.random(in: bottomPad...(frame.height - topPad))

        let circle = QTECircle(position: CGPoint(x: x, y: y))
        activeCircles.append(circle)
        addChild(circle.node)

        circle.node.setScale(0)
        circle.node.run(.sequence([
            .scale(to: 1.0, duration: 0.14),
            .wait(forDuration: currentLifetime - 0.25),
            .fadeOut(withDuration: 0.2),
            .removeFromParent(),
        ]))
        circle.startTimingRing(duration: currentRingDuration)
    }

    private func expireCircle(_ circle: QTECircle) {
        activeCircles.removeAll { $0 === circle }
        HapticManager.shared.playMiss()
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !isAdvancing, let touch = touches.first else { return }
        let loc = touch.location(in: self)

        guard let hit = activeCircles
            .filter({ $0.age < currentLifetime })
            .min(by: { $0.position.distance(to: loc) < $1.position.distance(to: loc) }),
              hit.position.distance(to: loc) < QTE.circleRadius * 1.7
        else { return }
        
        let quality: TapQuality = (hit.age / currentLifetime >= QTE.perfectThreshold)
                   ? .perfect
                   : .imperfect

        activeCircles.removeAll { $0 === hit }
        hit.node.removeFromParent()
        playHitBurst(at: hit.position, quality: quality)
        
        if quality == .perfect {
                HapticManager.shared.playHit()
            } else {
                HapticManager.shared.playMiss()
            }

        Task { @MainActor [weak self] in
            guard let self else { return }
            let levelComplete = self.levelProgress?.registerTap(quality: quality) ?? false
            self.gameDelegate?.sceneDidRegisterHit()
        
            if levelComplete && !self.isAdvancing {
                self.isAdvancing = true
                await self.handleLevelComplete()
            }
        }
    }

    private func playHitBurst(at position: CGPoint, quality: TapQuality) {
        let ringColor = quality == .perfect
            ? UIColor(Color(hex: "#FFD060"))
            : UIColor(Color(hex: "#E8A020")).withAlphaComponent(0.55)
     
        let ring = SKShapeNode(circleOfRadius: QTE.circleRadius)
        ring.position    = position
        ring.strokeColor = ringColor
        ring.lineWidth   = quality == .perfect ? 3 : 2
        ring.zPosition   = 20
        addChild(ring)
        ring.run(.sequence([
            .group([
                .scale(to: 2.6, duration: 0.32),
                .fadeOut(withDuration: 0.32),
            ]),
            .removeFromParent(),
        ]))
     
        for i in 0..<8 {
            let dot = SKShapeNode(circleOfRadius: 4)
            dot.position    = position
            dot.fillColor   = quality == .perfect
                    ? UIColor(Color(hex: "#7EC8A4"))
                    : UIColor(Color(hex: "#B8A890"))
            dot.strokeColor = .clear
            dot.zPosition   = 19
            addChild(dot)
            let angle = CGFloat(i) / 8 * .pi * 2
            let dist:  CGFloat = 52
            dot.run(.sequence([
                .group([
                    .move(to: CGPoint(x: position.x + cos(angle) * dist,
                                      y: position.y + sin(angle) * dist),
                            duration: 0.38),
                    .fadeOut(withDuration: 0.38),
                ]),
                .removeFromParent(),
            ]))
        }
    }

    private func handleLevelComplete() async {
        for circle in activeCircles { circle.node.removeFromParent() }
        activeCircles.removeAll()
        spawnTimer = 0
     
        await Task.sleep(seconds: 0.5)
     
        let hasMore = await MainActor.run {
            levelProgress?.advanceLevel() ?? false
        }
    
        if hasMore {
            let nextIdx = await MainActor.run { levelProgress?.currentLevelIndex ?? 0 }
            let nextLevel = Level.all[nextIdx]
            loadAsset(for: nextLevel)
            await MainActor.run {
//                self.isPaused = true
                AudioManager.shared.play(.forLevel(nextIdx))
                gameDelegate?.sceneDidAdvanceToLevel(nextLevel)
            }
            isAdvancing = false
        } else {
            flashScreen()
            await Task.sleep(seconds: 0.9)
            await MainActor.run { gameDelegate?.sceneDidCompleteFinalLevel() }
        }
    }

    private func flashScreen() {
        let flash = SKSpriteNode(
            color: UIColor(Color(hex: "#E8A020")).withAlphaComponent(0),
            size: frame.size
        )
        flash.position  = CGPoint(x: frame.midX, y: frame.midY)
        flash.zPosition = 50
        addChild(flash)
        flash.run(.sequence([
            .fadeAlpha(to: 0.45, duration: 0.15),
            .fadeAlpha(to: 0,    duration: 0.55),
            .removeFromParent(),
        ]))
    }
}

final class QTECircle {
    let node:     SKNode
    let position: CGPoint
    var age:      TimeInterval = 0
 
    private let timingRing: SKShapeNode
 
    init(position: CGPoint) {
        self.position = position
 
        node = SKNode()
        node.position  = position
        node.zPosition = 5
 
        let fill = SKShapeNode(circleOfRadius: QTE.circleRadius)
        fill.fillColor   = UIColor(Color(hex: "#E8A020")).withAlphaComponent(0.2)
        fill.strokeColor = UIColor(Color(hex: "#1C2D4F"))
        fill.lineWidth   = 2.5
        node.addChild(fill)
 
        let inner = SKShapeNode(circleOfRadius: QTE.circleRadius * 0.62)
        inner.fillColor   = .clear
        inner.strokeColor = UIColor(Color(hex: "#1C2D4F")).withAlphaComponent(0.35)
        inner.lineWidth   = 1.0
        node.addChild(inner)
 
        timingRing = SKShapeNode(circleOfRadius: QTE.ringMaxRadius)
        timingRing.fillColor   = .clear
        timingRing.strokeColor = UIColor(Color(hex: "#E8A020"))
        timingRing.lineWidth   = 2.5
        node.addChild(timingRing)
    }
 
    func startTimingRing(duration: TimeInterval) {
        let targetScale = QTE.circleRadius / QTE.ringMaxRadius
        timingRing.run(.scale(to: targetScale, duration: duration))
    }
}

extension CGPoint {
    func distance(to other: CGPoint) -> CGFloat {
        sqrt(pow(x - other.x, 2) + pow(y - other.y, 2))
    }
}
 
extension Task where Success == Never, Failure == Never {
    static func sleep(seconds: Double) async {
        try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
    }
}
 
private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
