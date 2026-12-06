//
//  ContentView.swift
//  berangbareng
//
//  Created by Fransiscus Bronzedior Driandonny Noryon on 24/03/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var router = AppRouter()
    
    var body: some View {
        ZStack {
            switch router.screen {
            case .home:
                HomeView()
                    .transition(.opacity)
                    .environmentObject(router)

            case .game:
                GameView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing),
                        removal: .opacity
                    ))
                    .environmentObject(router)
                
            case .cutscene:
                CutsceneView()
                    .transition(.opacity)
                    .environmentObject(router)
            }
        }
        .statusBarHidden(true)
    }
}

//#Preview {
//    ContentView()
//}
