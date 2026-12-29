//
//  PhoneNews.swift
//  Shared by the iPhone app and the watch app
//
//  What the iPhone tells the watch: when you picked up your phone, whether you
//  wear headphones, what your avatar looks like, and your day. Not which app,
//  not what you listen to, not what your appointments are called.
//

import Foundation

nonisolated struct PhoneNews: Equatable, Codable, Sendable {
    /// Nil when the phone was put down.
    var scrollingSince: Date?
    var hasHeadphones = false
    /// Nil until you have made your own.
    var look: AvatarLook?
    var day: MyDay?
    var sent = Date.distantPast

    /// If "stop" never arrives, scrolling ends by itself after this long.
    static let longest: TimeInterval = 30 * 60

    init(scrollingSince: Date? = nil, hasHeadphones: Bool = false, look: AvatarLook? = nil, day: MyDay? = nil, sent: Date = .distantPast) {
        self.scrollingSince = scrollingSince
        self.hasHeadphones = hasHeadphones
        self.look = look
        self.day = day
        self.sent = sent
    }

    /// The watch and the iPhone can only send each other simple dictionaries.
    init?(_ message: [String: Any]) {
        guard let hasHeadphones = message["hasHeadphones"] as? Bool, let sent = message["sent"] as? Date else { return nil }
        func read<T: Decodable>(_ key: String) -> T? {
            (message[key] as? Data).flatMap { try? JSONDecoder().decode(T.self, from: $0) }
        }
        self.init(scrollingSince: message["scrollingSince"] as? Date, hasHeadphones: hasHeadphones, look: read("look"), day: read("day"), sent: sent)
    }

    var message: [String: Any] {
        var message: [String: Any] = ["hasHeadphones": hasHeadphones, "sent": sent]
        message["scrollingSince"] = scrollingSince
        message["look"] = look.flatMap { try? JSONEncoder().encode($0) }
        message["day"] = day.flatMap { try? JSONEncoder().encode($0) }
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
