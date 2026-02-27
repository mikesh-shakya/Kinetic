//
//  OnboardingView.swift
//  Kinetic
//
//  Created by Mikesh on 21/02/26.
//

import SwiftUI
import SwiftData

struct OnboardingView: View {
    let onComplete: () -> Void
    @State private var currentPage = 0
    @State private var selectedWorkoutGoal = 5
    @State private var selectedCalorieGoal = 2000
    @State private var selectedDistanceGoal = 20.0
    @State private var showingHealthKitConnect = false
    
    @Environment(\.modelContext) var modelContext
    @StateObject private var healthKitService = HealthKitService()
    
    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            
            TabView(selection: $currentPage) {
                // Screen 1: Welcome / Storytelling
                WelcomeScreen()
                    .tag(0)
                
                // Screen 2: Goal Setting
                GoalSettingScreen(
                    workoutGoal: $selectedWorkoutGoal,
                    calorieGoal: $selectedCalorieGoal,
                    distanceGoal: $selectedDistanceGoal
                )
                .tag(1)
                
                // Screen 3: Connect & Go
                ConnectScreen(
                    healthKitService: healthKitService,
                    modelContext: modelContext,
                    onComplete: completeOnboarding
                )
                .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            
            // Skip button
            VStack {
                HStack {
                    Spacer()
                    Button(action: completeOnboarding) {
                        Text("Skip")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Theme.subtext)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 50)
                }
                Spacer()
            }
        }
    }
    
    private func completeOnboarding() {
        // Save goals
        GoalManager.shared.currentGoals = WeeklyGoal(
            calorieGoal: selectedCalorieGoal,
            workoutGoal: selectedWorkoutGoal,
            distanceGoal: selectedDistanceGoal
        )
        
        // Complete onboarding
        onComplete()
    }
}

// MARK: - Screen 1: Welcome

struct WelcomeScreen: View {
    @State private var animateRings = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Animated rings
            ZStack {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .trim(from: 0, to: animateRings ? 0.75 : 0)
                        .stroke(
                            ringColor(for: index),
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )
                        .frame(width: CGFloat(120 - (index * 30)))
                        .rotationEffect(.degrees(-90))
                        .animation(
                            .easeInOut(duration: 1.5)
                            .delay(Double(index) * 0.2),
                            value: animateRings
                        )
                }
            }
            .frame(height: 120)
            
            VStack(spacing: 16) {
                Text("Track All Your Workouts")
                    .font(.system(size: 32, weight: .heavy))
                    .multilineTextAlignment(.center)
                
                Text("In One Place")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(Theme.primary)
                    .multilineTextAlignment(.center)
            }
            
            VStack(spacing: 8) {
                Text("Apple Health • Strava • More")
                    .font(.system(size: 17))
                    .foregroundColor(Theme.subtext)
            }
            
            Spacer()
            
//            // Swipe indicator
//            VStack(spacing: 8) {
//                Image(systemName: "chevron.up")
//                    .font(.system(size: 14))
//                    .foregroundColor(Theme.subtext.opacity(0.5))
//                Text("Swipe to continue")
//                    .font(.system(size: 13))
//                    .foregroundColor(Theme.subtext.opacity(0.5))
//            }
//            .padding(.bottom, 40)
        }
        .padding(.horizontal, 32)
        .onAppear {
            animateRings = true
        }
    }
    
    private func ringColor(for index: Int) -> Color {
        switch index {
        case 0: return Theme.primary
        case 1: return .green
        case 2: return .blue
        default: return .white
        }
    }
}

// MARK: - Screen 2: Goal Setting

struct GoalSettingScreen: View {
    @Binding var workoutGoal: Int
    @Binding var calorieGoal: Int
    @Binding var distanceGoal: Double
    
    private let workoutOptions = [3, 5, 7]
    private let calorieOptions = [1500, 2000, 2500, 3000]
    private let distanceOptions = [10.0, 20.0, 30.0, 50.0]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                VStack(spacing: 8) {
                    Text("Set Your Weekly Goals")
                        .font(.system(size: 28, weight: .bold))
                    
                    Text("You can change these anytime")
                        .font(.system(size: 15))
                        .foregroundColor(Theme.subtext)
                }
                .padding(.top, 60)
                
