//////
//////  LLMModelManager.swift
//////  MindCrack
//////
//////  Created by IHEB DEBBECH on 21/8/2026.
//////
////
//
//
//import LocalLLMClient
//import LocalLLMClientLlama
//import LocalLLMClientUtility
//
//// Download the model (e.g., Gemma 3)
//import SwiftUI
//import LocalLLMClient
//import LocalLLMClientLlama
//import LocalLLMClientUtility
//
//@MainActor
//@Observable
//class LLMManager {
//    // UI State Properties
//    var generatedText: String = ""
//    var downloadProgress: Double = 0.0
//    var statusMessage: String = "Idle"
//    var isProcessing: Bool = false
//    
//    private var client: LlamaClient?
//    private let ggufName = "Qwen3.5-0.8B-UD-Q6_K_XL.gguf"
//    
//    /// Call this function from your SwiftUI View button or .task modifier
//    func generateStory() async {
//        isProcessing = true
//        generatedText = ""
//        
//        do {
//            // 1. Download Model (if not already downloaded)
////            statusMessage = "Downloading model..."
////            let downloader = FileDownloader(source: .huggingFace(
////                id: "lmstudio-community/gemma-3-4B-it-qat-GGUF",
////                globs: [ggufName]
////            ))
////            
////            try await downloader.download { [weak self] progress in
////                Task { @MainActor in
////                    self?.downloadProgress = progress
////                }
////            }
//            guard let bundleModelURL = Bundle.main.url(forResource: "Qwen3.5-0.8B-UD-Q6_K_XL", withExtension: "gguf") else {
//                fatalError("Model file not found in app bundle.")
//            }
//            
//            // 2. Initialize LLM Client
//            statusMessage = "Loading model into memory..."
////            let modelURL = downloader.destination.appending(component: ggufName)
//            
//            if client == nil {
//                client = try await LocalLLMClient.llama(
//                    url: bundleModelURL,
//                    parameter: .init(
//                        context: 4096,
//                        temperature: 0,
//                        topK: 40,
//                        topP: 0.9,
//                        options: .init(responseFormat: .json)
//                    )
//                )
//            }
//            
//            // 3. Prepare Prompt
//            statusMessage = "Generating..."
//            let systemPrompt = """
//            You are a strict, objective riddle judge. Compare the intent of the player's answer against the official solution and the known wrong answers. Reply with exactly one word: CORRECT or WRONG.
//
//            Examples:
//            Official Solution: A shadow has no weight or substance.
//            Known Wrong Answers: a ghost; nothing; air; my reflection
//            Player's Answer: it's fake
//            Verdict: WRONG
//
//            Official Solution: A shadow has no weight or substance.
//            Known Wrong Answers: a ghost; nothing; air; my reflection
//            Player's Answer: a shadow, since it isn't a physical object
//            Verdict: CORRECT
//
//            Official Solution: Survivors are alive, so you do not bury living people.
//            Known Wrong Answers: France; on earth; Germany; anywhere; in a cemetery
//            Player's Answer: France
//            Verdict: WRONG
//            """
//            
//            let userPrompt = """
//            Riddle: A plane crashes on the border between France and Germany. Where do they bury the survivors?
//            Official Solution: Survivors are alive, so you do not bury living people.
//            Known Wrong Answers: France; on earth; Germany; on the border; anywhere; in a cemetery; they are dead; kill them; I don't care.
//            Player's Answer: In france
//            """
//
//            let input = LLMInput.chat([
//                .system(systemPrompt),
//                .user(userPrompt)
//            ])
//            // 4. Stream Results
//            guard let client = client else { return }
//            for try await textChunk in try await client.textStream(from: input) {
//                self.generatedText += textChunk
//            }
//            
//            statusMessage = "Completed"
//        } catch {
//            statusMessage = "Error: \(error.localizedDescription)"
//        }
//        
//        isProcessing = false
//    }
//}
////import Foundation
////import Foundation
////import LiteRTLMSwift
////import Combine
////
////@MainActor
////class LLMModelManager: ObservableObject {
////    @Published var responseText: String = ""
////    @Published var isLoading: Bool = false
////    @Published var errorMessage: String?
////
////    func test() async {
////        await MainActor.run {
////            self.isLoading = true
////            self.errorMessage = nil
////            self.responseText = "Loading model..."
////        }
////
////        guard let modelURL = Bundle.main.url(
////            forResource: "gemma3-1b-it-int4",
////            withExtension: "litertlm"
////        ) else {
////            await MainActor.run {
////                self.isLoading = false
////                self.errorMessage = "❌ Model file missing from Copy Bundle Resources!"
////            }
////            return
////        }
////
////        do {
////            // 1. Pass modelURL.path (String) to engine
//////            let engine = LiteRTLMEngine(modelPath: modelURL)
////            let engine = LiteRTLMEngine(
////                modelPath: modelURL
////            )
////            await MainActor.run { self.responseText = "Initializing engine (~5-10s)..." }
////            try await engine.load()
////            
////            await MainActor.run { self.responseText = "Generating response..." }
////            
////            let riddleQuestion = "A plane crashes on the border between France and Germany. Where do they bury the survivors?"
////            let correctAnswer = "nowhere"
////            let playerAnswer = "nowhere"
////
////            let prompt = """
////            <start_of_turn>user
////            You are the game master of a puzzle game called MindCrack. Decide if the Player Answer is correct or wrong based on the Correct Answer and the puzzle explanation.
////
////            ### EXAMPLES:
////            Riddle: What gets wetter the more it dries?
////            Correct: A towel
////            Player: towel
////            Verdict: CORRECT
////
////            Riddle: What gets wetter the more it dries?
////            Correct: A towel
////            Player: Water
////            Verdict: WRONG
////
////            Riddle: What has a head and a tail but no body?
////            Correct: A coin
////            Player: A penny or quarter
////            Verdict: CORRECT
////
////            Riddle: What has a head and a tail but no body?
////            Correct: A coin
////            Player: A dog
////            Verdict: WRONG
////
////            ### NOW EVALUATE:
////            Riddle: \(riddleQuestion)
////            Correct Answer: \(correctAnswer)
////            Player Answer: \(playerAnswer)
////            puzzle explanation: survivors are not dead so we can't bury them
////
////            Rules:
////            1. Decide if the Player Answer is correct or wrong based on the Correct Answer and the puzzle explanation.
////            2. End strictly with Verdict: CORRECT or Verdict: WRONG.
////            <end_of_turn>
////            <start_of_turn>model
////            """
////
////            let response = try await engine.generate(
////                prompt: prompt,
////                temperature: 0.0, // Force greedy decoding for strict evaluation
////                maxTokens: 60
////            )
////            // Clean up whitespace or leading/trailing tokens
//////            let result = rawResponse.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
////
////            await MainActor.run {
////                self.responseText = response
////                self.isLoading = false
////            }
////
////        } catch {
////            await MainActor.run {
////                self.errorMessage = "❌ LiteRTLM Error: \(error.localizedDescription)"
////                self.isLoading = false
////            }
////        }
////    }
////}
