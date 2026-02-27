//
//  WeeklyGoal.swift
//  Kinetic
//
//  Created by Mikesh on 23/02/26.
//

import Foundation

struct WeeklyGoal: Codable, Equatable {
    var calorieGoal: Int
    var workoutGoal: Int
    var distanceGoal: Double
    
    static let `default` = WeeklyGoal(
        calorieGoal: 2000,
        workoutGoal: 5,
        distanceGoal: 20.0
    )
}

class GoalManager {
    static let shared = GoalManager()
    
    private let goalsKey = "weekly_goals"
    
    var currentGoals: WeeklyGoal {
        get {
            guard let data = UserDefaults.standard.data(forKey: goalsKey),
                  let goals = try? JSONDecoder().decode(WeeklyGoal.self, from: data) else {
                return .default
            }
            return goals
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(data, forKey: goalsKey)
            }
        }
    }
    
    private let celebrationKey = "weekly_goal_celebrations"

    private var currentWeek: String {
        let calendar = Calendar.current
        let date = Date()
        let year = calendar.component(.yearForWeekOfYear, from: date)
        let week = calendar.component(.weekOfYear, from: date)
        return "\(year)-\(week)"
    }

    private var celebrations: [String: Set<String>] {
        get {
            guard let data = UserDefaults.standard.data(forKey: celebrationKey),
                  let dict = try? JSONDecoder().decode([String: Set<String>].self, from: data) else {
                return [:]
            }
            return dict
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(data, forKey: celebrationKey)
            }
        }
    }

    func hasBeenCelebrated(_ goalType: String) -> Bool {
        celebrations[currentWeek]?.contains(goalType) ?? false
    }
    
    func markAsCelebrated(_ goalType: String) {
        var weekCelebrations = celebrations[currentWeek] ?? Set<String>()
        weekCelebrations.insert(goalType)
        celebrations[currentWeek] = weekCelebrations
    }
    
    func resetCelebrations() {
        celebrations[currentWeek] = []
    }
    
    private init() {}
}

