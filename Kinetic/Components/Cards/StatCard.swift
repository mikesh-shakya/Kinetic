//
//  StatCard.swift
//  Kinetic
//
//  Created by Mikesh on 21/02/26.
//
import SwiftUI

struct StatCard: View {
    let value: String
    let label: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(Theme.primary)
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(Theme.subtext)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Theme.card)
        .cornerRadius(12)
    }
}
