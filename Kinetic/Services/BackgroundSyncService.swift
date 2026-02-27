//
//  BackgroundSyncService.swift
//  Kinetic
//
//  Created by Mikesh on 26/02/26.
//


//
//  BackgroundSyncService.swift
//  Kinetic
//
//  Created by Mikesh on 25/02/26.
//

import Foundation
import BackgroundTasks
import SwiftData

@MainActor
class BackgroundSyncService {
    static let shared = BackgroundSyncService()
    
    // Task identifier - must match Info.plist
    private let syncTaskIdentifier = "com.kinetic.workout-sync"
    
    private init() {}
    
    /// Register background tasks (call this in app launch)
    func registerBackgroundTasks() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: syncTaskIdentifier,
            using: nil
        ) { task in
            self.handleBackgroundSync(task: task as! BGAppRefreshTask)
        }
        
        print("✅ Background task registered: \(syncTaskIdentifier)")
    }
    
    /// Schedule the next background sync
    func scheduleBackgroundSync() {
        let request = BGAppRefreshTaskRequest(identifier: syncTaskIdentifier)
        
        // Schedule for 1 hour from now (minimum is 15 minutes)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 60 * 60) // 1 hour
        
        do {
            try BGTaskScheduler.shared.submit(request)
            print("✅ Background sync scheduled for 1 hour from now")
        } catch {
            print("❌ Could not schedule background sync: \(error)")
        }
    }
    
    /// Handle the background sync task
    private func handleBackgroundSync(task: BGAppRefreshTask) {
        print("🔄 Background sync started...")
        
        // Schedule the next sync
        scheduleBackgroundSync()
        
        // Create a task to handle expiration
        task.expirationHandler = {
            print("⚠️ Background sync expired")
            task.setTaskCompleted(success: false)
        }
        
        // Perform the sync
        Task {
            let success = await performSync()
            task.setTaskCompleted(success: success)
            print(success ? "✅ Background sync completed" : "❌ Background sync failed")
        }
    }
    
    /// Perform the actual sync
    private func performSync() async -> Bool {
        do {
            // Check if background refresh is enabled
            let isEnabled = UserDefaults.standard.bool(forKey: "background_refresh_enabled")
            guard isEnabled else {
                print("⚠️ Background refresh disabled in settings")
                return true // Not an error, just skip
            }
            // Get model context
            let modelContainer = try ModelContainer(for: Workout.self)
            let modelContext = modelContainer.mainContext
            
            // Sync workouts
            let healthKitService = HealthKitService()
            
            // Check if authorized
            guard healthKitService.isAuthorized else {
                print("⚠️ HealthKit not authorized, skipping background sync")
                return true // Not an error, just skip
            }
            
            // Sync last 7 days
            let sevenDaysAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
            
            try await healthKitService.fetchWorkouts(since: sevenDaysAgo, context: modelContext)
            try await healthKitService.fetchDailyActivities(since: sevenDaysAgo, context: modelContext)
            
            // Update last sync time
            UserDefaults.standard.set(Date(), forKey: "last_background_sync")
            
            return true
        } catch {
            print("❌ Background sync error: \(error)")
            return false
        }
    }
    
    /// Manual sync (for testing or user-triggered sync)
    func manualSync(modelContext: ModelContext) async -> Bool {
        return await performSync()
    }
}
