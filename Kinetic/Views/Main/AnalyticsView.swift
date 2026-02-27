//
//  AnalyticsView.swift
//  Kinetic
//
//  Created by Mikesh on 21/02/26.
//

import SwiftUI
import SwiftData

struct AnalyticsView: View {
    let workouts: [Workout]
    @State private var showAllWorkouts = false
    
    @State private var selectedPeriod: StatsPeriod = .week
    @State private var showAllMilestones = false
    
    private var statsData: StatsData {
        StatsData(workouts: workouts, period: selectedPeriod)
    }
    
    // Recent milestones (last 5 unlocked)
    private var recentMilestones: [Milestone] {
        MilestoneManager.shared.recentMilestones()
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                HStack {
                    Text("Analytics")
                        .font(.system(size: 32, weight: .heavy))
                    Spacer()
                }
                .padding(.top, 20)
                
                // Milestones Section
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("🏆 Milestones")
                            .font(.system(size: 20, weight: .bold))
                        
                        Spacer()
                        
                        Button(action: {
                            showAllMilestones = true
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
                    
                    if recentMilestones.isEmpty {
                        // Empty state
                        VStack(spacing: 12) {
                            Text("🎯")
                                .font(.system(size: 40))
                            
                            Text("Complete workouts to unlock achievements!")
                                .font(.system(size: 15))
                                .foregroundColor(Theme.subtext)
                                .multilineTextAlignment(.center)
                            
                            if let nextMilestone = MilestoneManager.shared.allMilestones.first {
                                let progress = MilestoneManager.shared.progress(for: nextMilestone, workouts: workouts)
                                
                                VStack(spacing: 4) {
                                    Text("Next: \(nextMilestone.icon) \(nextMilestone.title)")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(Theme.primary)
                                    
                                    Text("\(progress.current)/\(progress.goal)")
                                        .font(.system(size: 12))
                                        .foregroundColor(Theme.subtext)
                                }
                                .padding(.top, 8)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 32)
                        .background(Theme.card)
                        .cornerRadius(16)
                    } else {
                        // Milestone carousel
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(recentMilestones) { milestone in
                                    MilestoneCard(
                                        milestone: milestone,
                                        progress: nil
                                    )
                                    .onTapGesture {
                                        showAllMilestones = true
                                    }
                                }
                            }
                        }
                    }
                }
                
                // Divider
                Rectangle()
                    .fill(Color.white.opacity(0.1))
                    .frame(height: 1)
                    .padding(.vertical, 8)
                
                // Period Picker
                PeriodPicker(selectedPeriod: $selectedPeriod)
                
                // Overview Stats
                VStack(alignment: .leading, spacing: 12) {
                    Text("Overview")
                        .font(.system(size: 17, weight: .semibold))
                    
                    HStack(spacing: 20) {
                        HStack(spacing: 6) {
                            Text("\(statsData.workoutCount)")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(Theme.primary)
                            Text("workouts")
                                .font(.system(size: 13))
                                .foregroundColor(Theme.subtext)
                        }
                        
                        Text("•")
                            .foregroundColor(Theme.subtext)
                        
                        HStack(spacing: 6) {
                            Text("\(statsData.totalCalories)")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.orange)
                            Text("cal")
                                .font(.system(size: 13))
                                .foregroundColor(Theme.subtext)
                        }
                    }
                    
                    HStack(spacing: 20) {
                        HStack(spacing: 6) {
                            Text(String(format: "%.1f", statsData.totalDistance))
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.green)
                            Text("km")
                                .font(.system(size: 13))
                                .foregroundColor(Theme.subtext)
                        }
                        
                        Text("•")
                            .foregroundColor(Theme.subtext)
                        
                        HStack(spacing: 6) {
                            Text(statsData.formattedDuration)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.blue)
                            Text("duration")
                                .font(.system(size: 13))
                                .foregroundColor(Theme.subtext)
                        }
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.card)
                .cornerRadius(16)
                
                // Progress Chart (Placeholder)
                VStack(alignment: .leading, spacing: 12) {
                    Text("Progress")
                        .font(.system(size: 17, weight: .semibold))
                    
                    // Your existing weekly progress chart can go here
                    WeeklyProgressChart(workouts: workouts, period: selectedPeriod)
                }
                
                // Activity Breakdown
                if !statsData.activityBreakdown.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                                Text("Activity Breakdown")
                                    .font(.system(size: 17, weight: .semibold))
                                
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
                        
                        VStack(spacing: 12) {
                            ForEach(statsData.activityBreakdown, id: \.type) { activity in
                                HStack {
                                    Text(activity.type)
                                        .font(.system(size: 15))
                                    
                                    Spacer()
                                    
                                    Text("\(activity.count)")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(Theme.primary)
                                    
                                    Text("(\(Int(activity.percentage * 100))%)")
                                        .font(.system(size: 13))
                                        .foregroundColor(Theme.subtext)
                                }
                                
                                // Progress bar
                                GeometryReader { geometry in
                                    ZStack(alignment: .leading) {
                                        Rectangle()
                                            .fill(Theme.primary.opacity(0.2))
                                            .frame(height: 6)
                                            .cornerRadius(3)
                                        
                                        Rectangle()
                                            .fill(Theme.primary)
                                            .frame(width: geometry.size.width * activity.percentage, height: 6)
                                            .cornerRadius(3)
                                    }
                                }
                                .frame(height: 6)
                            }
                        }
                        .padding(16)
                        .background(Theme.card)
                        .cornerRadius(16)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 80)
        }
        .background(Theme.bg)
        .sheet(isPresented: $showAllMilestones) {
            AllMilestonesView(workouts: workouts)
        }
        .sheet(isPresented: $showAllWorkouts) {
            WorkoutHistoryView(workouts: workouts)
        }
        .onAppear {
            // Check for new milestones
            let _ = MilestoneManager.shared.checkMilestones(workouts: workouts)
        }
    }
}

// MARK: - Weekly Progress Chart (Existing)

struct WeeklyProgressChart: View {
    let workouts: [Workout]
    let period: StatsPeriod
    
    // Your existing weekly chart logic
    private var weeklyCalories: [Int] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        return (0..<7).map { daysAgo in
            let targetDate = calendar.date(byAdding: .day, value: -daysAgo, to: today)!
            return workouts.filter {
                !$0.isActivity && calendar.isDate($0.date, inSameDayAs: targetDate)
            }.reduce(0) { $0 + $1.calories }
        }.reversed()
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .bottom, spacing: 12) {
                ForEach(Array(weeklyCalories.enumerated()), id: \.offset) { index, calories in
                    let maxCalories = weeklyCalories.max() ?? 1
                    let height = calories > 0 ? CGFloat(calories) * 160.0 / CGFloat(maxCalories) : 30
                    let isToday = index == 6
                    
                    BarView(
                        height: height,
                        day: ["M", "T", "W", "T", "F", "S", "S"][index],
                        active: isToday
                    )
                }
            }
            .frame(height: 180)
        }
        .padding(20)
        .background(Theme.card)
        .cornerRadius(16)
    }
}
