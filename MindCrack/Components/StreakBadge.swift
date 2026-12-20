//
//  StreakBadge.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 1/8/2026.
//

import SwiftUI


struct StreakBadge:View {
    @State var  streakManager = StreakManager.shared
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "flame.fill")
                .foregroundColor(Color("AppPrimary"))
            Text(String(streakManager.currentStreak))
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color("AppPrimary"))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color("AppPrimary").opacity(0.2))
        .clipShape(Capsule())
    }
}
