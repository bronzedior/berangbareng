////
////  game.swift
////  berangbareng
////
////  Created by Fransiscus Bronzedior Driandonny Noryon on 24/03/26.
////
//
//import SwiftUI
//import SpriteKit
//import Combine
// 
//@MainActor
//final class NarrationState: ObservableObject {
//    @Published var isVisible:  Bool   = false
//    @Published var text:       String = ""
//    @Published var blurRadius: CGFloat = 0
//    @Published var cardOpacity: Double = 0
// 
//    weak var scene: GameScene?
// 
//    func show(for level: Level) {
//        text      = level.narration
//        isVisible = true
//        scene?.isPaused = true
// 
//        withAnimation(.easeInOut(duration: 0.4)) {
//            blurRadius  = 18
//            cardOpacity = 1
//        }
// 
//        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
//            withAnimation(.easeOut(duration: 0.4)) { self.cardOpacity = 0 }
//        }
// 
//        DispatchQueue.main.asyncAfter(deadline: .now() + 3.3) {
//            withAnimation(.easeInOut(duration: 0.4)) { self.blurRadius = 0 }
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
//                self.isVisible      = false
//                self.scene?.isPaused = false
//            }
//        }
//    }
//}
// 
//struct GameView: View {
//    @EnvironmentObject var router: AppRouter
// 
//    @StateObject private var progress  = LevelProgress()
//    @StateObject private var narration = NarrationState()
//    @State private var scene:          GameScene?
//    @State private var levelName:      String = Level.all[0].name
//    @State private var levelSubtitle:  String = Level.all[0].subtitle
// 
//    var body: some View {
//        ZStack(alignment: .bottom) {
// 
//            GeometryReader { geo in
//                SpriteView(scene: resolveScene(size: geo.size),
//                           options: [.allowsTransparency])
//                    .ignoresSafeArea()
//                    .background(Theme.Color.background)
//            }
//            .blur(radius: narration.blurRadius)
//            .animation(.easeInOut(duration: 0.4), value: narration.blurRadius)
// 
//            VStack(spacing: 0) {
//                topBar
//                Spacer()
//                progressSection
//            }
//            .ignoresSafeArea(edges: .top)
//            .blur(radius: narration.blurRadius)
//            .animation(.easeInOut(duration: 0.4), value: narration.blurRadius)
// 
//            if narration.isVisible {
//                NarrationCard(text: narration.text)
//                    .opacity(narration.cardOpacity)
//                    .transition(.opacity)
//            }
//        }
//        .ignoresSafeArea()
//        .onAppear {
//            narration.show(for: Level.all[0])
//        }
//        .onReceive(progress.$currentLevelIndex) { idx in
//            let level = Level.all[safe: idx] ?? Level.all[0]
//            withAnimation(.easeInOut(duration: 0.35)) {
//                levelName     = level.name
//                levelSubtitle = level.subtitle
//            }
//        }
//    }
// 
//    private var topBar: some View {
//        HStack(alignment: .center) {
//            VStack(alignment: .leading, spacing: 3) {
//                Text(levelSubtitle.uppercased())
//                    .font(Theme.Font.label(11))
//                    .foregroundColor(Theme.Color.navy.opacity(0.45))
//                    .tracking(3)
// 
//                Text(levelName)
//                    .font(Theme.Font.heading(22))
//                    .foregroundColor(Theme.Color.navy)
//            }
// 
//            Spacer()
// 
//            HStack(spacing: 7) {
//                ForEach(0..<5) { i in
//                    Circle()
//                        .fill(
//                            i < progress.currentLevelIndex  ? Theme.Color.amber :
//                            i == progress.currentLevelIndex ? Theme.Color.amber.opacity(0.55) :
//                                                              Theme.Color.ropeGrey.opacity(0.3)
//                        )
//                        .frame(width: 8, height: 8)
//                        .animation(.spring(response: 0.3), value: progress.currentLevelIndex)
//                }
//            }
//        }
//        .padding(.horizontal, 24)
//        .padding(.top, 58)
//        .padding(.bottom, 14)
//        .background(
//            Theme.Color.background.opacity(0.88)
//                .ignoresSafeArea(edges: .top)
//        )
//    }
// 
//    private var progressSection: some View {
//        VStack(spacing: 6) {
//            HStack {
//                Spacer()
//                Text("\(Int(progress.percentComplete))%")
//                    .font(Theme.Font.label(12))
//                    .foregroundColor(Theme.Color.navy.opacity(0.45))
//                    .monospacedDigit()
//            }
//            .padding(.horizontal, 24)
// 
//            ProgressBarView(
//                percent:    progress.percentComplete,
//                levelIndex: progress.currentLevelIndex
//            )
//            .padding(.horizontal, 24)
//        }
//        .padding(.bottom, 38)
//    }
//    
//    @MainActor
//    private func resolveScene(size: CGSize) -> GameScene {
//        if let s = scene { return s }
//        let s = GameScene(size: size)
//        s.levelProgress   = progress
//        s.gameDelegate    = BridgeHandler(narration: narration, router: router)
//        s.isPaused        = true
//        narration.scene   = s
//        scene             = s
//        return s
//    }
//}
// 
//private struct NarrationCard: View {
//    let text: String
// 
//    var body: some View {
//        ZStack {
//            Color.black.opacity(0.25)
//                .ignoresSafeArea()
// 
//            VStack(spacing: 0) {
//                Rectangle()
//                    .fill(Theme.Color.amber)
//                    .frame(width: 32, height: 2)
//                    .padding(.bottom, 22)
// 
//                Text(text)
//                    .font(Theme.Font.body(17))
//                    .foregroundColor(Theme.Color.navy)
//                    .multilineTextAlignment(.center)
//                    .lineSpacing(7)
//                    .fixedSize(horizontal: false, vertical: true)
// 
//                Rectangle()
//                    .fill(Theme.Color.amber)
//                    .frame(width: 32, height: 2)
//                    .padding(.top, 22)
//            }
//            .padding(.horizontal, 36)
//            .padding(.vertical, 38)
//            .background(
//                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
//                    .fill(Theme.Color.background.opacity(0.97))
//                    .shadow(color: Theme.Color.navy.opacity(0.13), radius: 36, y: 14)
//            )
//            .padding(.horizontal, 40)
//        }
//    }
//}
// 
//@MainActor
//private final class BridgeHandler: GameSceneDelegate {
//    private let narration: NarrationState
//    private let router:    AppRouter
// 
//    init(narration: NarrationState, router: AppRouter) {
//        self.narration = narration
//        self.router    = router
//    }
// 
//    func sceneDidRegisterHit() { }
// 
//    func sceneDidAdvanceToLevel(_ level: Level) {
//        narration.show(for: level)
//    }
// 
//    func sceneDidCompleteFinalLevel() {
//        router.goToCutscene()
//    }
//}
// 
//struct ProgressBarView: View {
//    let percent:    Double
//    let levelIndex: Int
// 
//    private var fraction: Double { min(percent / 100, 1) }
// 
//    var body: some View {
//        GeometryReader { geo in
//            ZStack(alignment: .leading) {
//                RoundedRectangle(cornerRadius: 4)
//                    .fill(Theme.Color.ropeGrey.opacity(0.22))
//                    .frame(height: Theme.Layout.progressBarHeight)
// 
//                RoundedRectangle(cornerRadius: 4)
//                    .fill(
//                        LinearGradient(
//                            colors: [Theme.Color.amber, Theme.Color.amber.opacity(0.65)],
//                            startPoint: .leading,
//                            endPoint:   .trailing
//                        )
//                    )
//                    .frame(
//                        width:  geo.size.width * fraction,
//                        height: Theme.Layout.progressBarHeight
//                    )
//                    .shadow(color: Theme.Color.amber.opacity(0.55), radius: 4)
//                    .animation(.spring(response: 0.38, dampingFraction: 0.72), value: fraction)
//            }
//        }
//        .frame(height: Theme.Layout.progressBarHeight)
//    }
//}
// 
//private extension Array {
//    subscript(safe index: Int) -> Element? {
//        indices.contains(index) ? self[index] : nil
//    }
//}

