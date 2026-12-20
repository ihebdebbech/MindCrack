//
//  PuzzleManager.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 9/8/2026.
//
//
//  PuzzleManager.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 9/8/2026.
//

import AVFoundation
import Foundation



@Observable
final class PuzzleManager {
    static let shared = PuzzleManager()

    var puzzles: [Puzzle] = []
    var categories: [Category] = []
    var isLoaded = false
    var lastPuzzleID: Int

    var solvedQuestionIDs: Set<Int> = [] {
        didSet {
            guard !isInitializing else { return }
            if let encoded = try? JSONEncoder().encode(solvedQuestionIDs) {
                UserDefaults.standard.set(encoded, forKey: Keys.solvedQuestionIDs)
            }
        }
    }

    private let lastPuzzleKey = "saved_last_puzzle_id"
    private var isInitializing = true

    // MARK: Speech rendering state (not observed by SwiftUI)
    @ObservationIgnored fileprivate var audioCache: [String: AVAudioPCMBuffer] = [:]
    @ObservationIgnored fileprivate var inFlight: [String: Task<AVAudioPCMBuffer?, Never>] = [:]
    @ObservationIgnored fileprivate var renderTail: Task<Void, Never>?
    @ObservationIgnored fileprivate var renderGeneration = 0

    init() {
//        #if DEBUG
        UserDefaults.standard.set(0, forKey: lastPuzzleKey)
//        #endif

        let savedID = UserDefaults.standard.integer(forKey: lastPuzzleKey)
        self.lastPuzzleID = savedID == 0 ? 1 : savedID

        if let data = UserDefaults.standard.data(forKey: Keys.solvedQuestionIDs),
           let decodedSet = try? JSONDecoder().decode(Set<Int>.self, from: data) {
            self.solvedQuestionIDs = decodedSet
        }

        self.isInitializing = false
    }

    // Non-optional so callers don't need optional handling; falls back safely before load completes
    var currentResumePuzzle: Puzzle {
        if let match = puzzles.first(where: { $0.id == lastPuzzleID }) {
            return match
        }
        if let first = puzzles.first {
            return first
        }
        return Puzzle.placeholder
    }

    func isSolved(_ questionID: Int) -> Bool {
        solvedQuestionIDs.contains(questionID)
    }

    // Marks a question as solved.
    // - Parameter questionID: The unique ID of the question solved.
    // - Returns: `true` if newly marked solved, `false` if already solved.
    @discardableResult
    func markAsSolved(_ questionID: Int) -> Bool {
        guard !solvedQuestionIDs.contains(questionID) else { return false }
        solvedQuestionIDs.insert(questionID)
        return true
    }

    func saveProgress(puzzleID: Int) {
        self.lastPuzzleID = puzzleID
        UserDefaults.standard.set(puzzleID, forKey: lastPuzzleKey)
    }

    func nextPuzzle(after currentID: Int) -> Puzzle? {
        guard let currentIndex = puzzles.firstIndex(where: { $0.id == currentID }),
              currentIndex + 1 < puzzles.count else {
            return nil // Finished all puzzles!
        }

        let nextPuzzle = puzzles[currentIndex + 1]
        saveProgress(puzzleID: nextPuzzle.id)
        return nextPuzzle
    }

    /// Same as `nextPuzzle(after:)` but does NOT save progress.
    func peekNextPuzzle(after id: Int) -> Puzzle? {
        guard let i = puzzles.firstIndex(where: { $0.id == id }),
              i + 1 < puzzles.count else { return nil }
        return puzzles[i + 1]
    }

    func categorySolvedQuestionsCount(for category: Category) -> Int {
        puzzles.reduce(0) { count, puzzle in
            count + (puzzle.category.id == category.id && isSolved(puzzle.id) ? 1 : 0)
        }
    }

