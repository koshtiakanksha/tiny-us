//
//  StudyNotice.swift
//  TinyUs Watch App
//
//  The one quiet notification at the end of studying, for when the app is
//  closed. No sound, and never more than the daily limit.
//

import Foundation
import UserNotifications

/// A protocol, so tests can use a pretend one.
protocol EndNotice: AnyObject {
    var whenItArrivesInTheApp: () -> Void { get set }
    func schedule(for session: StudySession)
    func cancel()
}

/// Remembers when notifications were planned, so there are never too many in
/// one day. Everything that ever sends one must ask here first.
struct NoticeBudget {
    static let mostPerDay = 10
    var defaults: UserDefaults = .standard
    private let key = "noticeDates"

    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    private var dates: [Date] { defaults.array(forKey: key) as? [Date] ?? [] }

    /// False means: today is full, send nothing.
    func take(for date: Date) -> Bool {
        let calendar = Calendar.current
        guard dates.count(where: { calendar.isDate($0, inSameDayAs: date) }) < Self.mostPerDay else { return false }
        // Older days are not needed any more.
        defaults.set(dates.filter { date.timeIntervalSince($0) < 172_800 } + [date], forKey: key)
        return true
    }

    /// It was cancelled before anyone saw it, so it doesn't count.
    func giveBack(_ date: Date) {
        var left = dates
        if let index = left.firstIndex(of: date) { left.remove(at: index) }
        defaults.set(left, forKey: key)
    }
}

final class StudyNotice: NSObject, EndNotice, UNUserNotificationCenterDelegate {
    static let shared = StudyNotice()
    private static let id = "studyEnd"

    var whenItArrivesInTheApp: () -> Void = {}
    private let center = UNUserNotificationCenter.current()
    private let budget = NoticeBudget()
    private var asking: Task<Void, Never>?
    private var planned: Date? {
        get { UserDefaults.standard.object(forKey: "studyNoticeDate") as? Date }
        set { UserDefaults.standard.set(newValue, forKey: "studyNoticeDate") }
    }

    /// Must be set early, so the app hears about notifications.
    func listen() { center.delegate = self }

    func schedule(for session: StudySession) {
        asking = Task {
            // Only the first time shows a question. If the answer is no, the
            // timer still works, just without the tap when the app is closed.
            guard (try? await center.requestAuthorization(options: [.alert])) == true else { return }
            let seconds = session.end.timeIntervalSinceNow
            guard !Task.isCancelled, seconds > 0, budget.take(for: session.end) else { return }
            planned = session.end

            let content = UNMutableNotificationContent()
            content.title = "\(session.minutes) minutes"
            content.body = "Stretch if you like."
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: Self.id, content: content, trigger: trigger))
            // Stopped in that very moment.
            if Task.isCancelled { center.removePendingNotificationRequests(withIdentifiers: [Self.id]) }
        }
    }

    func cancel() {
        asking?.cancel()
        center.removePendingNotificationRequests(withIdentifiers: [Self.id])
        // No need to leave an old one lying around either.
        center.removeDeliveredNotifications(withIdentifiers: [Self.id])
        if let planned, planned > .now { budget.giveBack(planned) }
        planned = nil
    }

    /// The app is in front, so she tells you herself. Show nothing.
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter, willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        await MainActor.run { whenItArrivesInTheApp() }
        return []
    }
}
