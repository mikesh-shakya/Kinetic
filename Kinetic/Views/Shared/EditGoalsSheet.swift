//
//  EditGoalsSheet.swift
//  Kinetic
//
//  Created by Mikesh on 23/02/26.
//

import SwiftUI

struct EditGoalsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var goals: WeeklyGoal
    
    @State private var workoutGoal: Double
    @State private var calorieGoal: Double
    @State private var distanceGoal: Double
    
    init(goals: Binding<WeeklyGoal>) {
        self._goals = goals
        self._workoutGoal = State(initialValue: Double(goals.wrappedValue.workoutGoal))
        self._calorieGoal = State(initialValue: Double(goals.wrappedValue.calorieGoal))
        self._distanceGoal = State(initialValue: goals.wrappedValue.distanceGoal)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.bg.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 32) {
                        // Workouts Goal
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Image(systemName: "figure.run")
                                    .foregroundColor(Theme.primary)
                                    .font(.system(size: 24))
                                
                                Text("Weekly Workouts")
                                    .font(.system(size: 20, weight: .bold))
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("\(Int(workoutGoal))")
                                        .font(.system(size: 48, weight: .heavy))
                                        .foregroundColor(Theme.primary)
                                    
                                    Text("workouts")
                                        .font(.system(size: 17))
                                        .foregroundColor(Theme.subtext)
                                        .padding(.top, 16)
                                }
                                
                                Slider(value: $workoutGoal, in: 1...14, step: 1)
                                    .tint(Theme.primary)
                                
                                HStack {
                                    Text("1")
                                        .font(.system(size: 12))
                                        .foregroundColor(Theme.subtext)
                                    Spacer()
                                    Text("14")
                                        .font(.system(size: 12))
                                        .foregroundColor(Theme.subtext)
                                }
                            }
                            .padding(20)
                            .background(Theme.card)
                            .cornerRadius(16)
                        }
                        
                        // Calories Goal
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Image(systemName: "flame.fill")
                                    .foregroundColor(.orange)
                                    .font(.system(size: 24))
                                
                                Text("Weekly Calories")
                                    .font(.system(size: 20, weight: .bold))
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("\(Int(calorieGoal))")
                                        .font(.system(size: 48, weight: .heavy))
                                        .foregroundColor(.orange)
                                    
                                    Text("calories")
                                        .font(.system(size: 17))
                                        .foregroundColor(Theme.subtext)
                                        .padding(.top, 16)
                                }
                                
                                Slider(value: $calorieGoal, in: 500...10000, step: 100)
                                    .tint(.orange)
                                
                                HStack {
                                    Text("500")
                                        .font(.system(size: 12))
                                        .foregroundColor(Theme.subtext)
                                    Spacer()
                                    Text("10,000")
                                        .font(.system(size: 12))
                                        .foregroundColor(Theme.subtext)
                                }
                            }
                            .padding(20)
                            .background(Theme.card)
                            .cornerRadius(16)
                        }
                        
                        // Distance Goal
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Image(systemName: "location.fill")
                                    .foregroundColor(.green)
                                    .font(.system(size: 24))
                                
                                Text("Weekly Distance")
                                    .font(.system(size: 20, weight: .bold))
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(String(format: "%.1f", distanceGoal))
                                        .font(.system(size: 48, weight: .heavy))
                                        .foregroundColor(.green)
                                    
                                    Text("km")
                                        .font(.system(size: 17))
                                        .foregroundColor(Theme.subtext)
                                        .padding(.top, 16)
                                }
                                
                                Slider(value: $distanceGoal, in: 5...100, step: 5)
                                    .tint(.green)
                                
                                HStack {
                                    Text("5 km")
                                        .font(.system(size: 12))
                                        .foregroundColor(Theme.subtext)
                                    Spacer()
                                    Text("100 km")
                                        .font(.system(size: 12))
                                        .foregroundColor(Theme.subtext)
                                }
                            }
                            .padding(20)
                            .background(Theme.card)
                            .cornerRadius(16)
                        }
                        
                        // Quick Presets
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Quick Presets")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(Theme.subtext)
                            
                            HStack(spacing: 12) {
                                PresetButton(title: "Beginner", workouts: 3, calories: 1500, distance: 10) {
                                    workoutGoal = 3
                                    calorieGoal = 1500
                                    distanceGoal = 10
                                }
                                
                                PresetButton(title: "Moderate", workouts: 5, calories: 2500, distance: 25) {
                                    workoutGoal = 5
                                    calorieGoal = 2500
                                    distanceGoal = 25
                                }
                                
                                PresetButton(title: "Advanced", workouts: 7, calories: 4000, distance: 50) {
                                    workoutGoal = 7
                                    calorieGoal = 4000
                                    distanceGoal = 50
                                }
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Edit Goals")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(Theme.subtext)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveGoals()
                    }
                    .foregroundColor(Theme.primary)
                    .fontWeight(.semibold)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private func saveGoals() {
        goals.workoutGoal = Int(workoutGoal)
        goals.calorieGoal = Int(calorieGoal)
        goals.distanceGoal = distanceGoal
        
        GoalManager.shared.currentGoals = goals
        dismiss()
    }
}

struct PresetButton: View {
    let title: String
    let workouts: Int
    let calories: Int
    let distance: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                
                Text("\(workouts)w • \(calories)c")
                    .font(.system(size: 10))
                    .foregroundColor(Theme.subtext)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Theme.card)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
        .foregroundColor(.white)
    }
}

#Preview {
    @Previewable @State var goals = WeeklyGoal.default
    EditGoalsSheet(goals: $goals)
}
