//
//  BarView.swift
//  Kinetic
//
//  Created by Mikesh on 21/02/26.
//
import SwiftUI

struct BarView: View {
    let height: CGFloat
    let day: String
    var active: Bool = false
    
    var body: some View {
        VStack {
            Spacer()
            RoundedRectangle(cornerRadius: 4)
                .fill(active ? Theme.primary : Theme.primary.opacity(0.3))
                .frame(width: 30, height: height)
            Text(day)
                .font(.system(size: 11, weight: active ? .bold : .regular))
                .foregroundColor(Theme.subtext)
        }
    }
}