//
//  game.swift
//  berangbareng
//

import SwiftUI
import SpriteKit
import Combine

struct GameView: View {
    @EnvironmentObject var router: AppRouter

    @StateObject private var progress = LevelProgress()
    @State private var scene:         GameScene?
    @State private var levelName:     String = Level.all[0].name
    @State private var levelSubtitle: String = Level.all[0].subtitle

    @State private var showNarration:   Bool    = false
    @State private var narrationText:   String  = ""
    @State private var blurRadius:      CGFloat = 0
    @State private var textOpacity:     Double  = 0
    @State private var overlayOpacity:  Double  = 0
    @State private var isNarrating:     Bool    = true

    var body: some View {
        ZStack(alignment: .bottom) {

            GeometryReader { geo in
                SpriteView(scene: resolveScene(size: geo.size),
                           options: [.allowsTransparency])
                    .ignoresSafeArea()
                    .background(Theme.Color.background)
            }
            .blur(radius: blurRadius)

            VStack(spacing: 0) {
                topBar
                Spacer()
                progressSection
            }
            .ignoresSafeArea(edges: .top)
            .blur(radius: blurRadius)

            if showNarration {
                NarrationOverlay(text: narrationText)
                    .opacity(overlayOpacity)
            }
        }
        .ignoresSafeArea()
        .onReceive(progress.$currentLevelIndex) { idx in
            let level = Level.all[safe: idx] ?? Level.all[0]
            withAnimation(.easeInOut(duration: 0.35)) {
                levelName     = level.name
                levelSubtitle = level.subtitle
            }
        }
        .onAppear {
            DispatchQueue.main.async { showNarrationFor(Level.all[0]) }
        }
    }

