import SwiftUI

struct SplashView: View {
    var body: some View {
        VStack(spacing: 16) {
//            Image(systemName: "brain.head.profile")
            Image( "Logo")
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 48)
                .foregroundColor(.white)
                .padding(4)
                .background(Color.white.opacity(0.1))
                .cornerRadius(8)
                .symbolEffect(.pulse)

            Text("MindCrack")
                .font(.largeTitle.bold())

            ProgressView()
                .tint(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Color("DarkBg")
                .ignoresSafeArea()
            DotsView()
                .ignoresSafeArea()
        }
        .task {
                    // Start loading the speech model in the background, but DO NOT block navigation on it
                    Task(priority: .utility) {
                       try? await SpeechManager.shared.load()
                        await PuzzleManager.shared.loadDataAsync()
                        if (SpeechManager.shared.tts != nil) {
                            PuzzleManager.shared.isLoaded = true
                        }
                    }
                }
    }
}
