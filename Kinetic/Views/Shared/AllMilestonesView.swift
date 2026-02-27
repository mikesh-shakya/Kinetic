//
//  AllMilestonesView.swift
//  Kinetic
//
//  Created by Mikesh on 25/02/26.
//

import SwiftUI

struct AllMilestonesView: View {
    @Environment(\.dismiss) private var dismiss
    let workouts: [Workout]
    
    private var milestonesByCategory: [(category: MilestoneCategory, milestones: [Milestone])] {
        let all = MilestoneManager.shared.allMilestones
        let unlocked = Set(MilestoneManager.shared.unlockedMilestones.map { $0.id })
        
        // Update unlock status
        let updated = all.map { milestone -> Milestone in
            var m = milestone
            m.isUnlocked = unlocked.contains(m.id)
            if let unlockedMilestone = MilestoneManager.shared.unlockedMilestones.first(where: { $0.id == m.id }) {
                m.unlockedDate = unlockedMilestone.unlockedDate
            }
            return m
        }
        
        // Group by category
        let grouped = Dictionary(grouping: updated, by: { $0.category })
        
        return MilestoneCategory.allCases.compactMap { category in
            guard let milestones = grouped[category] else { return nil }
            return (category, milestones.sorted { $0.threshold < $1.threshold })
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.bg.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 32) {
                        ForEach(milestonesByCategory, id: \.category) { item in
                            VStack(alignment: .leading, spacing: 16) {
                                // Category header with progress
                                HStack {
                                    Text(categoryTitle(item.category))
                                        .font(.system(size: 20, weight: .bold))
                                    
                                    Spacer()
                                    
                                    let unlockedCount = item.milestones.filter { $0.isUnlocked }.count
                                    Text("\(unlockedCount)/\(item.milestones.count)")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(Theme.primary)
                                }
                                
                                // Progress bar
                                let progress = Double(item.milestones.filter { $0.isUnlocked }.count) / Double(item.milestones.count)
                                GeometryReader { geometry in
                                    ZStack(alignment: .leading) {
                                        Rectangle()
                                            .fill(Theme.primary.opacity(0.2))
                                            .frame(height: 6)
                                            .cornerRadius(3)
                                        
                                        Rectangle()
                                            .fill(Theme.primary)
                                            .frame(width: geometry.size.width * progress, height: 6)
                                            .cornerRadius(3)
                                    }
                                }
                                .frame(height: 6)
                                
                                // Milestone cards
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(item.milestones) { milestone in
                                            MilestoneCard(
                                                milestone: milestone,
                                                progress: MilestoneManager.shared.progress(for: milestone, workouts: workouts)
                                            )
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("All Milestones")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Theme.primary)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private func categoryTitle(_ category: MilestoneCategory) -> String {
        switch category {
        case .workouts: return "💪 Workouts"
        case .distance: return "🏃 Distance"
        case .calories: return "🔥 Calories"
        case .duration: return "⏱️ Duration"
        case .streak: return "⚡ Streaks"
        }
    }
}
