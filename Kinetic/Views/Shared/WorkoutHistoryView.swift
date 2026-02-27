//
//  WorkoutHistoryView.swift
//  Kinetic
//
//  Created by Mikesh on 27/02/26.
//

import SwiftUI
import SwiftData

struct WorkoutHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    let workouts: [Workout]
    
    @State private var searchText = ""
    @State private var filterSource: String? = nil
    
    // Group workouts by date
    private var groupedWorkouts: [(date: Date, workouts: [Workout])] {
        let calendar = Calendar.current
        let filtered = filteredWorkouts
        
        // Get unique dates
        let dates = Set(filtered.map { calendar.startOfDay(for: $0.date) })
        
        // Group workouts by date
        return dates.sorted(by: >).map { date in
            let dayWorkouts = filtered.filter { workout in
                calendar.isDate(workout.date, inSameDayAs: date)
            }.sorted { $0.date > $1.date }
            
            return (date, dayWorkouts)
        }
    }
    
    private var filteredWorkouts: [Workout] {
        var result = workouts.filter { !$0.isActivity }
        
        // Filter by source
        if let source = filterSource {
            result = result.filter { $0.source == source }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            result = result.filter { workout in
                workout.type.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return result
    }
    
    private var availableSources: [String] {
        Array(Set(workouts.map { $0.source })).sorted()
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.bg.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Filters
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            // All filter
                            FilterChip(
                                title: "All",
                                isSelected: filterSource == nil,
                                count: workouts.filter { !$0.isActivity }.count
                            ) {
                                filterSource = nil
                            }
                            
                            // Source filters
                            ForEach(availableSources, id: \.self) { source in
                                FilterChip(
                                    title: source,
                                    isSelected: filterSource == source,
                                    count: workouts.filter { $0.source == source && !$0.isActivity }.count
                                ) {
                                    filterSource = source
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.vertical, 16)
                    .background(Theme.bg)
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                    
                    // Workout list
                    if groupedWorkouts.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "figure.run.circle")
                                .font(.system(size: 60))
                                .foregroundColor(Theme.subtext)
                            
                            Text("No Workouts Found")
                                .font(.system(size: 20, weight: .semibold))
                            
                            Text(searchText.isEmpty ? "Connect a source to start" : "Try a different search")
                                .font(.system(size: 15))
                                .foregroundColor(Theme.subtext)
                        }
                        .frame(maxHeight: .infinity)
                    } else {
                        ScrollView {
                            LazyVStack(alignment: .leading, spacing: 24) {
                                ForEach(groupedWorkouts, id: \.date) { group in
                                    VStack(alignment: .leading, spacing: 12) {
                                        // Date header
                                        HStack {
                                            Text(formatDate(group.date))
                                                .font(.system(size: 17, weight: .semibold))
                                            
                                            Spacer()
                                            
                                            Text("\(group.workouts.count) workout\(group.workouts.count == 1 ? "" : "s")")
                                                .font(.system(size: 13))
                                                .foregroundColor(Theme.subtext)
                                        }
                                        .padding(.horizontal, 20)
                                        
                                        // Workouts for this date
                                        VStack(spacing: 12) {
                                            ForEach(group.workouts) { workout in
                                                WorkoutRow(workout: workout)
                                                    .padding(.horizontal, 20)
                                            }
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 20)
                        }
                    }
                }
            }
            .navigationTitle("All Workouts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Theme.primary)
                }
            }
            .searchable(text: $searchText, prompt: "Search workouts")
        }
        .preferredColorScheme(.dark)
    }
    
    private func formatDate(_ date: Date) -> String {
        let calendar = Calendar.current
        
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "EEEE, MMMM d, yyyy"
            return formatter.string(from: date)
        }
    }
}

// MARK: - Filter Chip

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let count: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
                
                Text("\(count)")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(isSelected ? .white : Theme.subtext)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(isSelected ? Theme.primary.opacity(0.3) : Theme.subtext.opacity(0.2))
                    .cornerRadius(8)
            }
            .foregroundColor(isSelected ? .white : Theme.subtext)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(isSelected ? Theme.primary : Theme.card)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        isSelected ? Theme.primary : Color.white.opacity(0.1),
                        lineWidth: isSelected ? 2 : 1
                    )
            )
        }
    }
}

#Preview {
    @Previewable @Query var workouts: [Workout]
    
    WorkoutHistoryView(workouts: workouts)
        .modelContainer(for: Workout.self, inMemory: true)
}