    func showNarrationFor(_ level: Level) {
        narrationText = level.narration
        showNarration = true
        isNarrating   = true
        
        withAnimation(.easeInOut(duration: 0.5)) {
            blurRadius     = 18
            overlayOpacity = 1
        }

        withAnimation(.easeIn(duration: 0.55).delay(0.4)) {
            textOpacity = 1
        }

        withAnimation(.easeOut(duration: 0.45).delay(2.4)) {
            textOpacity = 0
        }

        withAnimation(.easeInOut(duration: 0.5).delay(3.0)) {
            blurRadius     = 0
            overlayOpacity = 0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.6) {
            showNarration = false
            isNarrating   = false
        }
    }

    private var topBar: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 3) {
                Text(levelSubtitle.uppercased())
                    .font(Theme.Font.label(11))
                    .foregroundColor(Theme.Color.navy.opacity(0.45))
                    .tracking(3)

                Text(levelName)
                    .font(Theme.Font.heading(22))
                    .foregroundColor(Theme.Color.navy)
            }

            Spacer()

            HStack(spacing: 7) {
                ForEach(0..<5) { i in
                    Circle()
                        .fill(
                            i < progress.currentLevelIndex  ? Theme.Color.amber :
                            i == progress.currentLevelIndex ? Theme.Color.amber.opacity(0.55) :
                                                              Theme.Color.ropeGrey.opacity(0.3)
                        )
                        .frame(width: 8, height: 8)
                        .animation(.spring(response: 0.3), value: progress.currentLevelIndex)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 58)
        .padding(.bottom, 14)
        .background(
            Theme.Color.background.opacity(0.88)
                .ignoresSafeArea(edges: .top)
        )
    }
    
    private var progressSection: some View {
        VStack(spacing: 6) {
            HStack {
                Spacer()
                Text("\(Int(progress.percentComplete))%")
                    .font(Theme.Font.label(12))
                    .foregroundColor(Theme.Color.navy.opacity(0.45))
                    .monospacedDigit()
            }
            .padding(.horizontal, 24)

            ProgressBarView(
                percent:    progress.percentComplete,
                levelIndex: progress.currentLevelIndex
            )
            .padding(.horizontal, 24)
        }
        .padding(.bottom, 38)
    }

    @MainActor
    private func resolveScene(size: CGSize) -> GameScene {
        if let s = scene { return s }
        let s = GameScene(size: size)
        s.levelProgress = progress
        s.gameDelegate  = BridgeHandler(router: router, onNarration: { [self] level in
            self.showNarrationFor(level)
        })
        scene = s
        return s
    }
}

struct NarrationOverlay: View {
    let text: String

    @State private var lineOpacities: [Double] = []

    private var lines: [String] { text.components(separatedBy: "\n") }

    var body: some View {
        ZStack {
            Theme.Color.navy.opacity(0.55)
                .ignoresSafeArea()

            ParchmentTexture()
                .ignoresSafeArea()
                .blendMode(.overlay)
                .opacity(0.4)
                .allowsHitTesting(false)

            VStack(spacing: 16) {
                ForEach(Array(lines.enumerated()), id: \.offset) { idx, line in
                    Text(line)
                        .font(Theme.Font.heading(22))
                        .foregroundColor(Theme.Color.background)
                        .multilineTextAlignment(.center)
                        .italic()
                        .tracking(0.8)
                        .opacity(lineOpacities[safe: idx] ?? 0)
                }
            }
            .padding(.horizontal, 44)
        }
        .onAppear { animateLines() }
    }

    private func animateLines() {
        lineOpacities = Array(repeating: 0, count: lines.count)
        for (i, _) in lines.enumerated() {
            let delay = 0.35 + Double(i) * 0.22
            withAnimation(.easeIn(duration: 0.5).delay(delay)) {
                lineOpacities[i] = 1
            }
        }
    }
}

@MainActor
private final class BridgeHandler: GameSceneDelegate {
    private var router:      AppRouter
    private let onNarration: (Level) -> Void

    init(router: AppRouter, onNarration: @escaping (Level) -> Void) {
        self.router      = router
        self.onNarration = onNarration
    }

    func sceneDidRegisterHit() { }

    func sceneDidAdvanceToLevel(_ level: Level) {
        onNarration(level)
    }

    func sceneDidCompleteFinalLevel() {
        router.goToCutscene()
    }
}

struct ProgressBarView: View {
    let percent:    Double
    let levelIndex: Int

    private var fraction: Double { min(percent / 100, 1) }

    var body: some View {
        VStack(spacing: 5) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.Color.ropeGrey.opacity(0.22))
                        .frame(height: Theme.Layout.progressBarHeight)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [Theme.Color.amber, Theme.Color.amber.opacity(0.65)],
                                startPoint: .leading,
                                endPoint:   .trailing
                            )
                        )
                        .frame(
                            width:  geo.size.width * fraction,
                            height: Theme.Layout.progressBarHeight
                        )
                        .shadow(color: Theme.Color.amber.opacity(0.55), radius: 4)
                        .animation(.spring(response: 0.38, dampingFraction: 0.72), value: fraction)
                }
            }
            .frame(height: Theme.Layout.progressBarHeight)
        }
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
