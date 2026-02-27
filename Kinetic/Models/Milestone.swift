//
//  Milestone.swift
//  Kinetic
//
//  Created by Mikesh on 25/02/26.
//

import Foundation
import SwiftUI

struct Milestone: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let category: MilestoneCategory
    let threshold: Int
    let icon: String
    let tier: MilestoneTier
    var isUnlocked: Bool
    var unlockedDate: Date?
    
    init(
        id: String,
        title: String,
        description: String,
        category: MilestoneCategory,
        threshold: Int,
        icon: String,
        tier: MilestoneTier
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.category = category
        self.threshold = threshold
        self.icon = icon
        self.tier = tier
        self.isUnlocked = false
        self.unlockedDate = nil
    }
}

// MARK: - Enums

enum MilestoneCategory: String, Codable, CaseIterable {
    case workouts
    case distance
    case calories
    case duration
    case streak
}

enum MilestoneTier: String, Codable {
    case bronze
    case silver
    case gold
    case platinum
    case diamond
    
    var color: Color {
        switch self {
        case .bronze: return Color(red: 0.8, green: 0.5, blue: 0.2)
        case .silver: return Color(red: 0.75, green: 0.75, blue: 0.75)
        case .gold: return Color(red: 1.0, green: 0.84, blue: 0.0)
        case .platinum: return Color(red: 0.9, green: 0.95, blue: 1.0)
        case .diamond: return Color(red: 0.7, green: 0.9, blue: 1.0)
        }
    }
}

// MARK: - Milestone Manager

class MilestoneManager {
    static let shared = MilestoneManager()
    private let milestonesKey = "unlocked_milestones"

    let allMilestones: [Milestone] = [
        
        // Workout Milestones
        Milestone(
            id: "workouts_10",
            title: "First Steps",
            description: "Complete 10 workouts",
            category: .workouts,
            threshold: 10,
            icon: "🏃",
            tier: .bronze
        ),
        Milestone(
            id: "workouts_50",
            title: "Getting Strong",
            description: "Complete 50 workouts",
            category: .workouts,
            threshold: 50,
            icon: "💪",
            tier: .silver
        ),
        Milestone(
            id: "workouts_100",
            title: "Century Club",
            description: "Complete 100 workouts",
            category: .workouts,
            threshold: 100,
            icon: "🔥",
            tier: .gold
        ),
        Milestone(
            id: "workouts_500",
            title: "Elite Athlete",
            description: "Complete 500 workouts",
            category: .workouts,
            threshold: 500,
            icon: "⚡",
            tier: .platinum
        ),
        Milestone(
            id: "workouts_1000",
            title: "Legend",
            description: "Complete 1,000 workouts",
            category: .workouts,
            threshold: 1000,
            icon: "👑",
            tier: .diamond
        ),
        
        // Distance Milestones
        Milestone(
            id: "distance_10",
            title: "First 10K",
            description: "Travel 10km total",
            category: .distance,
            threshold: 10,
            icon: "🚶",
            tier: .bronze
        ),
        Milestone(
            id: "distance_100",
            title: "Century",
            description: "Travel 100km total",
            category: .distance,
            threshold: 100,
            icon: "🏃",
            tier: .silver
        ),
        Milestone(
            id: "distance_500",
            title: "Road Warrior",
            description: "Travel 500km total",
            category: .distance,
            threshold: 500,
            icon: "🚴",
            tier: .gold
        ),
        Milestone(
            id: "distance_1000",
            title: "Ultra Runner",
            description: "Travel 1,000km total",
            category: .distance,
            threshold: 1000,
            icon: "✈️",
            tier: .platinum
        ),
        
        // Calorie Milestones
        Milestone(
            id: "calories_10k",
            title: "Calorie Crusher",
            description: "Burn 10,000 calories",
            category: .calories,
            threshold: 10_000,
            icon: "🔥",
            tier: .bronze
        ),
        Milestone(
            id: "calories_50k",
            title: "Inferno",
            description: "Burn 50,000 calories",
            category: .calories,
            threshold: 50_000,
            icon: "💥",
            tier: .silver
        ),
        Milestone(
            id: "calories_100k",
            title: "Bonfire",
            description: "Burn 100,000 calories",
            category: .calories,
            threshold: 100_000,
            icon: "🌋",
            tier: .gold
        ),
        
        // Streak Milestones
        Milestone(
            id: "streak_3",
            title: "On a Roll",
            description: "3-day workout streak",
            category: .streak,
            threshold: 3,
            icon: "🔥",
            tier: .bronze
        ),
        Milestone(
            id: "streak_7",
            title: "Week Warrior",
            description: "7-day workout streak",
            category: .streak,
            threshold: 7,
            icon: "💪",
            tier: .silver
        ),
        Milestone(
            id: "streak_30",
            title: "Unstoppable",
            description: "30-day workout streak",
            category: .streak,
            threshold: 30,
            icon: "⚡",
            tier: .gold
        ),
        
        // Duration Milestones
        Milestone(
            id: "duration_10h",
            title: "Time Invested",
            description: "Train for 10 hours total",
            category: .duration,
            threshold: 600, // minutes
            icon: "⏱️",
            tier: .bronze
        ),
        Milestone(
            id: "duration_50h",
            title: "Dedicated",
            description: "Train for 50 hours total",
            category: .duration,
            threshold: 3000,
            icon: "⏰",
            tier: .silver
        ),
        Milestone(
            id: "duration_100h",
            title: "Marathon Trainer",
            description: "Train for 100 hours total",
            category: .duration,
            threshold: 6000,
            icon: "🏅",
            tier: .gold
        )
    ]
    
