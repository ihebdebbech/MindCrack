//
//  QuestionCard.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 8/8/2026.
//

import SwiftUI

struct QuestionCard: View {
    let question: String
    let leftGradientColor: Color
    let rightGradientColor: Color
    
    // Optional parameters with defaults to preserve main screen usage
    var isSolved: Bool = true
    var isImage: Bool = false // New parameter to toggle between text and image
    var fontSize: Font = .system(size: 20, weight: .bold)
    var minHeight: CGFloat? = 220
    var maxHeight: CGFloat? = nil
    var lineLimit: Int? = nil
    var padding: CGFloat = 24

    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 20)
                .fill(LinearGradient(
                    colors: [leftGradientColor, rightGradientColor],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .opacity(0.7)
            
            // Conditional content: Display asset image if true, text if false
            if isImage {
                Image(question)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 20)) // matches the card curve
                    .padding(8)
            } else {
                Text(question)
                    .font(fontSize)
                    .foregroundStyle(.white)
                    .lineSpacing(4)
                    .lineLimit(lineLimit)
                    .padding(padding)
            }
            
            // 3. Locked Overlay Cover
            if !isSolved {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.black.opacity(0.7))
                
                Image(systemName: "lock.fill")
                    .font(.title2)
                    .foregroundStyle(.white.opacity(0.9))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: minHeight, maxHeight: maxHeight)
    }
}
