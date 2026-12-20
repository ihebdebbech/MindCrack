//
//  AttempsIndicatorView.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 8/8/2026.
//

import SwiftUI

struct AttemptsIndicatorView: View {
    let maxAttempts: Int
    let remainingAttempts: Int
   // var primaryColor: Color = Color("PrimaryColor")
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<maxAttempts, id: \.self) { index in
                if index < remainingAttempts {
                    // Active / Remaining attempt bar
                    Capsule()
                        .fill(.appPrimary)
                        .frame(height: 8)
                } else {
                    // Depleted / Used attempt bar
                    Capsule()
                        .stroke(.appPrimary, lineWidth: 1.5)
                        .frame(height: 8)
                }
            }
        }
        .padding(.horizontal)
    }
}
