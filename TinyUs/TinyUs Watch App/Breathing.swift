//
//  Breathing.swift
//  TinyUs Watch App
//
//  Runs one breathing session: start, a wrist tap at each change, the end.
//

import Observation
import WatchKit

@Observable
final class Breathing {
    enum Phase: Equatable {
        case idle
        case running(BoxBreath, since: Date)
        case finished(kindLine: String)
    }

    private(set) var phase = Phase.idle
    /// The side we are on. Nil while getting ready.
    private(set) var side: BoxBreath.Side?

    static let kindLines = [
        "That was nice.\nI'm here whenever.",
        "I liked breathing\nwith you.",
        "There you are.\nTake your time.",
    ]

    private let tap: (WKHapticType) -> Void
    private let keepAwake: any KeepsAwake
    /// Leaving for longer than this counts as stopping. Shorter is probably the
    /// crown being pressed by accident.
    private let longestAway: TimeInterval
    /// A tap this many seconds late would only confuse.
    private let longestLate = 2.0
    private var leftAt: Date?
    private var running: Task<Void, Never>?

    init(
        keepAwake: any KeepsAwake = MindfulSession(),
        longestAway: TimeInterval = 10,
        tap: @escaping (WKHapticType) -> Void = { WKInterfaceDevice.current().play($0) }
    ) {
        self.keepAwake = keepAwake
        self.longestAway = longestAway
        self.tap = tap
    }

    func start(_ breath: BoxBreath) {
        stop()
        let began = Date.now
        phase = .running(breath, since: began)
        keepAwake.begin()
        running = Task { await run(breath, since: began) }
    }

    /// Also closes the kind line at the end.
    func stop() {
        running?.cancel()
        running = nil
        side = nil
        leftAt = nil
        phase = .idle
        keepAwake.end()
    }

    /// The app is no longer on screen, for example after pressing the crown.
    func left() {
        if case .running = phase, leftAt == nil { leftAt = .now }
    }

    func cameBack() {
        guard case .running = phase else { return }
        if let leftAt, Date.now.timeIntervalSince(leftAt) > longestAway { return stop() }
        leftAt = nil
        // The system ends the session when the app leaves the screen.
        keepAwake.begin()
    }

    private func run(_ breath: BoxBreath, since began: Date) async {
        for index in 0..<breath.sideCount {
            // Always measured from the beginning, so small delays never add up.
            guard await wait(until: breath.start(ofSide: index), since: began) else { return }
            let late = Date.now.timeIntervalSince(began) - breath.start(ofSide: index)
            // After a pause the old changes are over. Skip them quietly.
            guard late < longestLate else { continue }
            let new = BoxBreath.Side.allCases[index % BoxBreath.Side.allCases.count]
            side = new
            if leftAt == nil { tap(new.tap) }
        }
        guard await wait(until: breath.length, since: began) else { return }
        // Away from the app at the end: just stop, without a tap from nowhere.
        guard leftAt == nil else { return stop() }
        tap(.stop)
        side = nil
        phase = .finished(kindLine: Self.kindLines.randomElement()!)
        keepAwake.end()
    }

    /// False if it was stopped while waiting.
    private func wait(until seconds: Double, since began: Date) async -> Bool {
        let left = seconds - Date.now.timeIntervalSince(began)
        guard left > 0 else { return !Task.isCancelled }
        do {
            try await Task.sleep(for: .seconds(left), tolerance: .milliseconds(20))
            // It can be stopped at the very moment the wait ends.
            return !Task.isCancelled
        } catch {
            return false
        }
    }
}

extension BoxBreath.Side {
    /// Holds are the lightest tap there is, so you can tell with eyes closed.
    var tap: WKHapticType {
        switch self {
        case .breatheIn: .directionUp
        case .breatheOut: .directionDown
        case .holdFull, .holdEmpty: .click
        }
    }
}

/// Keeps the app running with the arm down. A protocol, so tests can use a
/// pretend one.
protocol KeepsAwake: AnyObject {
    func begin()
    func end()
}

/// Apple's "mindfulness" session. It lasts up to an hour, and ends when the app
/// leaves the screen.
final class MindfulSession: KeepsAwake {
    private var session: WKExtendedRuntimeSession?

    func begin() {
        guard session == nil || session?.state == .invalid else { return }
        let new = WKExtendedRuntimeSession()
        new.start()
        session = new
    }

    func end() {
        if let session, session.state != .invalid { session.invalidate() }
        session = nil
    }
}
