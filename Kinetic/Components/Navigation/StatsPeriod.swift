//
//  StatsPeriod.swift
//  Kinetic
//
//  Created by Mikesh on 25/02/26.
//

import SwiftUI

enum StatsPeriod: String, CaseIterable {
    case week = "Week"
    case month = "Month"
    case allTime = "All Time"
}

struct PeriodPicker: View {
    @Binding var selectedPeriod: StatsPeriod
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(StatsPeriod.allCases, id: \.self) { period in
                Button(action: {
                    withAnimation(.spring(response: 0.3)) {
                        selectedPeriod = period
                    }
                }) {
                    Text(period.rawValue)
                        .font(.system(size: 14, weight: selectedPeriod == period ? .semibold : .regular))
                        .foregroundColor(selectedPeriod == period ? .white : Theme.subtext)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            selectedPeriod == period ?
                            Theme.primary :
                            Color.clear
                        )
                        .cornerRadius(8)
                }
            }
        }
        .padding(4)
        .background(Theme.card)
        .cornerRadius(10)
    }
}

#Preview {
    @Previewable @State var period = StatsPeriod.week
    
    VStack {
        PeriodPicker(selectedPeriod: $period)
            .padding()
    }
    .background(Theme.bg)
    .preferredColorScheme(.dark)
}
