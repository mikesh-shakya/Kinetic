//
//  ConfettiView.swift
//  Kinetic
//
//  Created by Mikesh on 23/02/26.
//

import SwiftUI

struct ConfettiView: View {
    @Binding var isActive: Bool
    
    @State private var confettiPieces: [ConfettiPiece] = []
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(confettiPieces) { piece in
                    ConfettiShape(color: piece.color)
                        .frame(width: piece.size, height: piece.size)
                        .position(
                            x: piece.x,
                            y: piece.y
                        )
                        .rotationEffect(.degrees(piece.rotation))
                        .opacity(piece.opacity)
                }
            }
            .allowsHitTesting(false)
            .onChange(of: isActive) { oldValue, newValue in
                if newValue {
                    startConfetti(in: geometry.size)
                } else {
                    confettiPieces.removeAll()
                }
            }
        }
    }
    
    private func startConfetti(in size: CGSize) {
        confettiPieces.removeAll()
        
        // Create 50 confetti pieces
        for _ in 0..<50 {
            let piece = ConfettiPiece(
                x: CGFloat.random(in: 0...size.width),
                y: -20,
                size: CGFloat.random(in: 8...16),
                color: [Color.red, Color.blue, Color.green, Color.yellow, Color.orange, Color.purple, Theme.primary].randomElement()!,
                rotation: Double.random(in: 0...360),
                opacity: 1.0
            )
            confettiPieces.append(piece)
        }
        
        // Animate confetti falling
        withAnimation(.easeOut(duration: 3.0)) {
            for i in confettiPieces.indices {
                confettiPieces[i].y = size.height + 20
                confettiPieces[i].x += CGFloat.random(in: -100...100)
                confettiPieces[i].rotation += Double.random(in: 360...720)
                confettiPieces[i].opacity = 0
            }
        }
    }
}

struct ConfettiPiece: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var color: Color
    var rotation: Double
    var opacity: Double
}

struct ConfettiShape: View {
    let color: Color
    
    var body: some View {
        Rectangle()
            .fill(color)
            .cornerRadius(2)
    }
}

#Preview {
    @Previewable @State var isActive = true
    
    ZStack {
        Color.black.ignoresSafeArea()
        
        VStack {
            Text("🎉 Goal Completed!")
                .font(.largeTitle)
                .fontWeight(.bold)
        }
        
        ConfettiView(isActive: $isActive)
    }
}