    @MainActor
    func loadDataAsync() async {
        guard !isLoaded else { return }

        let result: (categories: [Category], puzzles: [Puzzle])? = await Task.detached(priority: .userInitiated) {
            let decoder = JSONDecoder()

            // 1. Load Categories
            guard let categoriesURL = Bundle.main.url(forResource: "categories", withExtension: "json") else {
                print("❌ Failed to find categories.json in main bundle.")
                return nil
            }

            let loadedCategories: [Category]
            do {
                let categoriesData = try Data(contentsOf: categoriesURL)
                let categoryResponse = try await decoder.decode(CategoryResponse.self, from: categoriesData)
                loadedCategories = categoryResponse.categories
            } catch {
                print("❌ Error decoding categories.json: \(error)")
                return nil
            }

            // 2. Load Raw Puzzle DTOs
            guard let puzzlesURL = await Bundle.main.url(forResource: AppLanguage.puzzleFileName, withExtension: "json") else {
                print("❌ Failed to find puzzles.json in main bundle.")
                return nil
            }

            let puzzleDTOs: [PuzzleDTO]
            do {
                let puzzlesData = try Data(contentsOf: puzzlesURL)
                let puzzleResponse = try decoder.decode(PuzzleResponseDTO.self, from: puzzlesData)
                puzzleDTOs = puzzleResponse.puzzles
            } catch {
                print("❌ Error decoding puzzles.json: \(error)")
                return nil
            }

            // O(1) lookup map instead of scanning categories repeatedly
            let categoryByLowerName = Dictionary(
                uniqueKeysWithValues: loadedCategories.map { ($0.categoryName.lowercased(), $0) }
            )

            // 3. Map DTOs -> Domain Models (Puzzle)
            let mappedPuzzles: [Puzzle] = puzzleDTOs.compactMap { dto in
                guard let matchedCategory = categoryByLowerName[dto.category.lowercased()] else {
                    print("⚠️ Warning: Category '\(dto.category)' for puzzle ID \(dto.id) not found in categories list.")
                    return nil
                }

                guard let difficulty = Difficulty(rawValue: dto.difficulty) else {
                    print("⚠️ Warning: Invalid difficulty '\(dto.difficulty)' for puzzle ID \(dto.id).")
                    return nil
                }

                guard let questionType = QuestionType(rawValue: dto.questionType) else {
                    print("⚠️ Warning: Invalid questionType '\(dto.questionType)' for puzzle ID \(dto.id).")
                    return nil
                }

                return Puzzle(
                    id: dto.id,
                    category: matchedCategory,
                    title: dto.title,
                    difficulty: difficulty,
                    questionType: questionType,
                    question: dto.question,
                    correctAnswer: dto.correctAnswer,
                    knownWrongAnswers: dto.knownWrongAnswers,
                    hint: dto.hint,
                    explanation: dto.explanation,
                    options: dto.options
                )
            }

            return (loadedCategories, mappedPuzzles)
        }.value

        guard let result else { return }

        self.categories = result.categories
        self.puzzles = result.puzzles
//        self.isLoaded = true
        print("✅ Successfully loaded \(categories.count) categories and \(puzzles.count) domain puzzles.")

        // The model may have finished loading before the puzzles did.
        if SpeechManager.shared.isModelReady {
            renderCurrentAndNext()
        }
    }
}

// MARK: - Speech rendering
//
// One clip is synthesized at a time (the Neural Engine is shared), in the order queued.
// Clips are cached by their text, so a tap can never play the wrong clip.

extension PuzzleManager {

    // 1. Call once, right after the model finishes loading.
    //    Current explanation + hints, then next explanation + hints. Nothing else.
    @MainActor
    func renderCurrentAndNext(from puzzle: Puzzle? = nil) {
        let current = puzzle ?? currentResumePuzzle
        guard current.id != 0 else { return }          // puzzles not loaded yet
        queueSpeeches(for: current)
        renderNext(after: current)
    }

    // 2. Next question only (explanation first, then hints).
    @MainActor
    func renderNext(after puzzle: Puzzle) {
        guard let next = peekNextPuzzle(after: puzzle.id) else { return }
        queueSpeeches(for: next)
    }

