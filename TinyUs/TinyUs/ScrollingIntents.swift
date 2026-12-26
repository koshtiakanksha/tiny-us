//
//  ScrollingIntents.swift
//  TinyUs (iPhone)
//
//  Two actions for Apple's Shortcuts app. Shortcuts runs them when Instagram or
//  YouTube opens and closes. TinyUs itself can't see which apps you use.
//

import AppIntents

struct StartScrolling: AppIntent {
    static let title: LocalizedStringResource = "Start Scrolling"
    static let description = IntentDescription("Your tiny character picks up their phone.")

    func perform() async throws -> some IntentResult {
        await WatchLink.shared.pickUp()
        return .result()
    }
}

struct StopScrolling: AppIntent {
    static let title: LocalizedStringResource = "Stop Scrolling"
    static let description = IntentDescription("Your tiny character puts their phone down.")

    func perform() async throws -> some IntentResult {
        await WatchLink.shared.putDown()
        return .result()
    }
}
