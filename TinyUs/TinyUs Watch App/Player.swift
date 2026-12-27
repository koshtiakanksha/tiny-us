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
    /// The little thing she does while hanging out, or nil.
    private(set) var moment: Moment?
    private var moments = Bag(Moment.allCases)
    /// The current page. Hidden while she is still.
    private(set) var page: Page
    private(set) var isPlaying = false
    /// Follows the watch's Reduce Motion setting.
    var reduceMotion = false

    /// How she looks when nothing is playing.
    var stillPage: Page { (moment.map(character.book(for:)) ?? character.book(for: activity)).still }

    private var character: any TinyCharacter
    private let store: ActivityStore
    private let pageTime: Duration
    private let settleTime: Duration
    private var bag = Bag(Mood.allCases)
    private var playing: Task<Void, Never>?
    /// The crown moved, but the choice isn't saved yet.
    private var isTurning = false
    /// What the crown is on now. Nil is her own day.
    private var choice: Activity?
    /// The last news, for going back to her own day.
    private var movement = Movement.none
    private var phoneNews: PhoneNews?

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
        // Something you picked less than an hour ago, or else what your day says.
        let saved = MyDay.load(from: store.defaults).activity(at: .now, pick: store.pick())
        activity = saved
        page = character.book(for: saved).still
    }

    func playActivity() {
        mood = nil
        if reduceMotion { return stop() }
        play(character.book(for: activity))
    }

    /// Your day goes on, and she changes by herself. What you picked stays saved,
    /// so she can go back to it. A mood or a turning crown is left alone.
    func follow(moving: Movement = .none, phone: PhoneNews? = nil, at now: Date = .now) {
        movement = moving
        phoneNews = phone
        let day = MyDay.load(from: store.defaults)
        let new = day.activity(at: now, moving: moving, phone: phone, pick: store.pick(at: now))
        guard new != activity, mood == nil, !isTurning else { return }
        playing?.cancel()
        isPlaying = false
        moment = nil
        activity = new
        page = stillPage
        playActivity()
    }

    /// Something else each time, but only when nothing else is going on.
    func startMoment() {
        guard activity == .hangingOut, mood == nil, !isTurning else { return }
        let next = moments.next()
        moment = next
        play(character.book(for: next))
        if !isPlaying { page = stillPage }
    }

    func endMoment() {
        guard moment != nil, mood == nil else { return }
        moment = nil
        if !isPlaying { page = stillPage }
    }

    /// Stickers or avatar, with or without headphones. She changes at once and
    /// keeps her activity.
    func become(_ new: any TinyCharacter) {
        keepTurn()
        playing?.cancel()
        mood = nil
        isPlaying = false
        character = new
        page = stillPage
    }

    func playNextMood() {
        keepTurn()
        let next = bag.next()
        mood = next
        play(character.book(for: next))
    }

    /// Everything stops at once, for example when the wrist goes down.
    func stop() {
        playing?.cancel()
        mood = nil
        isPlaying = false
        keepTurn()
    }

    /// If the crown had only just stopped, keep that choice too.
    private func keepTurn() {
        guard isTurning else { return }
        isTurning = false
        if let choice { store.save(choice) } else { store.clear() }
    }

    /// Called at every click of the crown. She changes at once, but the choice
    /// is only saved and played when the crown has stopped for a moment.
    /// Nil goes back to her own day.
    func turn(to choice: Activity?) {
        let new = choice ?? MyDay.load(from: store.defaults).activity(at: .now, moving: movement, phone: phoneNews)
        guard new != activity else { return }
        playing?.cancel()
        mood = nil
        isPlaying = false
        moment = nil
        activity = new
        page = stillPage
        self.choice = choice
        isTurning = true
        playing = Task {
            guard (try? await Task.sleep(for: settleTime)) != nil else { return }
            keepTurn()
            playActivity()
        }
    }

    private func play(_ book: FlipBook) {
        // Something new replaces whatever was playing.
        playing?.cancel()
        let pages = reduceMotion ? [book.onlyPage] : book.pages
        let times = reduceMotion ? 1 : book.times
        let end = reduceMotion ? book.onlyPage : book.still
        // One still picture needs longer than one page of an animation.
        let time = reduceMotion ? pageTime * 12 : pageTime
        guard let first = pages.first else {
            isPlaying = false
            return
        }
        page = first
        isPlaying = true
        playing = Task {
            do {
                for _ in 0..<times {
                    for next in pages {
                        // Stopped before it even began: then don't touch the page.
                        try Task.checkCancellation()
                        page = next
                        try await Task.sleep(for: time)
                    }
                }
                page = end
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
