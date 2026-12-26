//
//  EdgeLine.swift
//  TinyUs Watch App
//
//  The soft line that travels around the edge of the screen: up the left side,
//  across the top, down the right side and back along the bottom.
//  In the long breath out, everything after the left side is the breath out.
//

import SwiftUI

struct EdgeLine: View {
    /// Nil shows only the faint path.
    let moment: Breath.Moment?
    var isDimmed = false
    /// With Reduce Motion the line does not travel. One side glows at a time.
    var isStill = false

    private let thickness = 5.0
    private let inset = 5.0

    var body: some View {
        Canvas { context, size in
            let box = EdgePath(size: size, inset: inset)
            let style = StrokeStyle(lineWidth: thickness, lineCap: .butt)
            context.stroke(box.lap, with: .color(.softText.opacity(isDimmed ? 0.06 : 0.12)), style: style)
            guard let moment else { return }
            let strength = isDimmed ? 0.35 : 0.9

            if isStill {
                let ends = box.ends(of: moment)
                // Fades in and out, and is never fully gone.
                let glow = 0.3 + 0.7 * sin(moment.progress * .pi)
                context.stroke(
                    box.twoLaps.trimmedPath(from: ends.from / 2, to: ends.to / 2),
                    with: .color(.softText.opacity(strength * glow)), style: style
                )
                return
            }

            let head = box.head(at: moment)
            let tail = 0.3
            let tip = box.point(at: head)
            let middle = CGPoint(x: size.width / 2, y: size.height / 2)
            // Brightest at the tip, fading away behind it.
            let fade = GraphicsContext.Shading.conicGradient(
                Gradient(stops: [
                    .init(color: .softText.opacity(0), location: 0),
                    .init(color: .softText.opacity(0), location: 1 - tail),
                    .init(color: .softText.opacity(strength), location: 1),
                ]),
                center: middle,
                angle: .radians(atan2(tip.y - middle.y, tip.x - middle.x))
            )
            context.stroke(
                box.twoLaps.trimmedPath(from: (head + 1 - tail) / 2, to: (head + 1) / 2),
                with: fade, style: style
            )
            context.fill(
                Path(ellipseIn: CGRect(
                    x: tip.x - thickness / 2, y: tip.y - thickness / 2,
                    width: thickness, height: thickness
                )),
                with: .color(.softText.opacity(strength))
            )
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The path itself. It starts in the middle of the bottom left corner.
struct EdgePath {
    let lap: Path
    /// Going round twice means the line never has to jump at the start.
    let twoLaps: Path
    private let upright: Double
    private let across: Double

    init(size: CGSize, inset: Double) {
        let box = CGRect(origin: .zero, size: size).insetBy(dx: inset, dy: inset)
        // Measured on the 40, 42 and 49mm screens: bigger watches are rounder.
        let screenCorner = max(29, 29 + (size.width - 162) * 0.6)
        let r = min(max(screenCorner - inset + 1, 0), box.width / 2)

        func addLap(to path: inout Path) {
            func corner(_ x: Double, _ y: Double, _ from: Double, _ to: Double) {
                path.addArc(
                    center: CGPoint(x: x, y: y), radius: r,
                    startAngle: .degrees(from), endAngle: .degrees(to), clockwise: false
                )
            }
            corner(box.minX + r, box.maxY - r, 135, 180)
            corner(box.minX + r, box.minY + r, 180, 270)
            corner(box.maxX - r, box.minY + r, 270, 360)
            corner(box.maxX - r, box.maxY - r, 0, 90)
            corner(box.minX + r, box.maxY - r, 90, 135)
        }
        var one = Path(), two = Path()
        addLap(to: &one)
        addLap(to: &two)
        addLap(to: &two)
        lap = one
        twoLaps = two

        let curve = r * .pi / 2
        let whole = 2 * (box.width - 2 * r) + 2 * (box.height - 2 * r) + 4 * curve
        upright = (box.height - 2 * r + curve) / whole
        across = (box.width - 2 * r + curve) / whole
    }

    /// Where a side begins and ends, as a share of one lap.
    func ends(of moment: Breath.Moment) -> (from: Double, to: Double) {
        switch (moment.pattern, moment.side) {
        case (_, .breatheIn): (0, upright)
        case (.longOut, _): (upright, 1)
        case (.box, .holdFull): (upright, upright + across)
        case (.box, .breatheOut): (upright + across, 2 * upright + across)
        case (.box, .holdEmpty): (2 * upright + across, 1)
        }
    }

    /// The sides take a different time than their length suggests. So the line
    /// changes speed gently within a side, and always passes from one side to
    /// the next at the same speed: the average for the whole lap.
    func head(at moment: Breath.Moment) -> Double {
        let (from, to) = ends(of: moment)
        let seconds = moment.pattern.steps.first { $0.side == moment.side }?.seconds ?? 0
        let t = moment.progress, average = seconds / moment.pattern.roundTime
        return from + (to - from) * (3 * t * t - 2 * t * t * t)
            + average * (2 * t * t * t - 3 * t * t + t)
    }

    func point(at share: Double) -> CGPoint {
        twoLaps.trimmedPath(from: 0, to: max((share + 1) / 2, 0.001)).currentPoint ?? .zero
    }
}
