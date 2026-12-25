//
//  Player.swift
//  TinyUs Watch App
//
//  Decides which picture shows right now. It works like a flip book:
//  9 pictures, 120 ms each, played twice. Then she rests.
//

import Observation
import SwiftUI

@Observable
final class Player {
    /// What she looks like when nothing is playing.
    static let restingPicture = Mood.didIt.picture(0)

    /// The current page of the flip book. Hidden while she is resting.
    private(set) var moodPicture = Player.restingPicture
    /// The mood being played, or nil when she is resting.
    private(set) var mood: Mood?

    private let frameTime: Duration
    private let pauseAtEnd: Duration
    private var bag = MoodBag()
    private var playing: Task<Void, Never>?

    init(frameTime: Duration = .milliseconds(120), pauseAtEnd: Duration = .milliseconds(600)) {
        self.frameTime = frameTime
        self.pauseAtEnd = pauseAtEnd
    }

    func playNextMood() {
        play(bag.next())
    }

    func play(_ mood: Mood, times: Int = 2) {
        // A new tap replaces whatever was playing.
        playing?.cancel()
        moodPicture = mood.picture(0)
        self.mood = mood
        playing = Task {
            do {
                for _ in 0..<times {
                    for frame in 0..<Mood.frameCount {
                        moodPicture = mood.picture(frame)
                        try await Task.sleep(for: frameTime)
                    }
                }
                try await Task.sleep(for: pauseAtEnd)
                // A soft fade back, so her clothes don't change with a jump.
                withAnimation(.easeInOut(duration: 0.4)) {
                    self.mood = nil
                }
            } catch {
                // Cancelled by a new tap, which is already playing. Nothing to do.
            }
        }
    }
}
