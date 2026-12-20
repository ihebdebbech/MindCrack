//
//  Doodle.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 16/11/2026.
//

import SwiftUI

/// The two talking clips. Both only use the six doodle_*.png images (add them to Assets.xcassets).
enum DoodleClip {
    case short   // 1 second, two mouth openings
    case long    // 2 seconds, three mouth openings

    static let fps = 24.0

    var duration: Double { self == .short ? 1.0 : 2.0 }

    /// (image name, number of frames at 24 fps)
    private var steps: [(String, Int)] {
        switch self {
        case .short:
            return [("doodle_closed", 2), ("doodle_half", 8), ("doodle_near", 2),
                    ("doodle_wide", 7), ("doodle_smile", 2), ("doodle_closed", 3)]
        case .long:
            return [("doodle_closed", 5), ("doodle_half", 9), ("doodle_near", 2),
                    ("doodle_wide", 8), ("doodle_near", 3), ("doodle_medium", 8),
                    ("doodle_smile", 4), ("doodle_closed", 9)]
        }
    }

    /// One image name per frame.
    var frameNames: [String] {
        steps.flatMap { Array(repeating: $0.0, count: $0.1) }
    }
}

/// Shows the doodle at rest (closed mouth) and plays a clip once each time `trigger` changes.
///
///     @State private var attempts = 0
///     DoodleTalkView(clip: .short, trigger: attempts)
///         .frame(width: 160)
///     Button("Wrong answer") { attempts += 1 }
///
/// Requires iOS 15+ (TimelineView and .task(id:)).
struct DoodleTalkView: View {
    let clip: DoodleClip
    var trigger: Int

    @State private var start: Date?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: start == nil)) { context in
            Image(frameName(at: context.date))
                .resizable()
                .scaledToFit()
        }
        .task(id: trigger) {
            guard trigger > 0, !reduceMotion else { return }
            start = Date()
            try? await Task.sleep(nanoseconds: UInt64(clip.duration * 1_000_000_000))
            start = nil
        }
    }

    private func frameName(at date: Date) -> String {
        guard let start else { return "doodle_animation/doodle_closed" }
        let index = Int(date.timeIntervalSince(start) * DoodleClip.fps)
        let names = clip.frameNames
        return names.indices.contains(index) ? "doodle_animation/"+names[index] : "doodle_animation/doodle_closed"
    }
}

#Preview {
    struct Demo: View {
        @State private var n = 0
        var body: some View {
            VStack {
                DoodleTalkView(clip: .long, trigger: n).frame(width: 200)
                Button("Talk") { n += 1 }
            }
        }
    }
    return Demo()
}
