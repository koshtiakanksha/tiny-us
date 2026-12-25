//
//  Player.swift
//  TinyUs Watch App
//
//  Decides which page of the flip book shows right now, 120 ms a page.
//  When a book ends, she goes back to the still picture of her activity.
//

import Observation
import SwiftUI

@Observable
final class Player {
    private(set) var activity: Activity
    /// The mood being played, or nil.
    private(set) var mood: Mood?
    /// The current page. Hidden while she is still.
    private(set) var page: Page
    private(set) var isPlaying = false

    /// How she looks when nothing is playing.
    var stillPage: Page { character.book(for: activity).still }

    private let character: any TinyCharacter
    private let store: ActivityStore
    private let pageTime: Duration
    private let settleTime: Duration
    private var bag = MoodBag()
    private var playing: Task<Void, Never>?

    init(
        character: any TinyCharacter = StickerCharacter(),
        store: ActivityStore = ActivityStore(),
        pageTime: Duration = .milliseconds(120),
        settleTime: Duration = .milliseconds(600)
    ) {
        self.character = character
        self.store = store
        self.pageTime = pageTime
        self.settleTime = settleTime
        let saved = store.load()
        activity = saved
        page = character.book(for: saved).still
    }

    func playActivity() {
        mood = nil
        play(character.book(for: activity))
    }

    func playNextMood() {
        let next = bag.next()
        mood = next
        play(character.book(for: next))
    }

    /// Called at every click of the crown. She changes at once, but the choice
    /// is only saved and played when the crown has stopped for a moment.
    func turn(to new: Activity) {
        guard new != activity else { return }
        playing?.cancel()
        mood = nil
        isPlaying = false
        activity = new
        playing = Task {
            guard (try? await Task.sleep(for: settleTime)) != nil else { return }
            store.save(new)
            playActivity()
        }
    }

    private func play(_ book: FlipBook) {
        // Something new replaces whatever was playing.
        playing?.cancel()
        guard let first = book.pages.first else {
            isPlaying = false
            return
        }
        page = first
        isPlaying = true
        playing = Task {
            do {
                for _ in 0..<book.times {
                    for next in book.pages {
                        page = next
                        try await Task.sleep(for: pageTime)
                    }
                }
                page = book.still
                try await Task.sleep(for: settleTime)
                // A soft fade back, so nothing changes with a jump.
                withAnimation(.easeInOut(duration: 0.4)) {
                    isPlaying = false
                    mood = nil
                }
            } catch {
                // Cancelled, because something new is already playing.
            }
        }
    }
}
