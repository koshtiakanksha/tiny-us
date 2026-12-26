//
//  MotionSense.swift
//  TinyUs Watch App
//
//  Asks the watch whether you are walking, and whether you sat for a long time.
//  Only while the app is open. Nothing is saved or sent anywhere.
//

import CoreMotion
import Observation

@Observable
final class MotionSense {
    private(set) var movement = Movement.none

    @ObservationIgnored private let manager = CMMotionActivityManager()
    @ObservationIgnored private var spans: [Movement.Span] = []
    @ObservationIgnored private var isOn = false

    /// Looks back over the last hours, then keeps listening.
    func start() {
        guard !isOn, CMMotionActivityManager.isActivityAvailable() else { return }
        isOn = true
        let now = Date.now
        manager.queryActivityStarting(from: now - 3 * 3600, to: now, to: .main) { [weak self] past, _ in
            // No permission or no history: then only the clock decides.
            let spans = (past ?? []).compactMap(Self.span)
            MainActor.assumeIsolated {
                guard let self else { return }
                self.spans = spans + self.spans.filter { $0.start > now }
                self.update()
            }
        }
        manager.startActivityUpdates(to: .main) { [weak self] activity in
            guard let span = activity.flatMap(Self.span) else { return }
            MainActor.assumeIsolated {
                self?.spans.append(span)
                self?.update()
            }
        }
    }

    func stop() {
        guard isOn else { return }
        isOn = false
        manager.stopActivityUpdates()
        spans = []
    }

    func update() {
        let new = Movement.read(spans, now: .now)
        if new != movement { movement = new }
    }

    nonisolated private static func span(_ activity: CMMotionActivity) -> Movement.Span? {
        // A guess the watch itself isn't sure about doesn't count.
        guard activity.confidence != .low else { return nil }
        return Movement.Span(start: activity.startDate, isWalking: activity.walking || activity.running)
    }
}
