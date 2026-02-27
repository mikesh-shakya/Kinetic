//
//  SourceCard.swift
//  Kinetic
//
//  Created by Mikesh on 21/02/26.
//
import SwiftUI

struct SourceCard: View {
    let name: String
    let icon: String
    let color: Color
    let isConnected: Bool
    let workouts: String
    let lastSync: String
    
    var isSyncing: Bool = false
    let onConnect: () -> Void
    let onSync: (() -> Void)?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(color.opacity(0.2))
                        .frame(width: 48, height: 48)
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(color)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(name).font(.system(size: 17, weight: .semibold))
                    Text(workouts)
                        .font(.system(size: 13))
                        .foregroundColor(Theme.subtext)
                }
                
                Spacer()
                
                if isConnected {
                    if let onSync = onSync {
                        Button(action: onSync) {
                            if isSyncing {
                                ProgressView()
                                    .scaleEffect(0.8)
                                    .tint(.green)
                            } else {
                                Text("SYNC")
                                    .font(.system(size: 11, weight: .bold))
                            }
                        }
                        .frame(width: 60, height: 28)
                        .background(Color.green.opacity(0.15))
                        .foregroundColor(.green)
                        .cornerRadius(6)
                        .disabled(isSyncing)
                    } else {
                        Text("CONNECTED")
                            .font(.system(size: 11, weight: .bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.green.opacity(0.15))
                            .foregroundColor(.green)
                            .cornerRadius(6)
                    }
                } else {
                    Button(action: onConnect) {
                        Text("CONNECT")
                            .font(.system(size: 11, weight: .bold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(color.opacity(0.15))
                            .foregroundColor(color)
                            .cornerRadius(6)
                    }
                }
            }
            Text(isConnected ? "Last synced \(lastSync)" : lastSync)
                .font(.system(size: 13))
                .foregroundColor(Theme.subtext)
        }
        .padding(20)
        .background(Theme.card)
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}
