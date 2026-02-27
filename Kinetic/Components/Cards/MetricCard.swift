//
//  MetricCard.swift
//  Kinetic
//
//  Created by Mikesh on 21/02/26.
//
import SwiftUI

struct MetricCard: View {
    let title, value: String
    var subtext: String? = nil
    var change: String? = nil
    var positive: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.system(size: 13)).foregroundColor(Theme.subtext)
            Text(value).font(.system(size: 24, weight: .bold)).padding(.bottom, 2)
            
            if let change = change {
                Text(change).font(.system(size: 13)).foregroundColor(positive ? .green : .red)
            } else if let subtext = subtext {
                Text(subtext).font(.system(size: 13)).foregroundColor(Theme.subtext)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Theme.card)
        .cornerRadius(12)
    }
}
