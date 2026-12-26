//
//  BreathingTests.swift
//  TinyUs Watch AppTests
//

import SwiftUI
import Testing
import WatchKit
@testable import TinyUs_Watch_App

private final class PretendSession: KeepsAwake {
    var begins = 0, ends = 0
    func begin() { begins += 1 }
    func end() { ends += 1 }
}

private final class Taps { var all: [WKHapticType] = [] }

struct BreathingTests {
    /// Runs so fast that one 4 second step takes "side" seconds.
    private func quick(_ pattern: Breath.Pattern = .box, side: Double = 0.2) -> Breath {
        var breath = Breath(pattern, minutes: 1)
        breath.pace = side / 4
        return breath
    }

    private func wait(until done: () -> Bool) async throws {
        for _ in 0..<500 where !done() { try await Task.sleep(for: .milliseconds(10)) }
        #expect(done())
    }

    private func isFinished(_ breathing: Breathing) -> Bool {
        if case .finished = breathing.phase { true } else { false }
    }

    @Test(arguments: [
        (Breath.Pattern.box, 1, 64.0), (.box, 3, 176), (.box, 5, 304),
        (.longOut, 1, 60), (.longOut, 3, 180), (.longOut, 5, 300),
    ])
    func everyLengthIsWholeRounds(pattern: Breath.Pattern, minutes: Int, seconds: Double) {
        let breath = Breath(pattern, minutes: minutes)
        #expect(breath.length - breath.readyTime == seconds)
    }

    @Test func boxIsFourSecondsForEachSideInOrder() {
        let breath = Breath(.box, minutes: 1)
        #expect(breath.moment(at: 3.9) == nil, "still getting ready")
        for (second, side) in [(5.0, Breath.Side.breatheIn), (9, .holdFull), (13, .breatheOut), (17, .holdEmpty), (21, .breatheIn)] {
            #expect(breath.moment(at: second)?.side == side)
        }
        #expect(breath.moment(at: breath.length) == nil)
    }

    @Test func longBreathOutIsInFourOutEight() {
        let breath = Breath(.longOut, minutes: 1)
        for (second, side) in [(4.0, Breath.Side.breatheIn), (7.9, .breatheIn), (8, .breatheOut), (15.9, .breatheOut), (16, .breatheIn)] {
            #expect(breath.moment(at: second)?.side == side)
        }
        #expect((0..<4).map { breath.start(ofSide: $0) } == [4, 8, 16, 20])
    }

    /// Looks at every 60th of a second, like the screen does.
    @Test(arguments: Breath.Pattern.allCases)
    func sheAndTheLineNeverJump(pattern: Breath.Pattern) throws {
        let breath = Breath(pattern, minutes: 1)
        for size in [CGSize(width: 162, height: 197), CGSize(width: 187, height: 223), CGSize(width: 211, height: 257)] {
            let box = EdgePath(size: size, inset: 5)
            var before: (line: Double, her: Double)?
            var steps: [Double] = []
            for frame in 0..<Int((breath.length - 4) * 60) {
                let moment = try #require(breath.moment(at: 4 + Double(frame) / 60))
                let now = (line: box.head(at: moment), her: moment.fullness)
                if let before {
                    var step = now.line - before.line
                    if step < -0.5 { step += 1 }  // Past the start again.
                    steps.append(step * pattern.roundTime * 60)  // 1 is the average speed.
                    #expect(abs(now.her - before.her) < 0.01)
                }
                before = now
            }
            #expect(steps.min()! > 0.6 && steps.max()! < 1.4, "it slows down or rushes")
            #expect(zip(steps, steps.dropFirst()).allSatisfy { abs($0 - $1) < 0.03 }, "it jerks")
        }
    }

    @Test func aTapAtEachChangeAndSofterForHolds() async throws {
        let taps = Taps(), session = PretendSession()
        let breathing = Breathing(keepAwake: session) { taps.all.append($0) }
        breathing.start(quick())
        try await wait { isFinished(breathing) }
        let round: [WKHapticType] = [.directionUp, .click, .directionDown, .click]
        #expect(taps.all == round + round + round + round + [.stop])
        #expect(session.begins == 1 && session.ends >= 1)
    }

    @Test func longBreathOutHasNoHoldTaps() async throws {
        let taps = Taps()
        let breathing = Breathing(keepAwake: PretendSession()) { taps.all.append($0) }
        breathing.start(quick(.longOut))
        try await wait { isFinished(breathing) }
        let round: [WKHapticType] = [.directionUp, .directionDown]
        #expect(taps.all == round + round + round + round + round + [.stop])
    }

    /// Many tries, because it once went wrong only when the stop came at the
    /// very moment of a change.
    @Test func stoppingIsImmediate() async throws {
        for attempt in 0..<20 {
            let taps = Taps()
            let breathing = Breathing(keepAwake: PretendSession()) { taps.all.append($0) }
            breathing.start(quick(side: 0.02))
            try await Task.sleep(for: .milliseconds(30 + attempt))
            // Keeps the app busy past the next change, then stops.
            usleep(30_000)
            breathing.stop()
            let count = taps.all.count
            try await Task.sleep(for: .milliseconds(60))
            #expect(breathing.phase == .idle && breathing.side == nil && taps.all.count == count)
        }
    }

    @Test func aShortSlipOfTheCrownDoesNotEndIt() async throws {
        let taps = Taps(), session = PretendSession()
        let breathing = Breathing(keepAwake: session, longestAway: 5) { taps.all.append($0) }
        breathing.start(quick(side: 0.1))
        breathing.left()
        try await Task.sleep(for: .milliseconds(250))
        #expect(taps.all.isEmpty, "no taps while another app is open")
        breathing.cameBack()
        #expect(session.begins == 2)
        try await wait { isFinished(breathing) }
        #expect(taps.all.last == .stop)
    }

    @Test func leavingForLongerStopsIt() async throws {
        let breathing = Breathing(keepAwake: PretendSession(), longestAway: 0.05) { _ in }
        breathing.start(quick(side: 1))
        breathing.left()
        try await Task.sleep(for: .milliseconds(120))
        breathing.cameBack()
        #expect(breathing.phase == .idle)
    }

    @Test func wristDownHidesHerAndTheWords() throws {
        let breathing = Breathing(keepAwake: PretendSession()) { _ in }
        breathing.start(Breath(.box, minutes: 1))
        defer { breathing.stop() }
        func middleColours(isAwake: Bool) throws -> Int {
            let screen = BreathingView(breathing: breathing, page: .sticker("Stickers/rest-8"), isAwake: isAwake)
                .background(Color.night)
                .frame(width: 187, height: 223)
            let image = try #require(ImageRenderer(content: screen).cgImage)
            let middle = try #require(image.cropping(to: CGRect(x: 30, y: 30, width: 127, height: 163)))
            var pixels = [UInt32](repeating: 0, count: 127 * 163)
            let context = try #require(CGContext(
                data: &pixels, width: 127, height: 163, bitsPerComponent: 8, bytesPerRow: 127 * 4,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ))
            context.draw(middle, in: CGRect(x: 0, y: 0, width: 127, height: 163))
            return Set(pixels).count
        }
        #expect(try middleColours(isAwake: true) > 100)
        #expect(try middleColours(isAwake: false) == 1)
    }
}
