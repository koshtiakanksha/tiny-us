//
//  Grounding.swift
//  TinyUs Watch App
//
//  5-4-3-2-1: noticing what is around you, one sense at a time. This is only
//  the order and the words. Nothing is timed, counted or saved.
//

import Foundation

struct Grounding: Equatable {
    enum Sense: String, CaseIterable {
        case see, touch, hear, smell, taste
    }

    /// How many senses are done.
    private(set) var done = 0

    /// Nil at the end.
    var sense: Sense? { done < Sense.allCases.count ? Sense.allCases[done] : nil }
    var isFinished: Bool { sense == nil }
    /// From 0 to 1, for the line around the edge.
    var progress: Double { Double(done) / Double(Sense.allCases.count) }

    var words: String {
        guard let sense else { return "You're right here.\nSo am I." }
        let count = Sense.allCases.count - done
        return "\(count) \(count == 1 ? "thing" : "things")\nyou can \(sense.rawValue)"
    }

    mutating func next() {
        if !isFinished { done += 1 }
    }
}
