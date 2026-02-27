//
//  DashboardView.swift
//  Kinetic
//
//  Created by Mikesh on 21/02/26.
//

/*
 Hybrid dashboard - Today's focus + weekly overview + goals.
 
 Layout:
 1. Today Card - Current day's progress with 3 rings
 2. Weekly Goals - Progress towards weekly targets
 3. Week Summary - 7-day overview with dots
 4. Recent Activity - Last 3 workouts
 
 Celebration Logic:
 - Triggers confetti when weekly goals hit 100%
 - Once per goal per week
 */

import SwiftUI
import SwiftData

struct DashboardView: View {
    let workouts: [Workout]
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    
    @State private var showEditGoals = false
    @State private var goals = GoalManager.shared.currentGoals
    @State private var showCelebration = false
    @State private var showTodayDetail = false
    @State private var showAllWorkouts = false
    
    private var weeklyData: WeeklyData {
        WeeklyData(workouts: workouts)
    }
    
    private var recentWorkouts: [Workout] {
        Array(workouts.filter{ !$0.isActivity }.prefix(3))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            // Header
            HStack {
                Text("Dashboard")
                    .font(.system(size: 32, weight: .heavy))
                Spacer()
                Image(systemName: "waveform.path.ecg")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Theme.primary)
                    .padding(10)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
            }
            
            // Today Card
            TodayCard(
                workouts: workouts,
                calorieGoal: 600,
                stepGoal: 10000,
                workoutGoal: 2
            )
            .onTapGesture {
                showTodayDetail = true
            }
            
            // Weekly Goals Section
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Weekly Goals")
                        .font(.system(size: 20, weight: .bold))
                    
                    Spacer()
                    
                    Button(action: {
                        showEditGoals = true
                    }) {
                        Text("Edit")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Theme.primary)
                    }
                }
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        GoalCard(
                            title: "Workouts",
                            current: weeklyData.workoutCount,
                            goal: goals.workoutGoal,
                            unit: "workouts",
                            icon: "figure.run",
                            color: Theme.primary
                        )
                        
                        GoalCard(
                            title: "Calories",
                            current: weeklyData.totalCalories,
                            goal: goals.calorieGoal,
                            unit: "cal",
                            icon: "flame.fill",
                            color: .orange
                        )
                        
                        GoalCard(
                            title: "Distance",
                            current: Int(weeklyData.totalDistance),
                            goal: Int(goals.distanceGoal),
                            unit: "km",
                            icon: "location.fill",
                            color: .green
                        )
                    }
                }
            }
            
            // Week Summary
            WeekSummaryCard(weeklyData: weeklyData)
                        
            // Recent Activity
            HStack {
                Text("Recent Activity")
                    .font(.system(size: 20, weight: .bold))
                Spacer()
                Button(action: {
                    showAllWorkouts = true
                }) {
                    HStack(spacing: 4) {
                        Text("See All")
                            .font(.system(size: 13, weight: .semibold))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundColor(Theme.primary)
                }
            }
            .padding(.top, 8)
            
            if recentWorkouts.isEmpty {
                EmptyStateView()
            } else {
                VStack(spacing: 12) {
                    ForEach(recentWorkouts) { workout in
                        WorkoutRow(workout: workout)
                    }
                }
            }
        }
        .sheet(isPresented: $showEditGoals) {
            EditGoalsSheet(goals: $goals)
        }
        .sheet(isPresented: $showTodayDetail) {
            TodayDetailSheet(workouts: workouts)
        }
        .sheet(isPresented: $showAllWorkouts) {
            WorkoutHistoryView(workouts: workouts)
        }
        .overlay(
            ConfettiView(isActive: $showCelebration)
        )
        .onChange(of: goals) { oldValue, newValue in
            GoalManager.shared.currentGoals = newValue
            GoalManager.shared.resetCelebrations()
        }
        .onAppear {
            checkAllGoals()
        }
        .onChange(of: workouts.count) { oldValue, newValue in
            checkAllGoals()
        }
    }
    
    private func checkAllGoals() {
        if weeklyData.workoutCount >= goals.workoutGoal &&
           goals.workoutGoal > 0 &&
           !GoalManager.shared.hasBeenCelebrated("workouts") {
            triggerCelebration(for: "workouts")
        }
        
        if weeklyData.totalCalories >= goals.calorieGoal &&
           goals.calorieGoal > 0 &&
           !GoalManager.shared.hasBeenCelebrated("calories") {
            triggerCelebration(for: "calories")
        }
        
        if Int(weeklyData.totalDistance) >= Int(goals.distanceGoal) &&
           goals.distanceGoal > 0 &&
           !GoalManager.shared.hasBeenCelebrated("distance") {
            triggerCelebration(for: "distance")
        }
    }
    
    private func triggerCelebration(for goalType: String) {
        GoalManager.shared.markAsCelebrated(goalType)
        
        withAnimation {
            showCelebration = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            withAnimation {
                showCelebration = false
            }
        }
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}

// MARK: - Today Detail Sheet

struct TodayDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    let workouts: [Workout]
    
    private var todayWorkouts: [Workout] {
        let calendar = Calendar.current
        return workouts.filter { calendar.isDateInToday($0.date) }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.bg.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if todayWorkouts.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "figure.run.circle")
                                    .font(.system(size: 60))
                                    .foregroundColor(Theme.subtext)
                                
                                Text("No activity today yet")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundColor(Theme.subtext)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(40)
                        } else {
                            ForEach(todayWorkouts) { workout in
                                WorkoutRow(workout: workout)
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Today's Activity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Theme.primary)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "figure.run.circle")
                .font(.system(size: 60))
                .foregroundColor(Theme.subtext)
            
            Text("No Workouts Yet")
                .font(.system(size: 20, weight: .semibold))
            
            Text("Connect a source to start syncing")
                .font(.system(size: 15))
                .foregroundColor(Theme.subtext)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
        .background(Theme.card)
        .cornerRadius(16)
    }
}
