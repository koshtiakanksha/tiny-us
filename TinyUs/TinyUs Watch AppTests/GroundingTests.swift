//
//  GroundingTests.swift
//  TinyUs Watch AppTests
//

import SwiftUI
import Testing
@testable import TinyUs_Watch_App

struct GroundingTests {
    @Test func countsDownThroughEverySenseThenEnds() {
        var grounding = Grounding()
        var lines: [String] = []
        while !grounding.isFinished {
            lines.append(grounding.words)
            grounding.next()
        }
        #expect(lines == [
            "5 things\nyou can see", "4 things\nyou can touch", "3 things\nyou can hear",
            "2 things\nyou can smell", "1 thing\nyou can taste",
        ])
        #expect(grounding.progress == 1)
        let end = grounding
        grounding.next()
        #expect(grounding == end, "extra taps do nothing")
    }

    @Test func wristDownShowsNothing() throws {
        func picture(_ done: Int, isAwake: Bool) throws -> Data {
            var grounding = Grounding()
            for _ in 0..<done { grounding.next() }
            // On top of the app's background, like on the watch.
            let view = ZStack {
                Color.night
                GroundingView(
                    grounding: .constant(grounding), page: .sticker("Stickers/did-it-0"), isAwake: isAwake
                ) {}
            }
            .frame(width: 187, height: 223)
            return try #require(ImageRenderer(content: view).uiImage?.pngData())
        }
        let empty = try #require(ImageRenderer(content: Color.night.frame(width: 187, height: 223)).uiImage?.pngData())
        for done in 0...5 {
            #expect(try picture(done, isAwake: true) != empty)
            #expect(try picture(done, isAwake: false) == empty)
        }
    }
}
