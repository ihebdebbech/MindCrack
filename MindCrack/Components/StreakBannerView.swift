//
//  StreakBanner.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 14/9/2026.
//

import SwiftUI

struct StreakBannerView: View {
    let streakCount: Int
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "flame.fill")
                .font(.title2)
                .foregroundStyle(.orange)
                .symbolEffect(.bounce, options: .repeating) // iOS 17 bounce
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Streak Increased!")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(.white.opacity(0.8))
                
                Text("\(streakCount) Days in a row! 🔥")
                    .font(.headline)
                    .fontWeight(.heavy)
                    .foregroundStyle(.white)
            }
            
            Spacer()
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color("DarkGrey"))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.orange.opacity(0.6), lineWidth: 1.5)
                )
                .shadow(color: Color.orange.opacity(0.3), radius: 10, y: 4)
        }
        .padding(.horizontal)
    }
}
