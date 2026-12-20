//
//  ProgressBar.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 4/8/2026.
//

import SwiftUI

struct ProgressBar: View {
    let progress: Double // Expects 0.0 to 1.0
    var height: CGFloat = 12
    var barColor: Color = Color("AppPrimary") // Defaults to your app's AccentColor/Primary

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // 1. Background Track
                Capsule()
                    .fill(.darkGrey)

                // 2. Solid Color Progress
                Capsule()
                    .fill(barColor)
                    .frame(width: max(0, geometry.size.width * CGFloat(min(progress, 1.0))))
                    .animation(.spring(response: 0.5, dampingFraction: 0.75), value: progress)
            }
        }
        .frame(height: height)
    }
}
