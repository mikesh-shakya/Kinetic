//
//  WeeklyData.swift
//  Kinetic
//
//  Created by Mikesh on 25/02/26.
//

import Foundation

/// Encapsulates all weekly workout data calculations
struct WeeklyData {
    let workouts: [Workout]
    private let calendar = Calendar.current
    
    // Week start (Monday)
    private var weekStart: Date {
        calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) ?? Date()
    }
    
    // This week's workouts
    var thisWeekWorkouts: [Workout] {
        workouts.filter { workout in
            workout.date >= weekStart && !workout.isActivity
        }
    }
    
    // This week's activities
    var thisWeekActivities : [Workout] {
        workouts.filter { workout in
            workout.date >= weekStart && workout.isActivity
        }
    }
    
    // Computed properties
    var workoutCount: Int {
        thisWeekWorkouts.count
    }
    
    var totalCalories: Int {
        thisWeekWorkouts.reduce(0) { $0 + $1.calories } + thisWeekActivities.reduce(0) {$0 + $1.calories}
    }
    
    var totalDistance: Double {
        thisWeekWorkouts.compactMap { $0.distance }.reduce(0, +) +  thisWeekActivities.compactMap { $0.distance }.reduce(0, +)
    }
    
    var totalDuration: Int {
        thisWeekWorkouts.reduce(0) { $0 + $1.duration }
    }
    
    // Week workout days (7 booleans for M-S)
    var workoutDays: [Bool] {
        (0..<7).map { dayOffset in
            guard let date = calendar.date(byAdding: .day, value: dayOffset, to: weekStart) else {
                return false
            }
            return workouts.contains { workout in
                !workout.isActivity && calendar.isDate(workout.date, inSameDayAs: date)
            }
        }
    }
    
    // Convenience: How many days this week had workouts
    var activeDaysCount: Int {
        workoutDays.filter { $0 }.count
    }
}
