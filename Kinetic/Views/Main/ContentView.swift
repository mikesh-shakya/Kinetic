//
//  ContentView.swift
//  Kinetic
//
//  Created by Mikesh on 21/02/26.
//

/*
 Main app container - simple flow without authentication.
 
 Flow:
 1. First launch → Onboarding (goal setup + optional connect)
 2. Subsequent launches → Dashboard
 
 All data stored locally in SwiftData.
 */

import SwiftUI
import SwiftData

struct ContentView: View {
    @Query(sort: \Workout.date, order: .reverse) var workouts: [Workout]
    @Environment(\.modelContext) var modelContext
    
    @State private var activeScreen: AppScreen = .dashboard
    @State private var showOnboarding = !UserDefaults.standard.bool(forKey: "hasSeenOnboarding")
    @State private var showLaunchScreen = true
    
    var body: some View {
        ZStack {
            if showOnboarding {
                OnboardingView(onComplete: {
                    UserDefaults.standard.set(true, forKey: "hasSeenOnboarding")
                    withAnimation {
                        showOnboarding = false
                    }
                })
                .transition(.opacity)
            } else {
                // Main app
                ZStack {
                    Theme.bg.ignoresSafeArea()
                    
                    VStack(spacing: 0) {
                        // Content area
                        ScrollView {
                            VStack {
                                switch activeScreen {
                                case .dashboard:
                                    DashboardView(workouts: workouts)
                                case .analytics:
                                    AnalyticsView(workouts: workouts)
                                case .calendar:
                                    CalendarView(workouts: workouts)
                                case .sources:
                                    SourcesView()
                                case .settings:
                                    SettingsView()
                                case .onboarding:
                                    EmptyView()
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 100)
                        }
                        
                        Spacer()
                    }
                    
                    // Tab bar
                    VStack {
                        Spacer()
                        CustomTabBar(activeScreen: $activeScreen)
                    }
                }
                .transition(.opacity)
            }
            
            // Launch screen overlay
            if showLaunchScreen {
                LaunchScreenView()
                    .transition(.opacity)
            }
        }
        .onAppear {
            // Hide launch screen after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.easeOut(duration: 0.3)) {
                    showLaunchScreen = false
                }
            }
        }
    }
}
