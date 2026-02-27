//
//  HealthKitService.swift
//  Kinetic
//

/*
 Apple Health (HealthKit) integration service.
 
 Auth Flow:
 - requestAuthorization() → iOS permission popup
 - On success, saves isAuthorized to UserDefaults
 
 Data Types:
 - Workouts: Intentional exercise sessions (running, cycling, etc.)
 - Activities: Daily movement data (steps, active calories, stand hours)
 
 Sync:
 - fetchWorkouts() retrieves exercise sessions
 - fetchDailyActivities() retrieves daily movement summaries
 - Deletes old data to prevent duplicates
 */

import Foundation
import HealthKit
import SwiftData
import Combine

@MainActor
class HealthKitService: ObservableObject {
    private let healthStore = HKHealthStore()
    private let appleExerciseTimeType = HKQuantityType.quantityType(forIdentifier: .appleExerciseTime)!
    
    @Published var isAuthorized: Bool {
        didSet {
            UserDefaults.standard.set(isAuthorized, forKey: "isHealthKitAuthorized")
        }
    }
    
    init() {
        self.isAuthorized = UserDefaults.standard.bool(forKey: "isHealthKitAuthorized")
    }
    
    // Data types
    private let workoutType = HKObjectType.workoutType()
    private let energyType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!
    private let distanceType = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning)!
    private let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate)!
    private let stepCountType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
    private let standHourType = HKQuantityType.categoryType(forIdentifier: .appleStandHour)!
    
    func requestAuthorization() async throws {
        guard HKHealthStore.isHealthDataAvailable() else {
            throw HealthKitError.notAvailable
        }
        
        let typesToRead: Set<HKObjectType> = [
            workoutType,
            energyType,
            distanceType,
            heartRateType,
            stepCountType,
            standHourType,
            appleExerciseTimeType
        ]
        
        try await healthStore.requestAuthorization(toShare: [], read: typesToRead)
        
        isAuthorized = true
        print("✅ HealthKit authorization granted")
    }
    
    /// Fetch workouts (intentional exercise sessions)
    func fetchWorkouts(since date: Date, context: ModelContext) async throws {
        print("📥 Starting to fetch workouts from Apple Health...")
        
        let predicate = HKQuery.predicateForSamples(
            withStart: date,
            end: Date(),
            options: .strictStartDate
        )
        
        let hkWorkouts = try await withCheckedThrowingContinuation {
            (continuation: CheckedContinuation<[HKWorkout], Error>) in
            
            let query = HKSampleQuery(
                sampleType: workoutType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)]
            ) { _, samples, error in
                if let error = error {
                    print("❌ Error fetching workouts: \(error)")
                    continuation.resume(throwing: error)
                    return
                }
                
                let workouts = samples as? [HKWorkout] ?? []
                print("📦 Fetched \(workouts.count) workouts from HealthKit")
                continuation.resume(returning: workouts)
            }
            
            self.healthStore.execute(query)
        }
        
        // Delete old workouts (not activities)
        let descriptor = FetchDescriptor<Workout>(
            predicate: #Predicate { $0.source == "Apple Health" && $0.isActivity == false }
        )
        let existingWorkouts = try context.fetch(descriptor)
        print("🗑️ Removing \(existingWorkouts.count) old Apple Health workouts")
        
        for workout in existingWorkouts {
            context.delete(workout)
        }
        
        // Convert and insert workouts
        var insertedCount = 0
        
        for hkWorkout in hkWorkouts {
            guard let workoutType = mapWorkoutType(hkWorkout.workoutActivityType) else {
                continue
            }
            
            let duration = Int(hkWorkout.duration / 60)
            let calories = Int(hkWorkout.statistics(for: energyType)?.sumQuantity()?.doubleValue(for: .kilocalorie()) ?? 0)
            let distance = hkWorkout.statistics(for: distanceType)?.sumQuantity()?.doubleValue(for: .meterUnit(with: .kilo))
            
            let workout = Workout(
                source: "Apple Health",
                type: workoutType,
                date: hkWorkout.startDate,
                duration: duration,
                calories: calories,
                distance: distance,
                isActivity: false
            )
            
            context.insert(workout)
            insertedCount += 1
        }
        
        try context.save()
        print("✅ Successfully synced \(insertedCount) workouts from Apple Health")
    }
    
    /// Fetch daily activities (steps, calories, movement)
    func fetchDailyActivities(since date: Date, context: ModelContext) async throws {
        print("📥 Starting to fetch daily activities from Apple Health...")
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let today = calendar.startOfDay(for: Date())
        
        var currentDay = startOfDay
        var activities: [Workout] = []
        
        while currentDay <= today {
            let nextDay = calendar.date(byAdding: .day, value: 1, to: currentDay)!
            
            // Fetch all metrics
            let calories = (try? await fetchActiveCalories(from: currentDay, to: nextDay)) ?? 0
            let steps = (try? await fetchSteps(from: currentDay, to: nextDay)) ?? 0
            let exerciseMinutes = (try? await fetchExerciseMinutes(from: currentDay, to: nextDay)) ?? 0
            
            // Use exercise minutes if available, otherwise estimate
            let duration = exerciseMinutes > 0 ? exerciseMinutes : max(calories / 5, 0)
            
            if calories > 0 || steps > 0 {
                let activity = Workout(
                    source: "Apple Health",
                    type: "Daily Activity",
                    date: currentDay,
                    duration: duration,
                    calories: calories,
                    distance: Double(steps) * 0.000762,
                    isActivity: true
                )
                activities.append(activity)
            }
            
            currentDay = nextDay
        }
        
        // Delete old activities
        let descriptor = FetchDescriptor<Workout>(
            predicate: #Predicate { $0.source == "Apple Health" && $0.isActivity == true }
        )
        let existingActivities = try context.fetch(descriptor)
        print("🗑️ Removing \(existingActivities.count) old Apple Health activities")
        
        for activity in existingActivities {
            context.delete(activity)
        }
        
        // Insert new activities
        activities.forEach { context.insert($0) }
        try context.save()
        
        print("✅ Successfully synced \(activities.count) daily activities from Apple Health")
    }
    
    /// Helper: Fetch active calories for a date range
    private func fetchActiveCalories(from start: Date, to end: Date) async throws -> Int {
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: energyType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, result, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                let calories = Int(result?.sumQuantity()?.doubleValue(for: .kilocalorie()) ?? 0)
                continuation.resume(returning: calories)
            }
            
            healthStore.execute(query)
        }
    }
    
    /// Helper: Fetch active minutes for a date range
    private func fetchExerciseMinutes(from start: Date, to end: Date) async throws -> Int {
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: appleExerciseTimeType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, result, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                let minutes = Int(result?.sumQuantity()?.doubleValue(for: .minute()) ?? 0)
                continuation.resume(returning: minutes)
            }
            
            healthStore.execute(query)
        }
    }

    
    /// Helper: Fetch steps for a date range
    private func fetchSteps(from start: Date, to end: Date) async throws -> Int {
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: stepCountType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, result, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                let steps = Int(result?.sumQuantity()?.doubleValue(for: .count()) ?? 0)
                continuation.resume(returning: steps)
            }
            
            healthStore.execute(query)
        }
    }
    
    private func mapWorkoutType(_ activityType: HKWorkoutActivityType) -> String? {
        switch activityType {
        case .running: return "Running"
        case .cycling: return "Cycling"
        case .walking: return "Walking"
        case .hiking: return "Hiking"
        case .swimming: return "Swimming"
        case .yoga: return "Yoga"
        case .traditionalStrengthTraining, .functionalStrengthTraining: return "Strength"
        case .boxing: return "Boxing"
        case .highIntensityIntervalTraining: return "HIIT"
        case .elliptical: return "Elliptical"
        case .rowing: return "Rowing"
        case .stairs: return "Stairs"
        default:
            print("⚠️ Unsupported workout type: \(activityType.rawValue)")
            return nil
        }
    }
}

enum HealthKitError: Error {
    case notAvailable
    case authorizationFailed
    case queryFailed
}
