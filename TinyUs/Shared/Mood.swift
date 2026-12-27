//
//  Mood.swift
//  Shared by the watch app and the watch face widget
//
//  Her 8 moods, and a fair way to pick the next one.
//

/// The text after "=" is the name of the mood's pictures in Assets.
nonisolated enum Mood: String, CaseIterable, Sendable {
    case didIt = "did-it"
    case bigOne = "big-one"
    case funny
    case moment
    case avoidedIt = "avoided-it"
    case hardOne = "hard-one"
    case rest
    case treat

    static let frameCount = 9

    /// The one frame that shows the mood best, for people who turn motion off.
    var bestFrame: Int {
        switch self {
        case .didIt, .bigOne: 5
        case .avoidedIt, .rest: 7
        case .moment, .hardOne: 4
        case .funny, .treat: 3
        }
    }

    func picture(_ frame: Int) -> String {
        "Stickers/\(rawValue)-\(frame)"
    }
}

/// Like drawing names from a bag: everything comes out once before any repeats.
struct Bag<Item: Equatable> {
    private let all: [Item]
    private var left: [Item] = []
    private var last: Item?

    init(_ all: [Item]) { self.all = all }

    mutating func next() -> Item {
        if left.isEmpty {
            left = all.shuffled()
            // Don't start a new bag with the one that just came out.
            if left.last == last { left.swapAt(0, left.count - 1) }
        }
        let item = left.removeLast()
        last = item
        return item
    }
}
