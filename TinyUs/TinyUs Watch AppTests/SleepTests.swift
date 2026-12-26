//
//  SleepTests.swift
//  TinyUs Watch AppTests
//

import SwiftUI
import Testing
@testable import TinyUs_Watch_App

struct SleepTests {
    private func notebook() -> UserDefaults { UserDefaults(suiteName: "test-\(UUID().uuidString)")! }

    private func time(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 3, day: day, hour: hour, minute: minute))!
    }

    @Test func thoughtsComeBackInTheMorning() {
        // Saved, and when it should come back.
        for (saved, back) in [
            (time(10, 23), time(11, 5)),          // late evening
            (time(10, 1, 30), time(10, 5)),       // middle of the night
            (time(10, 4, 30), time(10, 7, 30)),   // nearly morning: sleep first
            (time(10, 6), time(10, 9)),           // going to bed very late
        ] {
            #expect(NightThoughts.morning(after: saved) == back)
        }
    }

    @Test func aThoughtIsSafeUntilYouLetItGo() throws {
        let defaults = notebook()
        #expect(NightThoughts(defaults: defaults).keep("  Call the dentist \n", at: time(10, 23)))
        #expect(NightThoughts(defaults: defaults).keep("Buy oat milk 🥛", at: time(10, 23, 5)))

        // Opened again, like after a restart.
        let thoughts = NightThoughts(defaults: defaults)
        #expect(thoughts.ready(at: time(11, 4, 59)) == nil, "not in the night")
        let first = try #require(thoughts.ready(at: time(11, 8)))
        #expect(first.text == "Call the dentist")
        thoughts.letGo(of: first)
        #expect(thoughts.ready(at: time(11, 8))?.text == "Buy oat milk 🥛")
        #expect(NightThoughts(defaults: defaults).all.count == 1)
        // Not seen for days? Still safe.
        #expect(thoughts.ready(at: time(20, 8)) != nil)
    }

    @Test func nothingIsNotAThought() {
        let thoughts = NightThoughts(defaults: notebook())
        #expect(!thoughts.keep("   \n"))
        #expect(thoughts.all.isEmpty)
    }

    /// The brightest and the average pixel, from 0 to 255.
    private func light(isAwake: Bool) throws -> (brightest: Int, average: Double) {
        let view = SleepView(
            page: .sticker("Stickers/rest-6"), thoughts: NightThoughts(defaults: notebook()), isAwake: isAwake
        ) {}
            .frame(width: 187, height: 223)
        let image = try #require(ImageRenderer(content: view).cgImage)
        var pixels = [UInt8](repeating: 0, count: 187 * 223)
        let context = try #require(CGContext(
            data: &pixels, width: 187, height: 223, bitsPerComponent: 8, bytesPerRow: 187,
            space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue
        ))
        context.draw(image, in: CGRect(x: 0, y: 0, width: 187, height: 223))
        return (Int(pixels.max()!), Double(pixels.reduce(0) { $0 + Int($1) }) / Double(pixels.count))
    }

    @Test func itIsReallyDark() throws {
        let awake = try light(isAwake: true)
        #expect(awake.average > 1 && awake.average < 30)
        #expect(awake.brightest < 150)
        #expect(try light(isAwake: false).brightest == 0, "wrist down shows nothing")
    }
}
