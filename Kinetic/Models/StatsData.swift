//
//  StatsData.swift
//  Kinetic
//
//  Created by Mikesh on 25/02/26.
//


//
//  StatsData.swift
//  Kinetic
//
//  Created by Mikesh on 25/02/26.
//

import Foundation

/// Encapsulates stats for a given period
struct StatsData {
    let workouts: [Workout]
    let period: StatsPeriod
    
    private let calendar = Calendar.current
    
    // Date range for the period
    private var dateRange: (start: Date, end: Date) {
        let now = Date()
        let start: Date
        
        switch period {
        case .week:
            start = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)) ?? now
        case .month:
            start = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? now
        case .allTime:
            start = .distantPast
        }
        
        return (start, now)
    }
    
    // Filtered workouts for this period
    private var periodWorkouts: [Workout] {
        let range = dateRange
        return workouts.filter { workout in
            !workout.isActivity && workout.date >= range.start && workout.date <= range.end
        }
    }
    
    // Computed stats
    var workoutCount: Int {
        periodWorkouts.count
    }
    
    var totalCalories: Int {
        periodWorkouts.reduce(0) { $0 + $1.calories }
    }
    
    var totalDistance: Double {
        periodWorkouts.compactMap { $0.distance }.reduce(0, +)
    }
    
    var totalDuration: Int {
        periodWorkouts.reduce(0) { $0 + $1.duration }
    }
    
    var formattedDuration: String {
        let hours = totalDuration / 60
        let minutes = totalDuration % 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    // Activity breakdown (workout types)
    var activityBreakdown: [(type: String, count: Int, percentage: Double)] {
        let grouped = Dictionary(grouping: periodWorkouts, by: { $0.type })
        let total = periodWorkouts.count
        
        guard total > 0 else { return [] }
        
        return grouped.map { (type, workouts) in
            let count = workouts.count
            let percentage = Double(count) / Double(total)
            return (type, count, percentage)
        }
        .sorted { $0.count > $1.count }
    }
    
    // Top activity
    var topActivity: String {
        activityBreakdown.first?.type ?? "None"
    }
}