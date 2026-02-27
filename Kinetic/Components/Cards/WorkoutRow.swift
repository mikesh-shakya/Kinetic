//
//  WorkoutRow.swift
//  Kinetic
//
//  Created by Mikesh on 21/02/26.
//
import SwiftUI

struct WorkoutRow: View {
    let workout: Workout 
    @State private var showDetail = false
    
    var body: some View {
        Button(action: {
            showDetail = true
        }) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(workout.type)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                    
                    HStack(spacing: 6) {
                        Text(workout.source)
                            .foregroundColor(sourceColor)
                            .fontWeight(.semibold)
                        Text("•")
                            .foregroundColor(Theme.subtext)
                        Text(distanceText)
                            .foregroundColor(Theme.subtext)
                    }
                    .font(.system(size: 13))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(workout.calories)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Theme.primary)
                    Text("cal")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.subtext)
                }
            }
            .padding(16)
            .background(Theme.card)
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showDetail) {
            WorkoutDetailView(workout: workout)
        }
    }
    
    var sourceColor: Color {
        Theme.sourceColor(for: workout.source)
    }
    
    var distanceText: String {
        if let distance = workout.distance {
            return String(format: "%.1f km", distance)
        } else {
            return "\(workout.duration) min"
        }
    }
}
