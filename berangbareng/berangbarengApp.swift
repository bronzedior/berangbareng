//
//  berangbarengApp.swift
//  berangbareng
//
//  Created by Fransiscus Bronzedior Driandonny Noryon on 24/03/26.
//

import SwiftUI
import Combine
import AVFoundation

@main
struct berangbarengApp: App {
    
    init() {
        configureAudioSession()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.light)
        }
    }
    
    private func configureAudioSession() {
            do {
                // .playback — plays through the silent switch, mixes or ducks other apps
                try AVAudioSession.sharedInstance().setCategory(
                    .playback,
                    mode: .default,
                    options: [.mixWithOthers]
                )
                try AVAudioSession.sharedInstance().setActive(true)
            } catch {
                print("[AudioSession] Failed to configure: \(error)")
            }
        }

}

enum AppScreen {
    case home
    case game
    case cutscene
}

@MainActor
final class AppRouter: ObservableObject {
    @Published var screen: AppScreen = .home
    
    func goToGame() {
        withAnimation(.easeInOut(duration: Theme.Animation.transitionDuration)) {
            screen = .game
        }
    }
    
    func goToCutscene() {
        withAnimation(.easeInOut(duration: Theme.Animation.transitionDuration)) {
            screen = .cutscene
        }
    }
    
    func restart() {
        withAnimation(.easeInOut(duration: Theme.Animation.transitionDuration)) {
            screen = .home
        }
    }
}


