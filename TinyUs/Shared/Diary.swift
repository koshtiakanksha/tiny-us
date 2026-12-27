//
//  Diary.swift
//  Shared by the iPhone app, the watch app and the watch face widget
//
//  Only for finding out why the watch face is slow: the last few times that
//  something was sent, heard or drawn. It stays on the device, it knows no app
//  names, and it isn't in a finished (Release) build.
//

import Foundation

nonisolated enum Diary {
    /// Each app writes its own, so they never overwrite each other.
    static func note(_ text: String, as writer: String, in defaults: UserDefaults? = UserDefaults(suiteName: "group.com.akankshakoshti.TinyUs")) {
        #if DEBUG
        let key = "diary-\(writer)"
        let line = "\(Date.now.timeIntervalSince1970) \(text)"
        let lines = (defaults?.stringArray(forKey: key) ?? []) + [line]
        // A slice of a list can't be saved, only a real list.
        defaults?.set(Array(lines.suffix(40)), forKey: key)
        #endif
    }
}
