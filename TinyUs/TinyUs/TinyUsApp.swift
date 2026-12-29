//
//  TinyUsApp.swift
//  TinyUs (iPhone)
//

import SwiftUI

@main
struct TinyUsApp: App {
    init() {
        WatchLink.shared.start()
        // Also when Shortcuts starts the app, so the calendar comes along.
        DayKeeper.shared.refresh()
        #if DEBUG
        // Lets a test do what Shortcuts does.
        let asked = UserDefaults.standard.string(forKey: "run")
        if asked == "start" { Task { _ = try? await StartScrolling().perform() } }
        if asked == "stop" { Task { _ = try? await StopScrolling().perform() } }
        if asked == "on" { Task { _ = try? await HeadphonesOn().perform() } }
        if asked == "off" { Task { _ = try? await HeadphonesOff().perform() } }
        #if targetEnvironment(simulator)
        if asked == "events" { Task { await DayKeeper.shared.addTestEvents() } }
        #endif
        #endif
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .backgroundTask(.appRefresh(DayKeeper.refreshTask)) { await DayKeeper.shared.refreshInBackground() }
    }
}