                // Workouts Goal
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "figure.run")
                            .foregroundColor(Theme.primary)
                        Text("WORKOUTS")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Theme.subtext)
                    }
                    
                    HStack(spacing: 12) {
                        ForEach(workoutOptions, id: \.self) { option in
                            GoalOptionButton(
                                value: "\(option)",
                                isSelected: workoutGoal == option,
                                label: option == 5 ? "⭐" : nil
                            ) {
                                let generator = UIImpactFeedbackGenerator(style: .light)
                                generator.impactOccurred()
                                workoutGoal = option
                            }
                        }
                    }
                }
                
                // Calories Goal
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "flame.fill")
                            .foregroundColor(.orange)
                        Text("CALORIES")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Theme.subtext)
                    }
                    
                    HStack(spacing: 12) {
                        ForEach(calorieOptions, id: \.self) { option in
                            GoalOptionButton(
                                value: "\(option)",
                                isSelected: calorieGoal == option,
                                label: option == 2000 ? "⭐" : nil
                            ) {
                                let generator = UIImpactFeedbackGenerator(style: .light)
                                generator.impactOccurred()
                                calorieGoal = option
                            }
                        }
                    }
                }
                
                // Distance Goal
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "location.fill")
                            .foregroundColor(.green)
                        Text("DISTANCE (KM)")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Theme.subtext)
                    }
                    
                    HStack(spacing: 12) {
                        ForEach(distanceOptions, id: \.self) { option in
                            GoalOptionButton(
                                value: "\(Int(option))",
                                isSelected: distanceGoal == option,
                                label: option == 20 ? "⭐" : nil
                            ) {
                                let generator = UIImpactFeedbackGenerator(style: .light)
                                generator.impactOccurred()
                                distanceGoal = option
                            }
                        }
                    }
                }
                
                Spacer()
            }
            .padding(.horizontal, 32)
        }
    }
}

struct GoalOptionButton: View {
    let value: String
    let isSelected: Bool
    let label: String?
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                if let label = label {
                    Text(label)
                        .font(.system(size: 16))
                }
                Text(value)
                    .font(.system(size: 16, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isSelected ? Theme.primary : Theme.card)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isSelected ? Theme.primary : Color.white.opacity(0.1),
                        lineWidth: isSelected ? 2 : 1
                    )
            )
        }
        .foregroundColor(.white)
    }
}

// MARK: - Screen 3: Connect

struct ConnectScreen: View {
    @ObservedObject var healthKitService: HealthKitService
    let modelContext: ModelContext
    let onComplete: () -> Void
    
    @State private var isConnecting = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            VStack(spacing: 16) {
                Text("Connect Your First Source")
                    .font(.system(size: 28, weight: .bold))
                    .multilineTextAlignment(.center)
                
                Text("Sync your workouts automatically")
                    .font(.system(size: 17))
                    .foregroundColor(Theme.subtext)
            }
            
            // Apple Health Card
            Button(action: connectAppleHealth) {
                HStack(spacing: 16) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 32))
                        .foregroundColor(Theme.appleHealthColor)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Apple Health")
                            .font(.system(size: 18, weight: .semibold))
                        Text("Sync workouts & activity")
                            .font(.system(size: 14))
                            .foregroundColor(Theme.subtext)
                    }
                    
                    Spacer()
                    
                    if isConnecting {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Image(systemName: "arrow.right")
                            .foregroundColor(Theme.primary)
                    }
                }
                .padding(20)
                .background(Theme.card)
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Theme.appleHealthColor.opacity(0.3), lineWidth: 1)
                )
            }
            .disabled(isConnecting)
            
            // Coming soon
            VStack(alignment: .leading, spacing: 8) {
                Text("More sources coming soon:")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.subtext)
                
                HStack(spacing: 16) {
                    ComingSoonBadge(name: "Strava", color: Theme.stravaColor)
                    ComingSoonBadge(name: "Cult.fit", color: Theme.cultFitColor)
                    ComingSoonBadge(name: "Garmin", color: .blue)
                }
            }
            
            Spacer()
            
            // Get Started button
            Button(action: onComplete) {
                Text("Get Started")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.primary)
                    .cornerRadius(12)
            }
            
            Button(action: onComplete) {
                Text("I'll do this later")
                    .font(.system(size: 15))
                    .foregroundColor(Theme.subtext)
            }
            .padding(.bottom, 40)
        }
        .padding(.horizontal, 32)
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private func connectAppleHealth() {
        isConnecting = true
        
        Task {
            do {
                try await healthKitService.requestAuthorization()
                
                // Sync workouts
                let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
                try await healthKitService.fetchWorkouts(since: thirtyDaysAgo, context: modelContext)
                try await healthKitService.fetchDailyActivities(since: thirtyDaysAgo, context: modelContext)
                
                await MainActor.run {
                    isConnecting = false
                    // Auto-advance after successful sync
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        onComplete()
                    }
                }
            } catch {
                await MainActor.run {
                    isConnecting = false
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }
}

struct ComingSoonBadge: View {
    let name: String
    let color: Color
    
    var body: some View {
        Text(name)
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(color.opacity(0.1))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(color.opacity(0.3), lineWidth: 1)
            )
    }
}

#Preview {
    OnboardingView(onComplete: {})
        .modelContainer(for: Workout.self, inMemory: true)
}
