//
//  PhoneNews.swift
//  Shared by the iPhone app and the watch app
//
//  What the iPhone tells the watch: when you picked up your phone, and whether
//  you wear headphones. Not which app, not what you listen to.
//

import Foundation

nonisolated struct PhoneNews: Equatable, Codable, Sendable {
    /// Nil when the phone was put down.
    var scrollingSince: Date?
    var hasHeadphones = false
    var sent = Date.distantPast

    /// If "stop" never arrives, scrolling ends by itself after this long.
    static let longest: TimeInterval = 30 * 60

    init(scrollingSince: Date? = nil, hasHeadphones: Bool = false, sent: Date = .distantPast) {
        self.scrollingSince = scrollingSince
        self.hasHeadphones = hasHeadphones
        self.sent = sent
    }

    /// The watch and the iPhone can only send each other simple dictionaries.
    init?(_ message: [String: Any]) {
        guard let hasHeadphones = message["hasHeadphones"] as? Bool, let sent = message["sent"] as? Date else { return nil }
        self.init(scrollingSince: message["scrollingSince"] as? Date, hasHeadphones: hasHeadphones, sent: sent)
    }

    var message: [String: Any] {
        var message: [String: Any] = ["hasHeadphones": hasHeadphones, "sent": sent]
        message["scrollingSince"] = scrollingSince
        return message
    }

    // MARK: Kept on the watch, so the watch face can read it too

    private static let key = "phoneNews"

    static func load(from defaults: UserDefaults) -> PhoneNews? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(PhoneNews.self, from: $0) }
    }

    func save(to defaults: UserDefaults) {
        defaults.set(try? JSONEncoder().encode(self), forKey: Self.key)
    }

    func isScrolling(at now: Date) -> Bool {
        scrollingSince.map { now.timeIntervalSince($0) < Self.longest } ?? false
    }
}
