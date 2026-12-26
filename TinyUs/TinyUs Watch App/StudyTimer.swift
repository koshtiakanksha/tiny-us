//
//  StudyTimer.swift
//  TinyUs Watch App
//
//  Studying together. The app does not keep running. It only remembers when the
//  session ends, and works out the time left whenever you look.
//

import Observation
import WatchKit

/// Saved as a small piece of JSON, so it survives the app being closed.
struct StudySession: Codable, Equatable {
    let minutes: Int
    let start: Date
    let end: Date

    func progress(at date: Date) -> Double {
        min(max(date.timeIntervalSince(start) / end.timeIntervalSince(start), 0), 1)
    }

    /// Rounded up, so it starts at the full number and never says 0.
    func minutesLeft(at date: Date) -> Int {
        let share = 1 - progress(at: date)
        return min(max(Int((share * Double(minutes)).rounded(.up)), 1), minutes)
    }
}

@Observable
final class StudyTimer {
    enum Phase: Equatable {
        case idle
        case running(StudySession)
        case finished(kindLine: String)
    }

    /// Only one, because two would both tap at the end.
    static let shared = StudyTimer()

    private(set) var phase = Phase.idle

    static let stoppedLines = [
        "I liked sitting\nwith you.",
        "That was nice.\nAny time is good.",
        "Okay. Same desk\nwhenever you like.",
    ]

    private let defaults: UserDefaults
    private let notice: any EndNotice
    private let isInFront: () -> Bool
    private let tap: () -> Void
    private var waiting: Task<Void, Never>?
    private static let key = "studySession"

    init(
        defaults: UserDefaults = .standard,
        notice: any EndNotice = StudyNotice.shared,
        isInFront: @escaping () -> Bool = { WKApplication.shared().applicationState != .background },
        tap: @escaping () -> Void = { WKInterfaceDevice.current().play(.stop) }
    ) {
        self.defaults = defaults
        self.notice = notice
        self.isInFront = isInFront
        self.tap = tap
        if let data = defaults.data(forKey: Self.key),
           let saved = try? JSONDecoder().decode(StudySession.self, from: data) {
            phase = .running(saved)
        }
        notice.whenItArrivesInTheApp = { [weak self] in self?.endReached() }
        catchUp()
    }

    /// "minute" is only shorter than 60 seconds in tests.
    func start(minutes: Int, minute: TimeInterval = 60) {
        let now = Date.now
        let session = StudySession(minutes: minutes, start: now, end: now + Double(minutes) * minute)
        defaults.set(try? JSONEncoder().encode(session), forKey: Self.key)
        phase = .running(session)
        notice.schedule(for: session)
        waitForTheEnd(of: session)
    }

    /// "I'm done", at any moment.
    func stopEarly() {
        guard case .running = phase else { return }
        forget()
        phase = .finished(kindLine: Self.stoppedLines.randomElement()!)
    }

    func close() {
        forget()
        phase = .idle
    }

    /// Call when the app opens or comes back to the front.
    func catchUp() {
        guard case .running(let session) = phase else { return }
        let over = Date.now.timeIntervalSince(session.end)
        if over < 0 { return waitForTheEnd(of: session) }
        // It ended while the app was away. The notification did the tapping.
        // Long ago means it is old news, so say nothing.
        forget()
        phase = over < 3600 ? .finished(kindLine: Self.line(for: session)) : .idle
    }

    /// The end came while the app is in front: she taps, no notification.
    private func endReached() {
        guard case .running(let session) = phase, Date.now >= session.end - 1 else { return }
        forget()
        phase = .finished(kindLine: Self.line(for: session))
        tap()
    }

    private func waitForTheEnd(of session: StudySession) {
        waiting?.cancel()
        waiting = Task {
            try? await Task.sleep(for: .seconds(max(session.end.timeIntervalSinceNow, 0)), tolerance: .milliseconds(100))
            guard !Task.isCancelled, isInFront() else { return }
            endReached()
        }
    }

    private func forget() {
        waiting?.cancel()
        defaults.removeObject(forKey: Self.key)
        notice.cancel()
    }

    static func line(for session: StudySession) -> String {
        "\(session.minutes) minutes.\nStretch if you like."
    }
}
