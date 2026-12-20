//
//  CategoryCard.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 1/8/2026.
//
import SwiftUI

 struct CategoryCard: View {
            let title: String
            let subtitle: String
            let level: String
            let iconName: String
            let bgIconName: String
            let gradient: Gradient
            
            var body: some View {
                ZStack(alignment: .bottomTrailing) {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(LinearGradient(gradient: gradient, startPoint: .topLeading, endPoint: .bottomTrailing))
                    
                    // Large Background Icon Artwork
                    Image( bgIconName)
                       // .font(.system(size: 24))
                        .foregroundColor(.white.opacity(0.05))
                        .padding(8)
                        .opacity(0.3)
                        .offset(x:-5,y:-10)
                    
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: iconName)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Text(level)
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.white.opacity(0.9))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.white.opacity(0.2))
                                .clipShape(Capsule())
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(title)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text(subtitle)
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center) // ← key fix

                }
                .frame(height: 120)
            }
        }