    // Get unlocked milestones from UserDefaults
    var unlockedMilestones: [Milestone] {
        get {
            guard let data = UserDefaults.standard.data(forKey: milestonesKey),
                  let milestones = try? JSONDecoder().decode([Milestone].self, from: data) else {
                return []
            }
            return milestones
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(data, forKey: milestonesKey)
            }
        }
    }
    
    // Check and unlock milestones based on current stats
    func checkMilestones(workouts: [Workout]) -> [Milestone] {
        var newlyUnlocked: [Milestone] = []
        var currentUnlocked = unlockedMilestones
        
        // Calculate stats
        let totalWorkouts = workouts.filter { !$0.isActivity }.count
        let totalDistance = workouts.compactMap { $0.distance }.reduce(0, +)
        let totalCalories = workouts.reduce(0) { $0 + $1.calories }
        let totalDuration = workouts.reduce(0) { $0 + $1.duration }
        let currentStreak = calculateStreak(workouts: workouts)
        
        // Check each milestone
        for milestone in allMilestones {
            // Skip if already unlocked
            if currentUnlocked.contains(where: { $0.id == milestone.id }) {
                continue
            }
            
            // Check threshold based on category
            let isAchieved: Bool
            switch milestone.category {
            case .workouts:
                isAchieved = totalWorkouts >= milestone.threshold
            case .distance:
                isAchieved = Int(totalDistance) >= milestone.threshold
            case .calories:
                isAchieved = totalCalories >= milestone.threshold
            case .duration:
                isAchieved = totalDuration >= milestone.threshold
            case .streak:
                isAchieved = currentStreak >= milestone.threshold
            }
            
            // Unlock if achieved
            if isAchieved {
                var unlockedMilestone = milestone
                unlockedMilestone.isUnlocked = true
                unlockedMilestone.unlockedDate = Date()
                currentUnlocked.append(unlockedMilestone)
                newlyUnlocked.append(unlockedMilestone)
            }
        }
        
        // Save updated milestones
        unlockedMilestones = currentUnlocked
        
        return newlyUnlocked
    }
    
    // Get progress for a specific milestone
    func progress(for milestone: Milestone, workouts: [Workout]) -> (current: Int, goal: Int) {
        let goal = milestone.threshold
        let current: Int
        
        switch milestone.category {
        case .workouts:
            current = workouts.filter { !$0.isActivity }.count
        case .distance:
            current = Int(workouts.compactMap { $0.distance }.reduce(0, +))
        case .calories:
            current = workouts.reduce(0) { $0 + $1.calories }
        case .duration:
            current = workouts.reduce(0) { $0 + $1.duration }
        case .streak:
            current = calculateStreak(workouts: workouts)
        }
        
        return (current, goal)
    }
    
    // Calculate current workout streak
    private func calculateStreak(workouts: [Workout]) -> Int {
        let calendar = Calendar.current
        let workoutWorkouts = workouts.filter { !$0.isActivity }
        
        guard !workoutWorkouts.isEmpty else { return 0 }
        
        // Get unique workout days, sorted newest first
        let workoutDays = Set(workoutWorkouts.map { calendar.startOfDay(for: $0.date) })
            .sorted(by: >)
        
        guard let mostRecent = workoutDays.first else { return 0 }
        
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        
        // Streak must start today or yesterday
        guard mostRecent >= yesterday else { return 0 }
        
        var streak = 1
        var checkDate = mostRecent
        
        for day in workoutDays.dropFirst() {
            let expectedPrevious = calendar.date(byAdding: .day, value: -1, to: checkDate)!
            if day == expectedPrevious {
                streak += 1
                checkDate = day
            } else {
                break
            }
        }
        
        return streak
    }
    
    // Get recently unlocked milestones (last 5)
    func recentMilestones() -> [Milestone] {
        Array(unlockedMilestones
            .sorted { ($0.unlockedDate ?? .distantPast) > ($1.unlockedDate ?? .distantPast) }
            .prefix(5))
    }
    
    private init() {}
}
