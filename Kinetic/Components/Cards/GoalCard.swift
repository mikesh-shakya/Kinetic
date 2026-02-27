//
//  GoalCard.swift
//  Kinetic
//
//  Created by Mikesh on 23/02/26.
//

import SwiftUI

struct GoalCard: View {
    let title: String
    let current: Int
    let goal: Int
    let unit: String
    let icon: String
    let color: Color
    
    private var progress: Double {
        guard goal > 0 else { return 0 }
        return min(Double(current) / Double(goal), 1.0)
    }
    
    private var percentage: Int {
        Int(progress * 100)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                ProgressRing(progress: progress, lineWidth: 8, color: color)
                    .frame(width: 80, height: 80)
                
                VStack(spacing: 2) {
                    Text("\(percentage)%")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    
                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundColor(color)
                }
            }
            .padding(12)
            
            VStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                
                Text("\(current) / \(goal) \(unit)")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.subtext)
            }
        }
        .frame(width: 140)
        .padding(.vertical, 20)
        .background(Theme.card)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}

struct ProgressRing: View {
    let progress: Double // 0.0 to 1.0
    let lineWidth: CGFloat
    let color: Color
    
    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .stroke(color.opacity(0.2), lineWidth: lineWidth)
            
            // Progress circle
            Circle()
                .trim(from: 0, to: min(progress, 1.0))
                .stroke(
                    color,
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.6), value: progress)
        }
    }
}
