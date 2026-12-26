//
//  PhoneNews.swift
//  Shared by the iPhone app and the watch app
//
//  The one thing the iPhone tells the watch: she picked up her phone, or put it
//  down. Not which app, and never for how long.
//

import Foundation

nonisolated struct PhoneNews: Equatable, Sendable {
    var isScrolling: Bool
    var sent: Date

    /// If the phone never says it was put down, she does so by herself.
    static let longest: TimeInterval = 3600

    init(isScrolling: Bool, sent: Date = .now) {
        self.isScrolling = isScrolling
        self.sent = sent
    }

    /// The watch and the iPhone can only send each other simple dictionaries.
    init?(_ message: [String: Any]) {
        guard let isScrolling = message["isScrolling"] as? Bool, let sent = message["sent"] as? Date else { return nil }
        self.init(isScrolling: isScrolling, sent: sent)
    }

    var message: [String: Any] { ["isScrolling": isScrolling, "sent": sent] }

    func isScrolling(at now: Date) -> Bool {
        isScrolling && now.timeIntervalSince(sent) < Self.longest
    }
}
