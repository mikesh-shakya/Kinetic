//
//  Theme.swift
//  Kinetic
//
//  Created by Mikesh on 21/02/26.
//
import SwiftUI

struct Theme {
    // Base colors
    static let bg = Color(red: 0.04, green: 0.04, blue: 0.04)
    static let card = Color(red: 0.10, green: 0.10, blue: 0.10)
    static let primary = Color(red: 1.0, green: 0.24, blue: 0.44) // #FF3D71
    static let text = Color.white
    static let subtext = Color(red: 0.53, green: 0.53, blue: 0.53) // #888888
    
    // Source colors
    static let stravaColor = Color(red: 0.99, green: 0.3, blue: 0.01)
    static let cultFitColor = Color(red: 1.0, green: 0.25, blue: 0.51)
    static let appleHealthColor = Color(red: 1.0, green: 0.18, blue: 0.33)
    
    // Stat colors (for detail view)
    static let caloriesColor = Color.orange
    static let durationColor = Color.blue
    static let distanceColor = Color.green
    static let elevationColor = Color.purple
    static let heartRateColor = Color.red
    
    // Helper function to get source color
    static func sourceColor(for source: String) -> Color {
        switch source {
        case "Apple Health": return appleHealthColor
        case "Strava": return stravaColor
        case "Cult.fit": return cultFitColor
        default: return primary
        }
    }
}
