//
//  MilestoneCard.swift
//  Kinetic
//
//  Created by Mikesh on 25/02/26.
//

import SwiftUI

struct MilestoneCard: View {
    let milestone: Milestone
    let progress: (current: Int, goal: Int)?
    
    private var isLocked: Bool {
        !milestone.isUnlocked
    }
    
    private var progressPercentage: Double {
        guard let progress = progress else { return 0 }
        return min(Double(progress.current) / Double(progress.goal), 1.0)
    }
    
    var body: some View {
        VStack(spacing: 12) {
            // Icon with tier color background
            ZStack {
                Circle()
                    .fill(
                        isLocked ?
                        Color.gray.opacity(0.2) :
                        milestone.tier.color.opacity(0.2)
                    )
                    .frame(width: 60, height: 60)
                
                if isLocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.gray)
                } else {
                    Text(milestone.icon)
                        .font(.system(size: 32))
                }
            }
            
            // Title
            Text(milestone.title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(isLocked ? Theme.subtext : .white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            
            // Progress or unlock date
            if isLocked, let progress = progress {
                VStack(spacing: 4) {
                    Text("\(progress.current)/\(progress.goal)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.subtext)
                    
                    // Progress bar
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(height: 4)
                                .cornerRadius(2)
                            
                            Rectangle()
                                .fill(Theme.primary)
                                .frame(width: geometry.size.width * progressPercentage, height: 4)
                                .cornerRadius(2)
                        }
                    }
                    .frame(height: 4)
                }
            } else if let date = milestone.unlockedDate {
                Text(timeAgo(from: date))
                    .font(.system(size: 11))
                    .foregroundColor(Theme.subtext)
            }
        }
        .frame(width: 120)
        .padding(.vertical, 16)
        .padding(.horizontal, 12)
        .background(Theme.card)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    isLocked ?
                    Color.white.opacity(0.05) :
                    milestone.tier.color.opacity(0.3),
                    lineWidth: 1
                )
        )
        .opacity(isLocked ? 0.7 : 1.0)
    }
    
    private func timeAgo(from date: Date) -> String {
        let components = Calendar.current.dateComponents([.day, .hour], from: date, to: Date())
        
        if let days = components.day, days > 0 {
            return days == 1 ? "Yesterday" : "\(days) days ago"
        } else if let hours = components.hour, hours > 0 {
            return hours == 1 ? "1 hour ago" : "\(hours) hours ago"
        } else {
            return "Just now"
        }
    }
}

#Preview {
    HStack(spacing: 16) {
        // Unlocked
        MilestoneCard(
            milestone: Milestone(
                id: "test1",
                title: "Century Club",
                description: "Complete 100 workouts",
                category: .workouts,
                threshold: 100,
                icon: "🔥",
                tier: .gold
            ),
            progress: nil
        )
        
        // Locked with progress
        MilestoneCard(
            milestone: Milestone(
                id: "test2",
                title: "Elite Athlete",
                description: "Complete 500 workouts",
                category: .workouts,
                threshold: 500,
                icon: "⚡",
                tier: .platinum
            ),
            progress: (current: 427, goal: 500)
        )
    }
    .padding()
    .background(Theme.bg)
    .preferredColorScheme(.dark)
}
