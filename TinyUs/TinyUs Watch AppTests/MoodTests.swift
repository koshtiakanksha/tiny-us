//
//  MoodTests.swift
//  TinyUs Watch AppTests
//

import Testing
import UIKit
@testable import TinyUs_Watch_App

struct MoodTests {
    @Test func everyMoodHasAllItsPictures() {
        for mood in Mood.allCases {
            for frame in 0..<Mood.frameCount {
                #expect(UIImage(named: mood.picture(frame)) != nil, "\(mood) \(frame) is missing")
            }
        }
    }

    @Test func allMoodsShowBeforeAnyRepeats() {
        // The order is random, so try many times.
        for _ in 0..<200 {
            var bag = MoodBag()
            let first = (0..<8).map { _ in bag.next() }
            let second = (0..<8).map { _ in bag.next() }
            #expect(Set(first).count == 8)
            #expect(Set(second).count == 8)
            #expect(first.last != second.first, "the same mood came twice in a row")
        }
    }

    @Test func sheRestsAfterPlaying() async throws {
        let player = Player(frameTime: .milliseconds(1), pauseAtEnd: .milliseconds(1))
        player.play(.funny)
        #expect(player.mood == .funny)
        for _ in 0..<500 where player.mood != nil { try await Task.sleep(for: .milliseconds(10)) }
        #expect(player.mood == nil)
    }

    @Test func aNewTapReplacesTheOldMood() async throws {
        let player = Player(frameTime: .milliseconds(20), pauseAtEnd: .milliseconds(1))
        player.play(.funny)
        try await Task.sleep(for: .milliseconds(50))
        player.play(.treat)
        for _ in 0..<5 {
            try await Task.sleep(for: .milliseconds(20))
            #expect(player.moodPicture.contains("treat"))
        }
    }
}
