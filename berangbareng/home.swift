//
//  home.swift
//  berangbareng
//
//  Created by Fransiscus Bronzedior Driandonny Noryon on 24/03/26.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var router: AppRouter
    
    @State private var glowOpacity: Double = 0.4
    @State private var buttonScale: CGFloat = 1.0
    @State private var buttonGlow: Double = 0.6
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var isTransitioning: Bool = false

    var body: some View {
        ZStack {
            Theme.Color.background.ignoresSafeArea()
            ParchmentTexture().ignoresSafeArea().allowsHitTesting(false)
            
            ForEach(0..<5, id: \.self) { i in
                BubbleView(delay: Double(i) * 0.7, offsetX: [-30, 20, -10, 40, -25][i])
            }
            
            VStack(spacing: 0) {
                Spacer()
                
                VStack(spacing: 8) {
                    Text("Berang")
                        .font(Theme.Font.title(54))
                        .foregroundStyle(Theme.Color.navy)
                        .tracking(8)
                        .shadow(color: Theme.Color.amber.opacity(0.3), radius: 8, y: 4)
                        .opacity(titleOpacity)
                    
                    Text("Bareng")
                        .font(Theme.Font.title(54))
                        .foregroundStyle(Theme.Color.navy)
                        .tracking(8)
                        .shadow(color: Theme.Color.amber.opacity(0.3), radius: 8, y: 4)
                        .opacity(titleOpacity)
                }
                
                Spacer().frame(height: 44)
                
                ZStack {
                    Ellipse()
                        .fill(
                            RadialGradient(colors: [Theme.Color.amber.opacity(glowOpacity * 0.45), .clear],
                                           center: .center,
                                           startRadius: 50,
                                           endRadius: 160)
                        )
                        .frame(width: 280, height: 340)
                    
                    Image(.home)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 360, height: 420)
                        .clipShape(RoundedRectangle(cornerRadius: 70))
                }
                
                Spacer().frame(height: 52)
                
                Button {
                    guard !isTransitioning else { return }
                    isTransitioning = true
                    withAnimation(.easeIn(duration: 0.18)) { glowOpacity = 1.0 }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        router.goToGame()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(Theme.Color.amber)
                            .frame(width: Theme.Layout.playButtonSize,
                                   height: Theme.Layout.playButtonSize)
                            .shadow(
                                color: Theme.Color.amber.opacity(buttonGlow),
                                radius: 20, y: 6
                            )
                        Image(systemName: "play.fill")
                            .font(.system(size: 26, weight: .black))
                            .foregroundColor(.white)
                            .offset(x: 2)
                    }
                }
                .scaleEffect(buttonScale)
                .animation(
                    .easeInOut(duration: 1.4).repeatForever(autoreverses: true),
                    value: buttonScale
                )
                
                Spacer().frame(height: 16)
                
                Text("TAP ▶ TO PLAY")
                                    .font(Theme.Font.label(11))
                                    .foregroundColor(Theme.Color.navy.opacity(0.35))
                                    .tracking(3)
                                    .opacity(subtitleOpacity)
                 
                                Spacer()
            }
            .padding(.horizontal, Theme.Layout.screenPadding)
        }
        .onAppear {
            startAnimations()
            AudioManager.shared.play(.home)
        }
    }
    
    private func startAnimations() {
        withAnimation(
            .easeInOut(duration: Theme.Animation.glowPulsePeriod)
            .repeatForever(autoreverses: true)
        ) { glowOpacity = 0.78}
        
        buttonScale = 1.05
        withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
            buttonGlow = 1.0
        }
        
        withAnimation(.easeOut(duration: 0.8).delay(0.2)) { titleOpacity = 1 }
        withAnimation(.easeOut(duration: 0.8).delay(0.55)) {
            subtitleOpacity = 1 }
    }
}

struct ParchmentTexture: View {
    var body: some View {
        Canvas { ctx, size in
            let step: CGFloat = 18
            var x: CGFloat = 0
            
            while x < size.width {
                var y: CGFloat = 0
                while y < size.height {
                    let opacity = Double.random(in: 0.012...0.04)
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: x, y: y, width: 1.5, height: 1.5)),
                        with: .color(Color(hex: "#1C2D4F").opacity(opacity))
                    )
                    y += step
                }
                x += step
            }
        }
    }
}

struct BubbleView: View {
    let delay: Double
    let offsetX: CGFloat
    
    @State private var yOffset: CGFloat = 0
    @State private var opacity: Double = 0
    private let size: CGFloat = CGFloat.random(in: 6...13)
    
    var body: some View {
        Circle()
            .fill(Theme.Color.amber.opacity(0.22))
            .frame(width: size, height: size)
            .overlay(Circle().stroke(Theme.Color.amber.opacity(0.38), lineWidth: 0.8))
            .offset(x: offsetX, y: yOffset)
            .opacity(opacity)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: Double.random(in: 3.0...4.8))
                    .repeatForever(autoreverses: false)
                    .delay(delay)
                ) {
                    yOffset = -280
                    opacity = 0
                }
                withAnimation(.easeIn(duration: 0.4).delay(delay)) {
                    opacity = 0.55
                }
            }
    }
}
