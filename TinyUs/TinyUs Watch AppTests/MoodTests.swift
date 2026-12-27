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
            var bag = Bag(Mood.allCases)
            let first = (0..<8).map { _ in bag.next() }
            let second = (0..<8).map { _ in bag.next() }
            #expect(Set(first).count == 8)
            #expect(Set(second).count == 8)
            #expect(first.last != second.first, "the same mood came twice in a row")
        }
    }
}
