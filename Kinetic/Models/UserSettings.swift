//
//  UserSettings.swift
//  Kinetic
//
//  Created by Mikesh on 22/02/26.
//

import Foundation
import SwiftUI

@Observable
class UserSettings {
    // Singleton instance
    static let shared = UserSettings()
    
    // Units preference
    var useMetric: Bool {
        didSet {
            UserDefaults.standard.set(useMetric, forKey: "useMetric")
        }
    }
    
    // Sync frequency (in hours)
    var syncFrequency: Int {
        didSet {
            UserDefaults.standard.set(syncFrequency, forKey: "syncFrequency")
        }
    }
    
    private init() {
        // Load saved preferences or use defaults
        self.useMetric = UserDefaults.standard.object(forKey: "useMetric") as? Bool ?? true
        self.syncFrequency = UserDefaults.standard.object(forKey: "syncFrequency") as? Int ?? 1
    }
    
    // Helper computed properties for display
    var distanceUnit: String {
        useMetric ? "km" : "mi"
    }
    
    var speedUnit: String {
        useMetric ? "km/h" : "mph"
    }
    
    var paceUnit: String {
        useMetric ? "min/km" : "min/mi"
    }
    
    // Conversion functions
    func convertDistance(_ km: Double) -> Double {
        useMetric ? km : km * 0.621371 // km to miles
    }
    
    func formatDistance(_ km: Double) -> String {
        let value = convertDistance(km)
        return String(format: "%.2f", value)
    }
    
    func convertPace(distance: Double, duration: Int) -> String {
        let distanceConverted = useMetric ? distance : distance * 0.621371
        guard distanceConverted > 0 else { return "—" }
        
        let paceMinPerUnit = Double(duration) / distanceConverted
        let mins = Int(paceMinPerUnit)
        let secs = Int((paceMinPerUnit - Double(mins)) * 60)
        return String(format: "%d:%02d/%@", mins, secs, distanceUnit)
    }
}
