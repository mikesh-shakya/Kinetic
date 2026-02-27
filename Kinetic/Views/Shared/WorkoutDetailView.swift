//
//  WorkoutDetailView.swift
//  Kinetic
//
//  Created by Mikesh on 22/02/26.
//


import SwiftUI
import MapKit

struct WorkoutDetailView: View {
    let workout: Workout
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header with back button
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Theme.primary)
                            .padding(12)
                            .background(Theme.card)
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    // Source badge
                    Text(workout.source)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(sourceColor)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(sourceColor.opacity(0.15))
                        .cornerRadius(8)
                }
                .padding(.top, 20)
                
                // Workout type and date
                VStack(alignment: .leading, spacing: 8) {
                    Text(workout.type)
                        .font(.system(size: 36, weight: .heavy))
                    
                    HStack(spacing: 12) {
                        Label(formattedDate, systemImage: "calendar")
                        Label(formattedTime, systemImage: "clock")
                    }
                    .font(.system(size: 15))
                    .foregroundColor(Theme.subtext)
                }
                
                // Main stats grid
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    DetailStatCard(
                        icon: "flame.fill",
                        value: "\(workout.calories)",
                        label: "Calories",
                        color: Theme.caloriesColor
                    )
                    
                    DetailStatCard(
                        icon: "clock.fill",
                        value: formatDuration(workout.duration),
                        label: "Duration",
                        color: Theme.durationColor
                    )
                    
                    if let distance = workout.distance {
                        let settings = UserSettings.shared
                        
                        DetailStatCard(
                            icon: "location.fill",
                            value: settings.formatDistance(distance),
                            label: "Distance (\(settings.distanceUnit))",
                            color: Theme.distanceColor
                        )
                        
                        DetailStatCard(
                            icon: "speedometer",
                            value: settings.convertPace(distance: distance, duration: workout.duration),
                            label: "Avg Pace",
                            color: Theme.primary
                        )
                    }
                    
                    if let elevation = workout.elevation {
                        DetailStatCard(
                            icon: "arrow.up.right",
                            value: String(format: "%.0f", elevation),
                            label: "Elevation (m)",
                            color: Theme.elevationColor
                        )
                    }
                    
                    if let heartRate = workout.heartRate {
                        DetailStatCard(
                            icon: "heart.fill",
                            value: "\(heartRate)",
                            label: "Avg HR (bpm)",
                            color: Theme.heartRateColor
                        )
                    }
                }
                
                
                // Additional info section
                VStack(alignment: .leading, spacing: 16) {
                    Text("Details")
                        .font(.system(size: 20, weight: .bold))
                    
                    DetailRow(label: "Workout ID", value: workout.id.uuidString.prefix(8).uppercased())
                    DetailRow(label: "Start Time", value: formattedFullDateTime)
                    DetailRow(label: "End Time", value: formattedEndTime)
                    
                    if workout.distance != nil {
                        DetailRow(label: "Total Steps", value: "~\(estimatedSteps)")
                    }
                }
                .padding(20)
                .background(Theme.card)
                .cornerRadius(16)
                
                // Delete button
                Button(action: {
                    // We'll implement delete later
                }) {
                    HStack {
                        Image(systemName: "trash")
                        Text("Delete Workout")
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.red.opacity(0.3), lineWidth: 1)
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .background(Theme.bg)
        .navigationBarHidden(true)
    }
    
    // MARK: - Computed Properties
    
    var sourceColor: Color {
        Theme.sourceColor(for: workout.source)
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d, yyyy"
        return formatter.string(from: workout.date)
    }
    
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: workout.date)
    }
    
    var formattedFullDateTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy • h:mm a"
        return formatter.string(from: workout.date)
    }
    
    var formattedEndTime: String {
        let endDate = workout.date.addingTimeInterval(TimeInterval(workout.duration * 60))
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: endDate)
    }
    
    var estimatedSteps: Int {
        guard let distance = workout.distance else { return 0 }
        return Int(distance * 1312) // ~1312 steps per km average
    }
    
    func formatDuration(_ minutes: Int) -> String {
        let hours = minutes / 60
        let mins = minutes % 60
        if hours > 0 {
            return "\(hours)h \(mins)m"
        } else {
            return "\(mins)m"
        }
    }
    
    func formatPace(distance: Double, duration: Int) -> String {
        guard distance > 0 else { return "—" }
        let paceMinPerKm = Double(duration) / distance
        let mins = Int(paceMinPerKm)
        let secs = Int((paceMinPerKm - Double(mins)) * 60)
        return String(format: "%d:%02d/km", mins, secs)
    }
}

// MARK: - Supporting Views

struct DetailStatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 56, height: 56)
                
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
            }
            
            VStack(spacing: 4) {
                Text(value)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                Text(label)
                    .font(.system(size: 13))
                    .foregroundColor(Theme.subtext)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Theme.card)
        .cornerRadius(16)
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 15))
                .foregroundColor(Theme.subtext)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.white)
        }
    }
}

// MARK: - Preview
#Preview {
    WorkoutDetailView(
        workout: Workout(
            source: "Apple Health",
            type: "Running",
            date: Date(),
            duration: 45,
            calories: 520,
            distance: 8.5,
            elevation: 120,
            heartRate: 145
        )
    )
    .preferredColorScheme(.dark)
}
