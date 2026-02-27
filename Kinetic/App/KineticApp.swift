//
//  KineticApp.swift
//  Kinetic
//
//  Created by Mikesh on 21/02/26.
//

import SwiftUI
import SwiftData

@main
struct KineticApp: App {
    @State private var showLaunchScreen = true
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                
                if showLaunchScreen {
                    LaunchScreenView()
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation(.easeOut(duration: 0.5)) {
                        showLaunchScreen = false
                    }
                }
            }
        }
        .modelContainer(for: Workout.self)
    }
    init() {
           BackgroundSyncService.shared.registerBackgroundTasks()
           BackgroundSyncService.shared.scheduleBackgroundSync()
       }
}
