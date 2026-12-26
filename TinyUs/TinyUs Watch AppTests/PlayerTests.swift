//
//  PlayerTests.swift
//  TinyUs Watch AppTests
//

import Foundation
import Testing
import UIKit
@testable import TinyUs_Watch_App

struct PlayerTests {
    /// A separate, empty notebook for each test, so tests never touch real choices.
    private func emptyStore() -> ActivityStore {
        ActivityStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!)
    }

    private func quickPlayer(_ store: ActivityStore) -> Player {
        Player(store: store, pageTime: .milliseconds(1), settleTime: .milliseconds(50))
    }

    private func wait(until done: () -> Bool) async throws {
        for _ in 0..<500 where !done() { try await Task.sleep(for: .milliseconds(10)) }
        #expect(done())
    }

    @Test func remembersEveryActivity() {
        let store = emptyStore()
        #expect(store.load() == .resting)
        for activity in Activity.allCases {
            store.save(activity)
            #expect(store.load() == activity)
        }
    }

    @Test func aStrangeSavedValueIsSafe() {
        let store = emptyStore()
        store.defaults.set("flying", forKey: "activity")
        #expect(store.load() == .resting)
    }

    @Test func everyActivityHasItsPictures() {
        for activity in Activity.allCases {
            let book = StickerCharacter().book(for: activity)
            for page in book.pages + [book.still] {
                let name: String
                switch page {
                case .sticker(let sticker), .stickerAtDesk(let sticker, _): name = sticker
                case .avatar, .avatarAtDesk: continue
                }
                #expect(UIImage(named: name) != nil, "\(activity): \(name) is missing")
            }
        }
    }

    @Test func turningPastAnActivityDoesNotSaveIt() async throws {
        let store = emptyStore()
        let player = quickPlayer(store)
        player.turn(to: .eating)
        player.turn(to: .walking)
        #expect(player.activity == .walking)
        #expect(store.load() == .resting, "saved before the crown stopped")
        try await wait { store.load() == .walking }
    }

    @Test func aMoodEndsBackAtHerActivity() async throws {
        let store = emptyStore()
        store.save(.studying)
        let player = quickPlayer(store)
        player.playNextMood()
        #expect(player.mood != nil)
        #expect(player.isPlaying)
        try await wait { !player.isPlaying }
        #expect(player.mood == nil)
        #expect(player.stillPage == StickerCharacter().book(for: .studying).still)
        #expect(store.load() == .studying)
    }

    @Test func turningTheCrownStopsAMood() {
        let player = quickPlayer(emptyStore())
        player.playNextMood()
        player.turn(to: .breathing)
        #expect(player.mood == nil)
        #expect(!player.isPlaying)
    }

    @Test func wristDownStopsEverythingAndKeepsTheChoice() async throws {
        let store = emptyStore()
        let player = quickPlayer(store)
        player.playNextMood()
        player.stop()
        #expect(!player.isPlaying)
        #expect(player.mood == nil)

        // The wrist drops right after turning the crown.
        player.turn(to: .eating)
        player.stop()
        #expect(store.load() == .eating)
        let page = player.page
        try await Task.sleep(for: .milliseconds(200))
        #expect(!player.isPlaying, "started again by itself")
        #expect(player.page == page)
    }

    @Test func reduceMotionShowsOnePictureOnly() async throws {
        let player = quickPlayer(emptyStore())
        player.reduceMotion = true
        player.playActivity()
        #expect(!player.isPlaying)

        player.playNextMood()
        let mood = try #require(player.mood)
        let only = Page.sticker(mood.picture(mood.bestFrame))
        for _ in 0..<200 where player.isPlaying {
            #expect(player.page == only)
            try await Task.sleep(for: .milliseconds(5))
        }
        #expect(!player.isPlaying)
    }

    @Test func theWatchFaceOnlyUpdatesOnRealChanges() {
        var updates = 0
        let store = ActivityStore(defaults: emptyStore().defaults) { updates += 1 }
        store.save(.eating)
        store.save(.eating)
        #expect(updates == 1)
        store.save(.walking)
        #expect(updates == 2)
    }
}
