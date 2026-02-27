//
//  SettingsView.swift
//  Kinetic
//
//  Created by Mikesh on 21/02/26.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) var modelContext
    @Query var workouts: [Workout]
    @State private var showDeleteConfirmation = false
    @State private var showDeleteSuccess = false
    @State private var backgroundRefreshEnabled = UserDefaults.standard.bool(forKey: "background_refresh_enabled")
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            // Header
            Text("Settings")
                .font(.system(size: 32, weight: .heavy))
                .padding(.top, 20)
            
            // Units Section
            SettingsSection(title: "Units") {
                HStack {
                    Text("Distance")
                        .font(.system(size: 15))
                    Spacer()
                    Picker("Units", selection: Binding(
                        get: { UserSettings.shared.useMetric },
                        set: { UserSettings.shared.useMetric = $0 }
                    )) {
                        Text("Metric").tag(true)
                        Text("Imperial").tag(false)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 180)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            
            // Sync Section
            SettingsSection(title: "Sync") {
                VStack(spacing: 0) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Background Refresh")
                                .font(.system(size: 15))
                            Text("Sync workouts automatically")
                                .font(.system(size: 12))
                                .foregroundColor(Theme.subtext)
                        }
                        Spacer()
                        Toggle("", isOn: $backgroundRefreshEnabled)
                            .tint(Theme.primary)
                            .onChange(of: backgroundRefreshEnabled) { oldValue, newValue in
                                UserDefaults.standard.set(newValue, forKey: "background_refresh_enabled")
                                
                                if newValue {
                                    // Enable background sync
                                    BackgroundSyncService.shared.scheduleBackgroundSync()
                                } else {
                                    // Disable (can't cancel iOS background tasks, they'll just no-op)
                                    print("Background sync will be skipped when disabled")
                                }
                            }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                    
                    // Last sync info
                    HStack {
                        Text("Last Background Sync")
                            .font(.system(size: 15))
                        Spacer()
                        Text(lastBackgroundSyncText)
                            .font(.system(size: 15))
                            .foregroundColor(Theme.subtext)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                }
            }
            
            // Rest of your existing sections...
            // Data Section
            SettingsSection(title: "Data") {
                VStack(spacing: 0) {
                    HStack {
                        Text("Total Workouts")
                            .font(.system(size: 15))
                        Spacer()
                        Text("\(workouts.count)")
                            .font(.system(size: 15))
                            .foregroundColor(Theme.subtext)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                    
                    Button(action: {
                        showDeleteConfirmation = true
                    }) {
                        HStack {
                            Text("Delete All Workouts")
                                .font(.system(size: 15))
                                .foregroundColor(.red)
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                    }
                }
            }
            
            // About Section
            SettingsSection(title: "About") {
                VStack(spacing: 0) {
                    HStack {
                        Text("Version")
                            .font(.system(size: 15))
                        Spacer()
                        Text(appVersion)
                            .font(.system(size: 15))
                            .foregroundColor(Theme.subtext)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                    
                    HStack {
                        Text("Build")
                            .font(.system(size: 15))
                        Spacer()
                        Text(buildNumber)
                            .font(.system(size: 15))
                            .foregroundColor(Theme.subtext)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                }
            }
            
            // Debug Section
            SettingsSection(title: "Debug") {
                VStack(spacing: 0) {
                    Button(action: resetOnboarding) {
                        HStack {
                            Text("Reset Onboarding")
                                .font(.system(size: 15))
                                .foregroundColor(Theme.primary)
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                    }
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                    
                    Button(action: testBackgroundSync) {
                        HStack {
                            Text("Test Background Sync")
                                .font(.system(size: 15))
                                .foregroundColor(Theme.primary)
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                    }
                }
            }
            
            Spacer()
        }
        .alert("Delete All Workouts?", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive, action: deleteAllWorkouts)
        } message: {
            Text("This will permanently delete all \(workouts.count) workouts. This cannot be undone.")
        }
        .alert("Success", isPresented: $showDeleteSuccess) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("All workouts have been deleted.")
        }
    }
    
    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown"
    }
    
    private var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "Unknown"
    }
    
    private var lastBackgroundSyncText: String {
        guard let lastSync = UserDefaults.standard.object(forKey: "last_background_sync") as? Date else {
            return "Never"
        }
        
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: lastSync, relativeTo: Date())
    }
    
    private func deleteAllWorkouts() {
        for workout in workouts {
            modelContext.delete(workout)
        }
        
        do {
            try modelContext.save()
            showDeleteSuccess = true
        } catch {
            print("Failed to delete workouts: \(error)")
        }
    }
    
    private func resetOnboarding() {
        UserDefaults.standard.set(false, forKey: "hasSeenOnboarding")
    }
    
    private func testBackgroundSync() {
        Task {
            let success = await BackgroundSyncService.shared.manualSync(modelContext: modelContext)
            print(success ? "✅ Manual sync completed" : "❌ Manual sync failed")
        }
    }
}

struct SettingsSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Theme.subtext)
                .tracking(1.0)
            
            VStack(spacing: 0) {
                content
            }
            .background(Theme.card)
            .cornerRadius(12)
        }
    }
}
