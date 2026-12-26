//
//  BoxBreath.swift
//  TinyUs Watch App
//
//  The timing of box breathing, as plain maths. No screen and no taps here.
//

import Foundation

struct BoxBreath: Equatable {
    /// The four sides of the box, in order.
    enum Side: Int, CaseIterable {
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

    let rounds: Int
    var sideTime = 4.0
    /// A quiet moment to get ready before the first breath in.
    var readyTime = 4.0

    /// Whole rounds only, so it never stops in the middle of a breath.
    /// 1, 3 and 5 minutes become 4, 11 and 19 rounds of 16 seconds.
    init(minutes: Int) {
        rounds = Int((Double(minutes) * 60 / 16).rounded())
    }

    var sideCount: Int { rounds * Side.allCases.count }
    var length: Double { readyTime + Double(sideCount) * sideTime }

    /// When a side starts, in seconds from the beginning.
    func start(ofSide index: Int) -> Double { readyTime + Double(index) * sideTime }

    /// Nil while getting ready, and after the end.
    func moment(at seconds: Double) -> Moment? {
        let sides = (seconds - readyTime) / sideTime
        guard sides >= 0, sides < Double(sideCount) else { return nil }
        return Moment(
            side: Side.allCases[Int(sides) % Side.allCases.count],
            progress: sides - sides.rounded(.down)
        )
    }
}
