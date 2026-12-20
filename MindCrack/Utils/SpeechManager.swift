////
////  SpeechManager.swift
////  MindCrack
////
////  Created by IHEB DEBBECH on 17/11/2026.
////
//
//  SpeechManager.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 17/11/2026.
//
import AVFoundation
import KokoroTTS
import Observation

@Observable
final class SpeechManager {
    static let shared = SpeechManager()

    private static let modelId = "aufklarer/Kokoro-82M-CoreML-INT8"

    @ObservationIgnored private let engine = AVAudioEngine()
    @ObservationIgnored private let playerNode = AVAudioPlayerNode()
    @ObservationIgnored private let sampleRate: Double = 24_000
    @ObservationIgnored private var isEngineAttached = false
    @ObservationIgnored private var isSessionConfigured = false
    @ObservationIgnored private var isLoading = false

    var tts: KokoroTTSModel?
    var isSpeaking = false

    var isModelReady: Bool { tts != nil }

    private init() {
        configureEngine()
    }

    private func configureEngine() {
        guard !isEngineAttached else { return }
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        engine.attach(playerNode)
        engine.connect(playerNode, to: engine.mainMixerNode, format: format)
        isEngineAttached = true
    }

    // MARK: - Model loading

    /// Loads the model from the on-disk cache first (no network).
    /// If the cache is empty, downloads it only when `allowDownload` is true.
    /// When the model is ready, starts rendering the current + next puzzle speeches.
    func load(allowDownload: Bool = true) async throws {
        guard tts == nil, !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        let start = Date()
        let id = Self.modelId

        let model = try await Task.detached(priority: .userInitiated) { () -> KokoroTTSModel in
            let progress: (Double, String) -> Void = { p, message in
                let t = Date().timeIntervalSince(start)
                print(String(format: "[%.1fs] %3.0f%% %@", t, p * 100, message))
            }

            do {
                return try await KokoroTTSModel.fromPretrained(
                    modelId: id,
                    offlineMode: true,
                    progressHandler: progress
                )
            } catch {
                print("⚠️ Cached load failed: \(error)")
                guard allowDownload else { throw error }
                return try await KokoroTTSModel.fromPretrained(
                    modelId: id,
                    progressHandler: progress
                )
            }
        }.value

        await MainActor.run {
            self.tts = model
            print(String(format: "✅ Kokoro ready in %.1fs", Date().timeIntervalSince(start)))
            PuzzleManager.shared.renderCurrentAndNext()
        }
    }

    // MARK: - Rendering (one clip at a time; PuzzleManager serializes the calls)

    func prepareSpeech(text: String) async throws -> AVAudioPCMBuffer? {
        guard let model = tts, !text.isEmpty else { return nil }
        let voice = AppLanguage.current == .english ? "af_heart" : "ff_siwis"
        let t0 = Date()
        let samples: [Float] = try await Task.detached(priority: .utility) {
            
            try  model.synthesize(text: text, voice: voice)
        }.value
        print(String(format: "🎙 rendered %d chars in %.1fs", text.count, Date().timeIntervalSince(t0)))

        guard !samples.isEmpty else { return nil }

        return await Task.detached(priority: .utility) { [sampleRate] in
            await Self.makePCMBuffer(samples: samples, sampleRate: sampleRate)
        }.value
    }

    private static func makePCMBuffer(samples: [Float], sampleRate: Double) -> AVAudioPCMBuffer? {
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let frameCount = AVAudioFrameCount(samples.count)

        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        buffer.frameLength = frameCount

        if let channelData = buffer.floatChannelData?[0] {
            samples.withUnsafeBufferPointer { ptr in
                guard let base = ptr.baseAddress else { return }
                channelData.update(from: base, count: samples.count)
            }
        }
        return buffer
    }

    // MARK: - Playback

    func playSpeech(buffer: AVAudioPCMBuffer?) async throws {
        guard let buffer else { return }

        try await Task.detached(priority: .userInitiated) { [weak self] in
            guard let self else { return }
            try await self.ensureAudioEngineStarted()
        }.value

        await MainActor.run {
            self.playerNode.stop()
            self.isSpeaking = true
            self.playerNode.scheduleBuffer(buffer, completionCallbackType: .dataPlayedBack) { [weak self] _ in
                Task { @MainActor in
                    self?.isSpeaking = false
                    self?.shutDownEngineIfIdle()
                }
            }
            self.playerNode.play()
        }
    }
    
    @MainActor
    private func shutDownEngineIfIdle() {
        guard !playerNode.isPlaying else { return }
        engine.stop()
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        isSessionConfigured = false   // ensureAudioEngineStarted() will set it up again
    }
    
    private func ensureAudioEngineStarted() throws {
        if !isSessionConfigured {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            isSessionConfigured = true
        }

        if !engine.isRunning {
            try engine.start()
        }
    }

    func stop() {
        playerNode.stop()
        isSpeaking = false
    }
}
