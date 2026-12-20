//
//  BadgeView.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 8/8/2026.
//

import SwiftUI
struct BadgeView : View {
    let name : String
    let color : Color
    var body: some View {
        Text(name)
            .font(.caption2)
            .bold()
            .padding(.horizontal, 14)
            .padding(.vertical, 4)
            .background(color)
            .foregroundStyle(.white)
            .clipShape(Capsule())
    }
}
