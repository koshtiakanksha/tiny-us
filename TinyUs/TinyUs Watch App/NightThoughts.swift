//
//  NightThoughts.swift
//  TinyUs Watch App
//
//  Late-night thoughts, kept safe until morning. They stay on this watch: never
//  on the watch face, never in a notification, never shared.
//

import Foundation
import Observation

struct NightThought: Codable, Equatable, Identifiable {
    var id = UUID()
    let text: String
    /// When she may bring it up again.
    let readyAt: Date
}

@Observable
final class NightThoughts {
    private(set) var all: [NightThought]
    private let defaults: UserDefaults
    private static let key = "nightThoughts"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let data = defaults.data(forKey: Self.key) ?? Data()
        all = (try? JSONDecoder().decode([NightThought].self, from: data)) ?? []
    }

    /// False if there was nothing to keep.
    @discardableResult
    func keep(_ text: String, at now: Date = .now) -> Bool {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return false }
        all.append(NightThought(text: text, readyAt: Self.morning(after: now)))
        save()
        return true
    }

    /// The oldest one that is ready.
    func ready(at now: Date = .now) -> NightThought? {
        all.first { $0.readyAt <= now }
    }

    /// "Got it": it is gone for good.
    func letGo(of thought: NightThought) {
        all.removeAll { $0.id == thought.id }
        save()
    }

    /// 5 in the morning, but always at least 3 hours later, so a thought from
    /// 4:30 doesn't come back before you have slept.
    static func morning(after now: Date, calendar: Calendar = .current) -> Date {
        let today = calendar.startOfDay(for: now)
        let isBeforeNoon = calendar.component(.hour, from: now) < 12
        let day = isBeforeNoon ? today : calendar.date(byAdding: .day, value: 1, to: today) ?? today
        let five = calendar.date(bySettingHour: 5, minute: 0, second: 0, of: day) ?? day
        return max(five, now + 3 * 3600)
    }

    private func save() {
        defaults.set(try? JSONEncoder().encode(all), forKey: Self.key)
    }
}
