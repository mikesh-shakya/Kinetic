//
//  TodayCard.swift
//  Kinetic
//
//  Created by Mikesh on 25/02/26.
//

import SwiftUI

struct TodayCard: View {
    let workouts: [Workout]
    let calorieGoal: Int
    let stepGoal: Int
    let workoutGoal: Int
    
    private var todayWorkouts: [Workout] {
        let calendar = Calendar.current
        return workouts.filter { calendar.isDateInToday($0.date) }
    }
    
    private var calories: Int {
        todayWorkouts.reduce(0) { $0 + $1.calories }
    }
    
    private var steps: Int {
        let todayActivity = todayWorkouts.first { $0.isActivity }
        if let activity = todayActivity, let distance = activity.distance {
            return Int(distance / 0.000762)
        }
        return 0
    }
    
    private var workoutsCount : Int {
        todayWorkouts.filter { !$0.isActivity }.count
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Today")
                    .font(.system(size: 20, weight: .bold))
                Spacer()
                Text(Date().formatted(date: .abbreviated, time: .omitted))
                    .font(.system(size: 13))
                    .foregroundColor(Theme.subtext)
            }
            
            HStack(spacing: 20) {
                TodayRing(
                    value: calories,
                    goal: calorieGoal,
                    color: .orange,
                    icon: "flame.fill",
                    label: "cal"
                )
                
                TodayRing(
                    value: steps,
                    goal: stepGoal,
                    color: .blue,
                    icon: "figure.walk",
                    label: "steps"
                )
                
                TodayRing(
                    value: workoutsCount,
                    goal: workoutGoal,
                    color: Theme.primary,
                    icon: "figure.run",
                    label: "workouts"
                )
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Theme.card, Theme.card.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Theme.primary.opacity(0.2), lineWidth: 1)
        )
    }
}

struct TodayRing: View {
    let value: Int
    let goal: Int
    let color: Color
    let icon: String
    let label: String
    
    private var progress: Double {
        guard goal > 0 else { return 0 }
        return min(Double(value) / Double(goal), 1.0)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                // Background ring
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 6)
                    .frame(width: 60, height: 60)
                
                // Progress ring
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        color,
                        style: StrokeStyle(lineWidth: 6, lineCap: .round)
                    )
                    .frame(width: 60, height: 60)
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(response: 0.6), value: progress)
                
                // Icon
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
            }
            
            VStack(spacing: 2) {
                Text("\(value)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                
                Text(label)
                    .font(.system(size: 10))
                    .foregroundColor(Theme.subtext)
            }
        }
        .frame(maxWidth: .infinity)
    }
}
