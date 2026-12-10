//
//  LessonFeedbackPlayer.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 08/10/2026.
//


import AVFoundation
import UIKit

@MainActor
final class LessonFeedbackPlayer {
    static let shared = LessonFeedbackPlayer()

    private let haptic = UIImpactFeedbackGenerator(style: .light)
    private var correctChime: AVAudioPlayer?
    private var completionChime: AVAudioPlayer?

    private init() {
        if let url = Bundle.main.url(
            forResource: "correct-chime",
            withExtension: "wav"
        ) {
            correctChime = try? AVAudioPlayer(contentsOf: url)
            correctChime?.volume = 0.65
        }

        if let url = Bundle.main.url(
            forResource: "lesson-complete",
            withExtension: "wav"
        ) {
            completionChime = try? AVAudioPlayer(contentsOf: url)
            completionChime?.volume = 0.7
        }
    }

    func prepare() {
        haptic.prepare()
        correctChime?.prepareToPlay()
        completionChime?.prepareToPlay()
    }

    func playCorrect() {
        haptic.impactOccurred(intensity: 0.55)
        haptic.prepare()

        correctChime?.currentTime = 0
        correctChime?.play()
    }

    func playCompletion() {
        correctChime?.stop()
        completionChime?.currentTime = 0
        completionChime?.play()
    }
}
