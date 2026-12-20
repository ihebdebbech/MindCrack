import SwiftUI

// MARK: - Main Screen View
struct ContentView: View {

    
    var body: some View {
        HomeView()
    }
}

// MARK: - Category Card Component


// MARK: - Subtle Background Dot Pattern
//struct DotTileExporter: View {
//    var body: some View {
//        Button("Export Dot Tile") {
//            let tile = Canvas { context, size in
//                let rect = CGRect(x: 9.25, y: 9.25, width: 1.5, height: 1.5)
//                context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.3)))
//            }
//            .frame(width: 20, height: 20)
//
//            let renderer = ImageRenderer(content: tile)
//            renderer.scale = 3 // export at @3x
//
//            if let uiImage = renderer.uiImage,
//               let data = uiImage.pngData() {
//                let url = FileManager.default.temporaryDirectory.appendingPathComponent("dotsTile.png")
//                try? data.write(to: url)
//                print("Saved to: \(url)")
//            }
//        }
//    }
//}
#Preview {
    ContentView()
}
