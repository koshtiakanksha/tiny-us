//
//  TinyUsApp.swift
//  TinyUs (iPhone)
//

import SwiftUI

@main
struct TinyUsApp: App {
    init() {
        WatchLink.shared.start()
        #if DEBUG
        // Lets a test do what Shortcuts does.
        let asked = UserDefaults.standard.string(forKey: "run")
        if asked == "start" { Task { _ = try? await StartScrolling().perform() } }
        if asked == "stop" { Task { _ = try? await StopScrolling().perform() } }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
