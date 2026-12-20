//
//  LevelHeader.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 1/8/2026.
//

import SwiftUI
 
struct LevelHeaderView: View {
    var levelManager: LevelManager = LevelManager.shared
    var body: some View {
        HStack(spacing: 16) {
            // Level Badge
            ZStack {
                Circle()
                    .fill(Color("AppPrimary"))
                    .frame(width: 60, height: 60)
                Text(String(levelManager.userLevel))
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("level.title")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Text(String(levelManager.userXP))
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                
                // XP Progress Bar
                ProgressBar(progress: levelManager.levelProgress)
            }
        }
        .padding(.horizontal)
    }
}

