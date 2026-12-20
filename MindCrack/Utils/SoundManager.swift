//
//  SoundManager.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 7/9/2026.
//
import AVFoundation
final class SoundManager {
    static let shared = SoundManager()
    private var audioPlayer: AVAudioPlayer?
    private var successPlayer: AVAudioPlayer?
        private var failurePlayer: AVAudioPlayer?
    private var isAudioSessionReady = false
    private init() {
            configureAudioSession()
        }
        
        // Configures audio to play even if the physical Silent Switch is turned ON (optional)
        private func configureAudioSession() {
            do {
                try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
                try AVAudioSession.sharedInstance().setActive(true)
                preloadSounds()
                isAudioSessionReady = true
            } catch {
                isAudioSessionReady = false
                print("Failed to set audio session category: \(error.localizedDescription)")
            }
        }
    private func preloadSounds() {
            // Pre-decode and buffer success sound
            if let successURL = Bundle.main.url(forResource: "success2Cut", withExtension: ".mp3") {
                successPlayer = try? AVAudioPlayer(contentsOf: successURL)
                successPlayer?.prepareToPlay() // Preloads hardware audio buffers
            }
            
            // Pre-decode and buffer failure sound
            if let failureURL = Bundle.main.url(forResource: "fail7", withExtension: ".mp3") {
                failurePlayer = try? AVAudioPlayer(contentsOf: failureURL)
                failurePlayer?.prepareToPlay() // Preloads hardware audio buffers
            }
        }
        
        func playSuccess() {
            play(player: successPlayer, soundName: "success2Cut")
        }
        
        func playFailure() {
            play(player: failurePlayer, soundName: "fail7")
        }
    private func play(player: AVAudioPlayer?, soundName: String) {
        if !isAudioSessionReady {
            configureAudioSession()
            // Re-read preloaded player after config completes
            let reloadedPlayer = (soundName == "success2Cut") ? successPlayer : failurePlayer
            reloadedPlayer?.play()
            return
        }
        
        if let player = player {
            if player.isPlaying { player.currentTime = 0 }
            player.play()
        }
    }    // System Sound IDs (Default iOS Feedback Sounds)
//    private let successSystemID: SystemSoundID = 1054 // Tweet / Success chime
//    private let failureSystemID: SystemSoundID = 1053 // Error alert
//    
//    func playSuccess() {
//        AudioServicesPlaySystemSound(successSystemID)
//    }
//    
//    func playFailure() {
//        AudioServicesPlaySystemSound(failureSystemID)
//    }

        
//        func playSuccess() {
//            playSound(named: "success", type: ".mp3")
//        }
//        
//        func playFailure() {
//            playSound(named: "failed", type: ".mp3")
//        }
//    func playSound(named soundName: String, type: String = "wav") {
//            guard let url = Bundle.main.url(forResource: soundName, withExtension: type) else {
//                print("Audio file \(soundName).\(type) not found in bundle.")
//                return
//            }
//            
//            do {
//                audioPlayer = try AVAudioPlayer(contentsOf: url)
//                audioPlayer?.prepareToPlay()
//                audioPlayer?.play()
//            } catch {
//                print("Could not play sound file: \(error.localizedDescription)")
//            }
//        }
}
