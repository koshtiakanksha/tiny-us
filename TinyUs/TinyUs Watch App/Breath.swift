//
//  Breath.swift
//  TinyUs Watch App
//
//  The timing of breathing together, as plain maths. No screen and no taps here.
//

import Foundation

struct Breath: Equatable {
    /// The ways to breathe. A new one only needs its steps here.
    enum Pattern: CaseIterable {
        case box, longOut

        var name: String {
            switch self {
            case .box: "Box breath"
            case .longOut: "Long breath out"
            }
        }

        var hint: String {
            switch self {
            case .box: "in 4, hold 4, out 4, hold 4"
            case .longOut: "in 4, out 8"
            }
        }

        /// One round, in seconds.
        var steps: [(side: Side, seconds: Double)] {
            switch self {
            case .box: [(.breatheIn, 4), (.holdFull, 4), (.breatheOut, 4), (.holdEmpty, 4)]
            case .longOut: [(.breatheIn, 4), (.breatheOut, 8)]
            }
        }

        var roundTime: Double { steps.reduce(0) { $0 + $1.seconds } }
    }

    enum Side {
        case breatheIn, holdFull, breatheOut, holdEmpty

        var words: String {
            switch self {
            case .breatheIn: "breathe in"
            case .breatheOut: "breathe out"
            case .holdFull, .holdEmpty: "hold"
            }
        }
    }

    /// Where we are at one moment.
    struct Moment: Equatable {
        var pattern: Pattern
        var side: Side
        /// 0 at the start of the side, 1 at its end.
        var progress: Double

        /// How full her lungs are, from 0 to 1. It starts and ends each breath
        /// slowly, like a real one.
        var fullness: Double {
            let smooth = 0.5 - 0.5 * cos(progress * .pi)
            switch side {
            case .breatheIn: return smooth
            case .holdFull: return 1
            case .breatheOut: return 1 - smooth
            case .holdEmpty: return 0
            }
        }
    }

    let pattern: Pattern
    let rounds: Int
    /// A quiet moment to get ready before the first breath in.
    var readyTime = 4.0
    /// 1 is real time. Tests use a smaller number to go faster.
    var pace = 1.0

    /// Whole rounds only, so it never stops in the middle of a breath. For the
    /// box, 1, 3 and 5 minutes become 4, 11 and 19 rounds of 16 seconds.
    init(_ pattern: Pattern, minutes: Int) {
        self.pattern = pattern
        rounds = Int((Double(minutes) * 60 / pattern.roundTime).rounded())
    }

    var sideCount: Int { rounds * pattern.steps.count }
    var length: Double { (readyTime + Double(rounds) * pattern.roundTime) * pace }

    func side(at index: Int) -> Side { pattern.steps[index % pattern.steps.count].side }

    /// When a side starts, in seconds from the beginning.
    func start(ofSide index: Int) -> Double {
        let steps = pattern.steps
        let before = steps.prefix(index % steps.count).reduce(0) { $0 + $1.seconds }
        return (readyTime + Double(index / steps.count) * pattern.roundTime + before) * pace
    }

    /// Nil while getting ready, and after the end.
    func moment(at seconds: Double) -> Moment? {
        let time = seconds / pace - readyTime
        guard time >= 0, time < Double(rounds) * pattern.roundTime else { return nil }
        var left = time.truncatingRemainder(dividingBy: pattern.roundTime)
        for step in pattern.steps {
            if left < step.seconds {
                return Moment(pattern: pattern, side: step.side, progress: left / step.seconds)
            }
            left -= step.seconds
        }
        return nil
    }
}
