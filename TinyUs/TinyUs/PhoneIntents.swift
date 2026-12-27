//
//  PhoneIntents.swift
//  TinyUs (iPhone)
//
//  Four actions for Apple's Shortcuts app. Shortcuts runs them when Instagram or
//  YouTube opens and closes, and when your headphones connect. TinyUs itself
//  can't see any of that.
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

struct HeadphonesOn: AppIntent {
    static let title: LocalizedStringResource = "Headphones On"
    static let description = IntentDescription("Your tiny character puts on headphones.")

    func perform() async throws -> some IntentResult {
        await WatchLink.shared.wear(headphones: true)
        return .result()
    }
}

struct HeadphonesOff: AppIntent {
    static let title: LocalizedStringResource = "Headphones Off"
    static let description = IntentDescription("Your tiny character takes off the headphones.")

    func perform() async throws -> some IntentResult {
        await WatchLink.shared.wear(headphones: false)
        return .result()
    }
}
