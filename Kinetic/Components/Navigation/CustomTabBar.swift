//
//  CustomTabBar.swift
//  Kinetic
//
//  Created by Mikesh on 21/02/26.
//
import SwiftUI

struct CustomTabBar: View {
    @Binding var activeScreen: AppScreen
    
    var body: some View {
        HStack {
            TabBarButton(icon: "square.grid.2x2.fill", label: "Dashboard", screen: .dashboard, current: $activeScreen)
            Spacer()
            TabBarButton(icon: "chart.bar.xaxis", label: "Analytics", screen: .analytics, current: $activeScreen)
            Spacer()
            TabBarButton(icon: "calendar", label: "Calendar", screen: .calendar, current: $activeScreen)
            Spacer()
            TabBarButton(icon: "link", label: "Sources", screen: .sources, current: $activeScreen)
            Spacer()
            TabBarButton(icon: "gearshape.fill", label: "Settings", screen: .settings, current: $activeScreen)
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 12)
        .background(Theme.card.opacity(0.95))
        .overlay(Rectangle().frame(height: 1).foregroundColor(Color.white.opacity(0.05)), alignment: .top)
    }
}

struct TabBarButton: View {
    let icon: String
    let label: String
    let screen: AppScreen
    @Binding var current: AppScreen
    
    var isActive: Bool {
        current == screen
    }
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3)) {
                current = screen
            }
        }) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(isActive ? Theme.primary : Theme.subtext)
                
                Text(label)
                    .font(.system(size: 10, weight: isActive ? .semibold : .regular))
                    .foregroundColor(isActive ? Theme.primary : Theme.subtext)
            }
            .frame(maxWidth: .infinity)
        }
    }
}
