//
//  cutscene.swift
//  berangbareng
//
//  Created by Fransiscus Bronzedior Driandonny Noryon on 28/03/26.
//
 
import SwiftUI
 
private let cutsceneAssets: [String] = [
    "scene-1",
    "scene-2",
    "scene-3",
    "scene-4",
    "scene-5",
    "scene-6",
    "scene-7",
]
 
private let cutsceneQuote   = "\"Ahoy, Captain! Cohort 9 ready to set sail.\""
private let cutsceneCaption = "— Apple Developer Academy @BINUS"
 
struct CutsceneView: View {
    @EnvironmentObject var router: AppRouter
 
    @State private var currentIndex:  Int     = 0
    @State private var imageOpacity:  Double  = 0
 
    @State private var blinkProgress: CGFloat = 0
 
    @State private var flashOpacity:  Double  = 0

    @State private var frameOpacity:  Double  = 0
    @State private var frameScale:    CGFloat = 0.93

    @State private var quoteOpacity:  Double  = 0
    @State private var buttonOpacity: Double  = 0

    @State private var isTransitioning: Bool  = false
 
    private var isLastAsset: Bool { currentIndex == cutsceneAssets.count - 1 }
    private var isCropped:   Bool { currentIndex >= 1 && currentIndex <= 5 }
 
    var body: some View {
        ZStack {
 
            Theme.Color.background.ignoresSafeArea()
            ParchmentTexture().ignoresSafeArea().allowsHitTesting(false)
 
            if isLastAsset {
                PhotoFrameView(imageName: cutsceneAssets[currentIndex])
                    .scaleEffect(frameScale)
                    .opacity(frameOpacity)
                    .padding(.horizontal, 36)
                    .offset(y: -70)
 
            } else if isCropped {
                CroppedAssetView(imageName: cutsceneAssets[currentIndex])
                    .opacity(imageOpacity)
 
            } else {
                FullAssetView(imageName: cutsceneAssets[currentIndex])
                    .opacity(imageOpacity)
            }
 
            GeometryReader { geo in
                let lidHeight = geo.size.height / 2 * blinkProgress
                VStack(spacing: 0) {
                    Rectangle()
                        .fill(Color.black)
                        .frame(height: max(0, lidHeight))
                    Spacer()
                    Rectangle()
                        .fill(Color.black)
                        .frame(height: max(0, lidHeight))
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
 
            Color.white
                .opacity(flashOpacity)
                .ignoresSafeArea()
                .allowsHitTesting(false)
 
            if isLastAsset {
                VStack(spacing: 0) {
                    Spacer()
 
                    VStack(spacing: 10) {
                        Text(cutsceneQuote)
                            .font(Theme.Font.heading(20))
                            .foregroundColor(Theme.Color.navy)
                            .multilineTextAlignment(.center)
                            .italic()
                            .padding(.horizontal, 40)
 
                        Text(cutsceneCaption)
                            .font(Theme.Font.label(13))
                            .foregroundColor(Theme.Color.navy.opacity(0.45))
                            .tracking(2)
                    }
                    .opacity(quoteOpacity)
 
                    Spacer().frame(height: 32)
 
                    Button {
                        AudioManager.shared.stop(fadeDuration: 0.6)
                        router.restart()
                    } label: {
                        Text("Continue")
                            .font(Theme.Font.heading(17))
                            .foregroundColor(.white)
                            .padding(.horizontal, 44)
                            .padding(.vertical, 15)
                            .background(
                                Capsule()
                                    .fill(Theme.Color.amber)
                                    .shadow(
                                        color: Theme.Color.amber.opacity(0.45),
                                        radius: 14, y: 6
                                    )
                            )
                    }
                    .opacity(buttonOpacity)
 
                    Spacer().frame(height: 52)
                }
            }
        }
        .onAppear {
            startSequence()
            AudioManager.shared.play(.cutscene, fadeDuration: 1.5)
        }
    }
 
    private func startSequence() {
        withAnimation(.easeIn(duration: 0.55)) { imageOpacity = 1 }
        scheduleNextAdvance(holdDuration: 2.2)
    }
 
    private func scheduleNextAdvance(holdDuration: TimeInterval) {
        guard !isLastAsset else { return }
 
        DispatchQueue.main.asyncAfter(deadline: .now() + holdDuration) {
            let next = self.currentIndex + 1
            let isFlashTransition = (next == cutsceneAssets.count - 1)
 
            if isFlashTransition {
                performFlashbang(to: next)
            } else {
                performBlink(to: next)
            }
        }
    }
 
    private func performBlink(to index: Int) {
        guard !isTransitioning else { return }
        isTransitioning = true
 
        let closeTime: TimeInterval = 0.09
        let openTime:  TimeInterval = 0.17
 
        withAnimation(.easeIn(duration: closeTime)) { blinkProgress = 1 }
 
        DispatchQueue.main.asyncAfter(deadline: .now() + closeTime) {
            imageOpacity  = 0
            currentIndex  = index
 
            withAnimation(.easeOut(duration: openTime)) { blinkProgress = 0 }
 
            withAnimation(.easeOut(duration: openTime + 0.06)) { imageOpacity = 1 }
 
            isTransitioning = false
 
            scheduleNextAdvance(holdDuration: 2.0)
        }
    }
 
    private func performFlashbang(to index: Int) {
        guard !isTransitioning else { return }
        isTransitioning = true
 
        let bloomRise: TimeInterval = 0.32
        let peakHold:  TimeInterval = 0.20
        let bloomFall: TimeInterval = 0.60
 
        withAnimation(.easeIn(duration: bloomRise)) { flashOpacity = 0.95 }
 
        DispatchQueue.main.asyncAfter(deadline: .now() + bloomRise + peakHold) {
            imageOpacity = 0
            currentIndex = index
 
            withAnimation(.easeOut(duration: bloomFall)) { flashOpacity = 0 }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                withAnimation(.spring(response: 0.62, dampingFraction: 0.76)) {
                    frameOpacity = 1
                    frameScale   = 1
                }
                isTransitioning = false
 
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
                    withAnimation(.easeInOut(duration: 0.75)) { quoteOpacity = 1 }
                }
 
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.9) {
                    withAnimation(.easeInOut(duration: 0.6)) { buttonOpacity = 1 }
                }
            }
        }
    }
}
 
private struct FullAssetView: View {
    let imageName: String
 
    var body: some View {
        GeometryReader { geo in
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(width: geo.size.width, height: geo.size.height)
                .clipped()
        }
        .ignoresSafeArea()
    }
}
 
private struct CroppedAssetView: View {
    let imageName: String
 
    var body: some View {
        GeometryReader { geo in
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(width: geo.size.width, height: geo.size.height)
                .clipped()
        }
        .ignoresSafeArea()
    }
}
 
private struct PhotoFrameView: View {
    let imageName: String
 
    var body: some View {
        VStack(spacing: 0) {
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 400)
                .offset(y: 45)
                .clipped()
 
            Rectangle()
                .fill(Color.white)
                .frame(height: 48)
        }
        .background(Color.white)
        .padding(9)
        .background(
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(hex: "#EDE0C8"))
        )
        .padding(3)
        .background(
            RoundedRectangle(cornerRadius: 5)
                .fill(Color.white.opacity(0.55))
        )
        .cornerRadius(3)
        .shadow(color: Theme.Color.navy.opacity(0.18), radius: 30, x: 0, y: 14)
        .shadow(color: Theme.Color.navy.opacity(0.10), radius: 8,  x: 0, y: 4)
        .rotationEffect(.degrees(-1.8))
    }
}
