//
//  DailyChallengeCard.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 1/8/2026.
//


import SwiftUI




struct DailyChallengeCard: View{
    
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            .lightYellow,
                            .darkYellow
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(spacing: 16) {
                HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "star.fill")
                        Text("daily.challenge.card.title")
                    }
                    .font(.system(size: 12, weight: .bold))
                    
                    Spacer()
                    
                    Text("daily.challenge.card.raimaining.time")
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundColor(Color.black.opacity(0.8))
                
                HStack {
                    Text("daily.challenge.card.subtitle")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color.black.opacity(0.8))
                    
                    Spacer()
                    
                    Button(action: {
                        // Play Action
                    }) {
                        Text("start.button.text")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 8)
                            .background(Color.white)
                            .clipShape(Capsule())
                    }
                }
            }
            .padding(18)
            
            // Sparkle Decoration
            Image(systemName: "sparkles")
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.6))
                .padding(12)
        }
        .padding(.horizontal)

    }
}
#Preview {
    DailyChallengeCard()
        .environment(LevelManager.shared)
}
