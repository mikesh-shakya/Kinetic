//
//  LaunchScreenView.swift
//  Kinetic
//
//  Created by Mikesh on 21/02/26.
//

import SwiftUI

struct LaunchScreenView: View {
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            
            VStack(spacing: 24) {
                // App Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 32)
                        .fill(LinearGradient(
                            colors: [Theme.primary, Color(red: 0.8, green: 0.09, blue: 0.27)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 120, height: 120)
                        .shadow(color: Theme.primary.opacity(0.4), radius: 24, y: 16)
                    
                    Text("K")
                        .font(.system(size: 64, weight: .heavy))
                        .foregroundColor(.white)
                }
                .scaleEffect(scale)
                .opacity(opacity)
                
                // App Name (Optional - can remove for minimal look)
                VStack(spacing: 4) {
                    Text("Kinetic")
                        .font(.system(size: 28, weight: .bold))
                        .opacity(opacity)
                    
                    Text("Energy in Motion")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.subtext)
                        .opacity(opacity)
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}
