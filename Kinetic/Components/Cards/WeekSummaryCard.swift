//
//  WeekSummaryCard.swift
//  Kinetic
//
//  Created by Mikesh on 25/02/26.
//

import SwiftUI

struct WeekSummaryCard: View {
    let weeklyData: WeeklyData
    
    private let dayLabels = ["M", "T", "W", "T", "F", "S", "S"]
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Week at a Glance")
                    .font(.system(size: 17, weight: .semibold))
                Spacer()
            }
            
            // Day dots
            HStack(spacing: 12) {
                ForEach(0..<7, id: \.self) { index in
                    VStack(spacing: 6) {
                        Text(dayLabels[index])
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Theme.subtext)
                        
                        Circle()
                            .fill(weeklyData.workoutDays[index] ? Theme.primary : Theme.subtext.opacity(0.3))
                            .frame(width: 8, height: 8)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            
            // Summary stats
            HStack(spacing: 20) {
                HStack(spacing: 6) {
                    Text("\(weeklyData.workoutCount)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Theme.primary)
                    Text("workouts")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.subtext)
                }
                
                Text("•")
                    .foregroundColor(Theme.subtext)
                
                HStack(spacing: 6) {
                    Text("\(weeklyData.totalCalories)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.orange)
                    Text("calories")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.subtext)
                }
            }
        }
        .padding(20)
        .background(Theme.card)
        .cornerRadius(16)
    }
}
