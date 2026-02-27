//
//  SourcesView.swift
//  Kinetic
//
//  Created by Mikesh on 21/02/26.
//

import SwiftUI
import SwiftData

struct SourcesView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var healthKitService = HealthKitService()
    
    @State private var isSyncing = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var syncError: String?
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                
                Text("Sources")
                    .font(.system(size: 32, weight: .heavy))
                    .padding(.top, 20)
                
                Text("Manage your fitness app connections")
                    .font(.system(size: 15))
                    .foregroundColor(Theme.subtext)
                    .padding(.bottom, 16)
                
                // 1. Apple Health (Live Data)
                SourceCard(
                    name: "Apple Health",
                    icon: "heart.fill",
                    color: Theme.appleHealthColor,
                    isConnected: healthKitService.isAuthorized,
                    workouts: "Apple Watch & iPhone",
                    lastSync: healthKitService.isAuthorized ? formattedLastSync : "Not connected",
                    isSyncing: isSyncing,
                    onConnect: { connectAppleHealth() },
                    onSync: {
                        Task {
                            await syncAppleHealth()
                        }
                    }
                )
                
                // 2. Strava (Placeholder for future)
                SourceCard(
                    name: "Strava",
                    icon: "bolt.fill",
                    color: Theme.stravaColor,
                    isConnected: false,
                    workouts: "Run & Ride Tracking",
                    lastSync: "Not connected",
                    isSyncing: false,
                    onConnect: { print("Strava integration coming soon!") },
                    onSync: nil
                )
                
                // 3. Cult.fit (Placeholder for future)
                SourceCard(
                    name: "Cult.fit",
                    icon: "figure.run",
                    color: Theme.cultFitColor,
                    isConnected: false,
                    workouts: "Gym & Studio Classes",
                    lastSync: "Not connected",
                    isSyncing: false,
                    onConnect: { print("Cult.fit integration coming soon!") },
                    onSync: nil
                )
                
                // Info Banner
                HStack {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(Theme.primary)
                    Text("Auto-sync runs in the background for connected apps.")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.subtext)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.primary.opacity(0.1))
                .cornerRadius(12)
                .padding(.top, 16)
                
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 80)
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Actions
    
    private func connectAppleHealth() {
        Task {
            do {
                try await healthKitService.requestAuthorization()
                // Automatically sync after connecting
                await syncAppleHealth()
            } catch {
                showError = true
                errorMessage = "Failed to connect to Apple Health: \(error.localizedDescription)"
            }
        }
    }
    
    private func syncAppleHealth() async {
        await MainActor.run {
            isSyncing = true
            syncError = nil
        }
        
        do {
            let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
            
            // Sync both workouts and activities
            print("🔄 Starting sync from Apple Health...")
            try await healthKitService.fetchWorkouts(since: thirtyDaysAgo, context: modelContext)
            try await healthKitService.fetchDailyActivities(since: thirtyDaysAgo, context: modelContext)
            
            UserDefaults.standard.set(Date(), forKey: "last_health_sync")
            
            await MainActor.run {
                isSyncing = false
            }
            
            print("✅ Sync completed successfully!")
        } catch {
            print("❌ Sync failed: \(error)")
            await MainActor.run {
                syncError = "Sync failed: \(error.localizedDescription)"
                isSyncing = false
            }
        }
    }
    
    // MARK: - Helpers
    
    private var formattedLastSync: String {
        guard let lastSync = UserDefaults.standard.object(forKey: "last_health_sync") as? Date else {
            return "Never"
        }
        
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: lastSync, relativeTo: Date())
    }
}
