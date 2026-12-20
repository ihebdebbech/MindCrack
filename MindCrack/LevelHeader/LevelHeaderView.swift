//
//  LevelHeader.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 1/8/2026.
//

import SwiftUI
 
struct LevelHeader: View {
    var body: some View {
        HStack(spacing: 16) {
            // Level Badge
            ZStack {
                Circle()
                    .fill(Color(red: 0.85, green: 0.35, blue: 0.45))
                    .frame(width: 60, height: 60)
                Text("14")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Sharp selection")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("640/900 XP")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                
                // XP Progress Bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.15))
                            .frame(height: 8)
                        Capsule()
                            .fill(Color(red: 0.85, green: 0.35, blue: 0.45))
                            .frame(width: geo.size.width * (640.0 / 900.0), height: 8)
                    }
                }
                .frame(height: 8)
            }
        }
        .padding(.horizontal)
    }
}

