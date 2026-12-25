//
//  Activity.swift
//  TinyUs Watch App
//
//  The 6 things she can be doing, and how the choice is remembered.
//

import Foundation

/// The raw value is both the word on screen and what gets saved.
enum Activity: String, CaseIterable {
    case studying, walking, resting, eating, working, breathing
}

/// Remembers the chosen activity after the app closes.
/// UserDefaults is a small notebook that every app gets for simple settings.
struct ActivityStore {
    var defaults = UserDefaults.standard
    private let key = "activity"

    func load() -> Activity {
        defaults.string(forKey: key).flatMap(Activity.init) ?? .resting
    }

    func save(_ activity: Activity) {
        defaults.set(activity.rawValue, forKey: key)
    }
}
