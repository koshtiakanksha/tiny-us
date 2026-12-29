//
//  DayEvent.swift
//  Shared by the iPhone app, the watch app and the widget
//
//  One thing from your calendar. Only the time and the kind go to the watch.
//  The title, the place and the people stay on the iPhone.
//

import Foundation

/// The raw value is what gets saved, so don't change it.
nonisolated enum EventKind: String, Codable, CaseIterable, Sendable {
    case lesson, meeting, meal, walk, nothing

    /// The word to choose on the iPhone.
    var name: String {
        switch self {
        case .lesson: "Class"
        case .meeting: "Meeting"
        case .meal: "Meal"
        case .walk: "Walk"
        case .nothing: "Ignore"
        }
    }

    /// Nil means the usual day goes on.
    var activity: Activity? {
        switch self {
        case .lesson: .inClass
        case .meeting: .meeting
        case .meal: .eating
        case .walk: .walking
        case .nothing: nil
        }
    }

    /// A guess from the title, with plain rules and no AI, so nothing has to
    /// leave the iPhone. When in doubt it does nothing.
    static func guess(title: String, hasGuests: Bool) -> EventKind {
        let lower = title.lowercased()
        let words = Set(lower.split { !$0.isLetter }.map(String.init))
        func has(_ list: String) -> Bool { !words.isDisjoint(with: list.split(separator: " ").map(String.init)) }

        if has("cancelled canceled birthday holiday flight train") { return .nothing }
        if has("class classes lecture lectures lab seminar tutorial course lesson recitation exam midterm final quiz study") { return .lesson }
        // A course number, such as CSE 142 or MATH-201A.
        if title.contains(/\b[A-Z]{2,5}[ -]?[0-9]{3,4}[A-Z]?\b/) { return .lesson }
        if has("breakfast brunch lunch dinner supper") { return .meal }
        if has("walk walking hike hiking run running jog jogging") { return .walk }
        if has("meeting meet sync standup call interview review hours") || lower.contains("1:1") { return .meeting }
        return hasGuests ? .meeting : .nothing
    }
}

nonisolated struct DayEvent: Codable, Equatable, Sendable {
    var start: Date
    var end: Date
    var kind: EventKind

    /// The bag gets packed this long before a class.
    static let packingTime: TimeInterval = 10 * 60

    /// What the calendar says for this moment, or nil when it says nothing.
    static func activity(in events: [DayEvent], at now: Date) -> Activity? {
        // When two overlap, the one that began last is the newest plan.
        let current = events.filter { $0.kind != .nothing && $0.start <= now && now < $0.end }.max { $0.start < $1.start }
        if let current { return current.kind.activity }
        let isPacking = events.contains { $0.kind == .lesson && $0.start > now && $0.start - packingTime <= now }
        return isPacking ? .packing : nil
    }
}
