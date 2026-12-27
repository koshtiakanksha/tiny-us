//
//  TinyUsApp.swift
//  TinyUs Watch App
//
//  Created by akoshti on 12/25/26.
//

import SwiftUI

@main
struct TinyUs_Watch_AppApp: App {
    init() {
        StudyNotice.shared.listen()
        PhoneLink.shared.start()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .backgroundTask(.watchConnectivity) { await PhoneLink.shared.catchUp() }
    }
}
