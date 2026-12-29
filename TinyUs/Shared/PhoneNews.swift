//
//  PhoneNews.swift
//  Shared by the iPhone app and the watch app
//
//  What the iPhone tells the watch: when you picked up your phone, whether you
//  wear headphones, and what your avatar looks like. Not which app, not what
//  you listen to.
//

import Foundation

nonisolated struct PhoneNews: Equatable, Codable, Sendable {
    /// Nil when the phone was put down.
    var scrollingSince: Date?
    var hasHeadphones = false
    /// Nil until you have made your own.
    var look: AvatarLook?
    var sent = Date.distantPast

    /// If "stop" never arrives, scrolling ends by itself after this long.
    static let longest: TimeInterval = 30 * 60

    init(scrollingSince: Date? = nil, hasHeadphones: Bool = false, look: AvatarLook? = nil, sent: Date = .distantPast) {
        self.scrollingSince = scrollingSince
        self.hasHeadphones = hasHeadphones
        self.look = look
        self.sent = sent
    }

    /// The watch and the iPhone can only send each other simple dictionaries.
    init?(_ message: [String: Any]) {
        guard let hasHeadphones = message["hasHeadphones"] as? Bool, let sent = message["sent"] as? Date else { return nil }
        let look = (message["look"] as? Data).flatMap { try? JSONDecoder().decode(AvatarLook.self, from: $0) }
        self.init(scrollingSince: message["scrollingSince"] as? Date, hasHeadphones: hasHeadphones, look: look, sent: sent)
    }

    var message: [String: Any] {
        var message: [String: Any] = ["hasHeadphones": hasHeadphones, "sent": sent]
        message["scrollingSince"] = scrollingSince
        message["look"] = look.flatMap { try? JSONEncoder().encode($0) }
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