    // 3. Call from the view model's reset().
    //    - Current first hint not ready: cancel queued work, render current + next.
    //    - Current first hint ready: keep the queue, only render the next question.
    @MainActor
    func prepareSpeeches(for puzzle: Puzzle) {
        guard puzzle.id != 0 else { return }

        trimCache(keeping: [puzzle, peekNextPuzzle(after: puzzle.id)].compactMap { $0 })

        let probe = puzzle.hint.first(where: { !$0.isEmpty }) ?? puzzle.explanation
        if probe.isEmpty || hasSpeech(probe) {
            renderNext(after: puzzle)
        } else {
            cancelPendingRenders()
            renderCurrentAndNext(from: puzzle)
        }
    }

    /// Drops queued clips that haven't started. A clip already being
    /// synthesized can't be stopped; it finishes and is cached.
    @MainActor
    func cancelPendingRenders() {
        renderGeneration += 1
        inFlight.removeAll()
    }

    @MainActor
    func hasSpeech(_ text: String) -> Bool {
        audioCache[Self.clean(text)] != nil
    }

    /// Plays the clip for `text`, waiting for it if it's still rendering.
    /// `shouldPlay` is checked after the wait, so a late clip never plays
    /// over a bubble that was dismissed or replaced.
    @MainActor
    func playSpeech(_ text: String, shouldPlay: @MainActor () -> Bool = { true }) async {
        let key = Self.clean(text)
        guard !key.isEmpty else { return }

        let buffer: AVAudioPCMBuffer?
        if let cached = audioCache[key] {
            buffer = cached
        } else if let task = inFlight[key] {
            buffer = await task.value
        } else {
            renderSpeech(key)                      // wasn't queued yet: queue it now
            buffer = await inFlight[key]?.value
        }

        guard let buffer, shouldPlay() else { return }
        try? await SpeechManager.shared.playSpeech(buffer: buffer)
    }

    // MARK: Internals

    @MainActor
    private func queueSpeeches(for puzzle: Puzzle) {
        renderSpeech(puzzle.explanation)               // explanation first
        puzzle.hint.forEach(renderSpeech)              // then hints in order
    }

    @MainActor
    private func renderSpeech(_ text: String) {
        let key = Self.clean(text)
        guard !key.isEmpty,
              audioCache[key] == nil,
              inFlight[key] == nil,
              SpeechManager.shared.isModelReady else { return }   // never cache a failure

        let previous = renderTail
        let generation = renderGeneration

        let task = Task { @MainActor () -> AVAudioPCMBuffer? in
            _ = await previous?.value                                      // wait for the clip before us
            guard generation == self.renderGeneration else { return nil }  // cancelled while queued
            if let cached = self.audioCache[key] { return cached }         // finished while we waited

            let buffer = try? await SpeechManager.shared.prepareSpeech(text: key)
            if let buffer { self.audioCache[key] = buffer }
            if generation == self.renderGeneration { self.inFlight[key] = nil }
            return buffer
        }
        inFlight[key] = task
        renderTail = Task { _ = await task.value }
    }

    /// Keeps memory bounded: only the given puzzles' clips stay cached.
    @MainActor
    private func trimCache(keeping puzzles: [Puzzle]) {
        var keep = Set<String>()
        for p in puzzles {
            keep.insert(Self.clean(p.explanation))
            p.hint.forEach { keep.insert(Self.clean($0)) }
        }
        audioCache = audioCache.filter { keep.contains($0.key) }
    }

    private static func clean(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

extension Puzzle {
    static let placeholder = Puzzle(
        id: 0,
        category: Category(id: 0, categoryName: "General", categoryIcon: "", categoryColor1: "", categoryColor2: ""), // match your Category init
        title: "Loading...",
        difficulty: .easy,                                // match your Difficulty cases
        questionType: .multipleChoice,                  // match your QuestionType cases
        question: "Preparing your next riddle...",
        correctAnswer: "",
        knownWrongAnswers: [],
        hint: [""],
        explanation: "",
        options: nil
    )
}
