//
//  Workout.swift
//  Kinetic
//
//  Created by Mikesh on 21/02/26.
//


import Foundation
import SwiftData

@Model
final class Workout {
    @Attribute(.unique) var id: UUID
    var source: String
    var type: String
    var date: Date
    var duration: Int
    var calories: Int
    var distance: Double?
    var elevation: Double?
    var heartRate: Int?
    var isActivity: Bool
    
    init(
        id: UUID = UUID(),
        source: String,
        type: String,
        date: Date,
        duration: Int,
        calories: Int,
        distance: Double? = nil,
        elevation: Double? = nil,
        heartRate: Int? = nil,
        isActivity: Bool = false 
    ) {
        self.id = id
        self.source = source
        self.type = type
        self.date = date
        self.duration = duration
        self.calories = calories
        self.distance = distance
        self.elevation = elevation
        self.heartRate = heartRate
        self.isActivity = isActivity
    }
}
