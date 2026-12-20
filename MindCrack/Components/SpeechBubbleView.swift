//
//  HintBubble.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 6/9/2026.
//

import SwiftUI

struct SpeechBubbleShape: Shape {
    var cornerRadius: CGFloat = 20
    var tailWidth: CGFloat = 20
    var tailHeight: CGFloat = 24

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let bubbleWidth = rect.width - tailWidth
        
        // Rounded card area
        let bubbleRect = CGRect(x: 0, y: 0, width: bubbleWidth, height: rect.height)
        path.addRoundedRect(in: bubbleRect, cornerSize: CGSize(width: cornerRadius, height: cornerRadius))
        
        // Right tail pointing to mascot
        let tailStartY = (rect.height - tailHeight) / 2
        path.move(to: CGPoint(x: bubbleWidth, y: tailStartY))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height / 2))
        path.addLine(to: CGPoint(x: bubbleWidth, y: tailStartY + tailHeight))
        path.closeSubpath()
        
        return path
    }
}
