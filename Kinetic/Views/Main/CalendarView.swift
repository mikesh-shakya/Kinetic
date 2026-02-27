//
//  CalendarView.swift
//  Kinetic
//
//  Created by Mikesh on 23/02/26.
//

/*
 CalendarView
 
 Displays a monthly calendar with workout indicators.
 
 Key Features:
 - Shows current month with navigation arrows
 - Displays dots under dates with workouts (max 3 dots)
 - Highlights today with border, selected date with fill
 - Tapping a date shows that day's workouts below
 
 Implementation Notes:
 - Generates 42 day grid (6 weeks) to keep consistent layout
 - Uses lazy grid for performance with large workout datasets
 - Filters workouts by date using Calendar.isDate(inSameDayAs:)
 */


import SwiftUI
import SwiftData

enum SwipeDirection {
    case left, right, none
}


struct CalendarView: View {
    let workouts: [Workout]
    @State private var selectedDate: Date = Date()
    @State private var currentMonth: Date = Date()
    @State private var swipeDirection: SwipeDirection = .none
    
    private let calendar = Calendar.current
    private let daysOfWeek = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    
    private var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: currentMonth)
    }
    
    
    // Getting all days in current month...
    private var daysInMonth: [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: currentMonth),
              let monthFirstWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start) else {
            return []
        }
        
        var days: [Date?] = []
        var currentDate = monthFirstWeek.start
        
        while days.count < 42 { // 6 weeks max
            if calendar.isDate(currentDate, equalTo: currentMonth, toGranularity: .month) {
                days.append(currentDate)
            } else {
                days.append(nil)
            }
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        return days
    }
    
    // Workout Filtering...
    private func workoutsForDate(_ date: Date) -> [Workout] {
        workouts.filter { calendar.isDate($0.date, inSameDayAs: date) }
    }
    
    private func hasWorkout(_ date: Date?) -> Bool {
        guard let date = date else { return false }
        return !workoutsForDate(date).isEmpty
    }
    
    private var selectedDateWorkouts: [Workout] {
        workoutsForDate(selectedDate)
    }
    
    
    // Main UI Layout...
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            // Header
            HStack {
                Text("Calendar")
                    .font(.system(size: 32, weight: .heavy))
                Spacer()
            }
            .padding(.top, 20)
            
            // Month Navigation
            HStack {
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        previousMonth()
                    }
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Theme.primary)
                }
                Spacer()
                
                Text(monthYearString)
                    .font(.system(size: 20, weight: .bold))
                
                Spacer()
                
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        nextMonth()
                    }
                }) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Theme.primary)
                }
            }
            .padding(.horizontal)
            
            // Calendar Grid
            VStack(spacing: 0) {
                // Days of week header
                HStack(spacing: 0) {
                    ForEach(daysOfWeek, id: \.self) { day in
                        Text(day)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(Theme.subtext)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.bottom, 12)
                
                // Calendar days with dynamic transition
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                    ForEach(daysInMonth.indices, id: \.self) { index in
                        if let date = daysInMonth[index] {
                            CalendarDayView(
                                date: date,
                                isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                                isToday: calendar.isDateInToday(date),
                                hasWorkout: hasWorkout(date),
                                workoutCount: workoutsForDate(date).count
                            )
                            .onTapGesture {
                                withAnimation(.spring(response: 0.3)) {
                                    selectedDate = date
                                }
                            }
                        } else {
                            Color.clear
                                .frame(height: 50)
                        }
                    }
                }
                .id(currentMonth)
                .transition(.asymmetric(
                    insertion: .move(edge: swipeDirection == .left ? .trailing : .leading)
                        .combined(with: .opacity),
                    removal: .move(edge: swipeDirection == .left ? .leading : .trailing)
                        .combined(with: .opacity)
                ))
            }
            .padding(16)
            .background(Theme.card)
            .cornerRadius(16)
            .gesture(
                DragGesture(minimumDistance: 30)
                    .onEnded { value in
                        let threshold: CGFloat = 50
                        let swipeDistance = value.translation.width
                        
                        if swipeDistance < -threshold {
                            // Swiped left → Next month
                            swipeDirection = .left
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                nextMonth()
                            }
                        } else if swipeDistance > threshold {
                            // Swiped right → Previous month
                            swipeDirection = .right
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                previousMonth()
                            }
                        }
                    }
            )
            
            // Selected Date Workouts
            VStack(alignment: .leading, spacing: 12) {
                Text(selectedDateString) // Sample -> "Monday, February 23"
                    .font(.system(size: 20, weight: .bold))
                
                if selectedDateWorkouts.isEmpty {
                    Text("No workouts on this day")
                        .font(.system(size: 15))
                        .foregroundColor(Theme.subtext)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 40)
                        .background(Theme.card)
                        .cornerRadius(12)
                } else {
                    VStack(spacing: 12) {
                        ForEach(selectedDateWorkouts) { workout in
                            WorkoutRow(workout: workout)
                        }
                    }
                }
            }
        }
    }
    
    private var selectedDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: selectedDate)
    }
    
    private func previousMonth() {
        swipeDirection = .right
        currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
    }

    private func nextMonth() {
        swipeDirection = .left
        currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
    }
}

struct CalendarDayView: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let hasWorkout: Bool
    let workoutCount: Int
    
    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    var body: some View {
        VStack(spacing: 4) {
            Text(dayNumber)
                .font(.system(size: 16, weight: isSelected ? .bold : .regular))
                .foregroundColor(isSelected ? .white : (isToday ? Theme.primary : .white))
            
            if hasWorkout {
                HStack(spacing: 2) {
                    ForEach(0..<min(workoutCount, 3), id: \.self) { _ in
                        Circle()
                            .fill(isSelected ? .white : Theme.primary)
                            .frame(width: 4, height: 4)
                    }
                }
            }
        }
        .frame(height: 50)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(isSelected ? Theme.primary : (isToday ? Theme.primary.opacity(0.2) : Color.clear))
        )
    }
}

extension CalendarView {
    enum SwipeDirection {
        case left, right, none
    }
}
