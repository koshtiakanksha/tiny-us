//
//  MyDay.swift
//  Shared by the watch app and the watch face widget
//
//  Everyone sets their own day. From that, the clock and the motion sensor,
//  she knows what to do.
//

import Foundation

/// Times are minutes after midnight. Weekdays are 1 (Sunday) to 7, as in Calendar.
struct MyDay: Codable, Equatable {
    var sleep = 23 * 60
    var wake = 7 * 60
    var works = true
    var workDays: Set<Int> = [2, 3, 4, 5, 6]
    var workStart = 9 * 60
    var workEnd = 17 * 60
    var drink = Drink.coffee

    static let drinkTime = 60
    private static let key = "myDay"

    static func load(from defaults: UserDefaults? = UserDefaults(suiteName: ActivityStore.appGroup)) -> MyDay {
        guard let data = defaults?.data(forKey: key) else { return MyDay() }
        return (try? JSONDecoder().decode(MyDay.self, from: data)) ?? MyDay()
    }

    /// What she does when only the clock decides.
    func activity(at date: Date, calendar: Calendar = .current) -> Activity {
        let parts = calendar.dateComponents([.weekday, .hour, .minute], from: date)
        let now = (parts.hour ?? 0) * 60 + (parts.minute ?? 0), weekday = parts.weekday ?? 1
        if Self.isInside(now, sleep, wake) { return .resting }
        if Self.isInside(now, wake, (wake + Self.drinkTime) % 1440) { return .drinking }
        // Work that runs past midnight belongs to the day it started.
        let isPastMidnight = workStart > workEnd && now < workEnd
        let started = isPastMidnight ? (weekday + 5) % 7 + 1 : weekday
        if works, workDays.contains(started), Self.isInside(now, workStart, workEnd) { return .working }
        return .hangingOut
    }

    /// Movement wins over your phone, and your phone wins over the clock.
    func activity(at date: Date, moving: Movement, phone: PhoneNews? = nil, calendar: Calendar = .current) -> Activity {
        switch moving {
        case .gotUp: .stretching
        case .walking: .walking
        case .none: phone?.isScrolling(at: date) == true ? .scrolling : activity(at: date, calendar: calendar)
        }
    }

    /// Also right when the time runs past midnight.
    private static func isInside(_ now: Int, _ from: Int, _ to: Int) -> Bool {
        if from == to { return false }
        return from < to ? now >= from && now < to : now >= from || now < to
    }
}

/// What the motion sensor says.
enum Movement: Equatable {
    case none, walking
    /// Just got up after sitting for a long time.
    case gotUp

    /// One stretch of the day: from `start` until the next one begins.
    struct Span: Equatable {
        var start: Date
        var isWalking: Bool
    }

    /// Sitting for this long earns a stretch.
    static let longSit: TimeInterval = 50 * 60
    static let stretchTime: TimeInterval = 4 * 60
    /// A few steps to the printer are not a walk.
    static let shortest: TimeInterval = 20

    static func read(_ spans: [Span], now: Date) -> Movement {
        let spans = spans.sorted { $0.start < $1.start }
        guard let first = spans.first else { return .none }
        var satSince = first.start, isWalkingNow = false
        for (i, span) in spans.enumerated() where span.isWalking {
            let isLast = i == spans.count - 1
            let end = isLast ? now : spans[i + 1].start
            guard end.timeIntervalSince(span.start) >= shortest else { continue }
            if span.start.timeIntervalSince(satSince) >= longSit,
               now.timeIntervalSince(span.start) < stretchTime { return .gotUp }
            satSince = end
            isWalkingNow = isLast
        }
        return isWalkingNow ? .walking : .none
    }
}
