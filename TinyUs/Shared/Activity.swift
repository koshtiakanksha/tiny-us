//
//  Activity.swift
//  Shared by the watch app and the watch face widget
//
//  The 6 things she can be doing, and how the choice is remembered.
//

import Foundation

/// The raw value is both the word on screen and what gets saved.
enum Activity: String, CaseIterable {
    case studying, walking, resting, eating, working, breathing
}

/// Remembers the chosen activity after the app closes.
/// UserDefaults is a small notebook for simple settings. This one lives in the
/// App Group, a folder that both the app and the widget can open.
struct ActivityStore {
    static let appGroup = "group.com.akankshakoshti.TinyUs"

    var defaults = UserDefaults(suiteName: appGroup) ?? .standard
    /// Runs only when the activity really changed.
    var onChange: () -> Void = {}
    private let key = "activity"

    init(defaults: UserDefaults? = nil, onChange: @escaping () -> Void = {}) {
        if let defaults { self.defaults = defaults }
        self.onChange = onChange
    }

    func load() -> Activity {
        defaults.string(forKey: key).flatMap(Activity.init) ?? .resting
    }

    func save(_ activity: Activity) {
        let isNew = defaults.string(forKey: key) != activity.rawValue
        defaults.set(activity.rawValue, forKey: key)
        if isNew { onChange() }
    }
}
