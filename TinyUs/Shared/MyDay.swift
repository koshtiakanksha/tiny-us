//
//  MyDay.swift
//  Shared by the iPhone app, the watch app and the widget
//
//  Everyone sets their own day on the iPhone. From that, the calendar, the clock
//  and the motion sensor, she knows what to do.
//

import Foundation

/// Times are minutes after midnight. Weekdays are 1 (Sunday) to 7, as in Calendar.
nonisolated struct MyDay: Codable, Equatable, Sendable {
    var sleep = 23 * 60
    var wake = 7 * 60
    var works = true
    var workDays: Set<Int> = [2, 3, 4, 5, 6]
    var workStart = 9 * 60
    var workEnd = 17 * 60
    var lunch = 13 * 60
    var drink = Drink.coffee
    /// The next days of your calendar.
    var events: [DayEvent] = []

    /// So the message to the watch stays small.
    static let mostEvents = 120
    static let drinkTime = 60
    static let lunchTime = 30
    private static let key = "myDay"

    static func load(from defaults: UserDefaults? = UserDefaults(suiteName: ActivityStore.appGroup)) -> MyDay {
        guard let data = defaults?.data(forKey: key) else { return MyDay() }
        return (try? JSONDecoder().decode(MyDay.self, from: data)) ?? MyDay()
    }

    func save(to defaults: UserDefaults) {
        defaults.set(try? JSONEncoder().encode(self), forKey: Self.key)
    }

    /// What she does when only the clock decides.
    private func byTheClock(at date: Date, calendar: Calendar) -> Activity {
        let parts = calendar.dateComponents([.weekday, .hour, .minute], from: date)
        let now = (parts.hour ?? 0) * 60 + (parts.minute ?? 0), weekday = parts.weekday ?? 1
        if Self.isInside(now, sleep, wake) { return .resting }
        if Self.isInside(now, wake, (wake + Self.drinkTime) % 1440) { return .drinking }
        if Self.isInside(now, lunch, (lunch + Self.lunchTime) % 1440) { return .eating }
        // Work that runs past midnight belongs to the day it started.
        let isPastMidnight = workStart > workEnd && now < workEnd
        let started = isPastMidnight ? (weekday + 5) % 7 + 1 : weekday
        if works, workDays.contains(started), Self.isInside(now, workStart, workEnd) { return .working }
        return .hangingOut
    }

    /// Bedtime comes within the hour, or it is night already.
    func isNearBed(at date: Date, calendar: Calendar = .current) -> Bool {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return Self.isInside((parts.hour ?? 0) * 60 + (parts.minute ?? 0), (sleep + 1380) % 1440, wake)
    }

    /// Everything together. What comes first here, wins:
    /// scrolling, what you picked, moving, the calendar, the clock.
    func activity(at date: Date, moving: Movement = .none, phone: PhoneNews? = nil, pick: ActivityStore.Pick? = nil, calendar: Calendar = .current) -> Activity {
        // Turning the crown while she scrolls is newer, so then the crown wins.
        if let phone, phone.isScrolling(at: date), phone.scrollingSince! > pick?.time ?? .distantPast { return .scrolling }
        if let pick { return pick.activity }
        return switch moving {
        case .gotUp: .stretching
        case .walking: .walking
        case .none: DayEvent.activity(in: events, at: date) ?? byTheClock(at: date, calendar: calendar)
        }
    }

    /// Also right when the time runs past midnight.
    private static func isInside(_ now: Int, _ from: Int, _ to: Int) -> Bool {
        if from == to { return false }
        return from < to ? now >= from && now < to : now >= from || now < to
    }
}

nonisolated extension MyDay {
    /// Like a look: anything missing or unknown becomes the usual choice.
    init(from decoder: any Decoder) throws {
        let saved = try decoder.container(keyedBy: CodingKeys.self), usual = MyDay()
        func read<T: Decodable>(_ key: CodingKeys, _ usual: T) -> T { (try? saved.decode(T.self, forKey: key)) ?? usual }
        self.init(
            sleep: read(.sleep, usual.sleep), wake: read(.wake, usual.wake),
            works: read(.works, usual.works), workDays: read(.workDays, usual.workDays),
            workStart: read(.workStart, usual.workStart), workEnd: read(.workEnd, usual.workEnd),
            lunch: read(.lunch, usual.lunch), drink: read(.drink, usual.drink), events: read(.events, [])
        )
    }
}

/// What the motion sensor says.
nonisolated enum Movement: Equatable {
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
