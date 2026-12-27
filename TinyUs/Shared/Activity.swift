//
//  Activity.swift
//  Shared by the watch app and the watch face widget
//
//  The things she can be doing, and how a choice is remembered.
//

import Foundation

/// The raw value is both the word on screen and what gets saved. The order is
/// the order of the crown.
enum Activity: String, CaseIterable {
    case studying, walking, resting, eating, working, breathing
    case hangingOut = "hanging out"
    case drinking, stretching, scrolling

    /// The word on screen. For the morning drink, that's the drink itself.
    var word: String { self == .drinking ? MyDay.load().drink.rawValue : rawValue }
}

/// Remembers the chosen activity after the app closes.
/// UserDefaults is a small notebook for simple settings. This one lives in the
/// App Group, a folder that both the app and the widget can open.
struct ActivityStore {
    static let appGroup = "group.com.akankshakoshti.TinyUs"

    var defaults = UserDefaults(suiteName: appGroup) ?? .standard
    /// Runs after every choice, because each one lasts an hour from then.
    var onChange: () -> Void = {}
    private let key = "activity"
    private let timeKey = "activityChosenAt"
    /// Stickers or avatar. The watch face shows the same one as the app.
    static let stickersKey = "usesStickers"
    static var shared: UserDefaults { UserDefaults(suiteName: appGroup) ?? .standard }
    var usesStickers: Bool { defaults.bool(forKey: Self.stickersKey) }
    /// Something you picked yourself wins over the clock for this long.
    static let choiceLasts: TimeInterval = 3600

    init(defaults: UserDefaults? = nil, onChange: @escaping () -> Void = {}) {
        if let defaults { self.defaults = defaults }
        self.onChange = onChange
    }

    func load() -> Activity {
        defaults.string(forKey: key).flatMap(Activity.init) ?? .resting
    }

    /// Something you picked yourself, and when.
    struct Pick: Equatable {
        var activity: Activity
        var time: Date

        func isOver(at now: Date) -> Bool { now.timeIntervalSince(time) >= ActivityStore.choiceLasts }
    }

    /// What you picked yourself, if that was less than an hour ago.
    func pick(at now: Date = .now) -> Pick? {
        #if DEBUG
        // The button tests start with an activity and expect it to stay.
        if defaults.bool(forKey: "keepsActivity") { return Pick(activity: load(), time: .distantPast) }
        #endif
        guard let time = defaults.object(forKey: timeKey) as? Date else { return nil }
        let ago = now.timeIntervalSince(time)
        return ago >= 0 && ago < Self.choiceLasts ? Pick(activity: load(), time: time) : nil
    }

    func save(_ activity: Activity, at now: Date = .now) {
        defaults.set(now, forKey: timeKey)
        defaults.set(activity.rawValue, forKey: key)
        onChange()
    }
}
