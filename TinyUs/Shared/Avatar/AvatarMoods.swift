//
//  AvatarMoods.swift
//  Shared by the iPhone app, the watch app and the watch face widget
//
//  The 8 moods for an avatar, after a tap. Each one comes up, stays and goes
//  again. It only says what the eyes, brows, mouth, head and arms do. The face,
//  hair and clothes are the avatar's own.
//  The numbers are the same as in prototype/avatar.js.
//

import CoreGraphics
import Foundation

nonisolated extension Mood {
    /// How long one mood takes from start to end.
    static let length = 4.3
    /// The middle of a mood, for people who turn motion off.
    static let bestTime = 2.2

    func eyes(_ p: AvatarPen) -> AvatarPose.Eyes {
        let isOn = p.mood > 0.3
        return switch self {
        case .didIt: p.mood > 0.4 ? .happy : .open
        case .bigOne: isOn ? .wide : .open
        case .funny: isOn ? .happy : .open
        case .moment: p.mood > 0.7 ? .wink : .open
        case .avoidedIt: isOn ? .glance : .open
        case .hardOne: isOn ? .sad : .open
        case .rest: p.beat > 0.4 && p.beat < 3.9 ? .shut : .open
        case .treat: isOn ? .crossed : .open
        }
    }

    func mouth(_ p: AvatarPen) -> AvatarPose.Mouth {
        let isOn = p.mood > 0.3
        return switch self {
        case .didIt: isOn ? .grin : .smile
        case .bigOne: isOn ? .wow : .smile
        case .funny: p.mood > 0.2 ? .laugh : .smile
        case .moment: .grin
        case .avoidedIt: isOn ? .kiss : .smile
        case .hardOne: isOn ? .sad : .smile
        case .rest: p.beat > 0.4 && p.beat < 1.8 ? .yawn : .asleep
        case .treat: isOn ? .tongue : .smile
        }
    }

    /// How far her head tilts.
    func tilt(_ p: AvatarPen) -> Double {
        switch self {
        case .didIt: p.mood * (0.03 + sin(p.time * 3) * 0.02)
        case .bigOne: 0
        case .funny: p.mood * (-0.13 + sin(p.time * 2.2) * 0.03)
        case .moment: p.mood * 0.03
        case .avoidedIt: p.mood * 0.05
        case .hardOne: p.mood * -0.05
        case .rest: 0.13 * AvatarPen.ease((p.beat - 1.7) / 0.7) * (1 - AvatarPen.ease((p.beat - 3.8) / 0.5))
        case .treat: sin(p.time * 2.4) * 0.08 * p.mood
        }
    }

    /// How far each eyebrow turns and moves.
    func brows(_ p: AvatarPen) -> Brows {
        let u = p.mood
        switch self {
        case .didIt, .treat: return Brows(left: (0, -5 * u), right: (0, -5 * u))
        case .bigOne: return Brows(left: (-0.05 * u, -9 * u), right: (0.05 * u, -9 * u))
        case .funny: return Brows(left: (0, -4 * u), right: (0, -4 * u))
        case .moment: return Brows()
        case .avoidedIt: return Brows(left: (0.2 * u, 4 * u), right: (-0.2 * u, -3 * u))
        case .hardOne: return Brows(left: (-0.3 * u, -2 * u), right: (0.3 * u, -2 * u))
        case .rest:
            let u = AvatarPen.ease((p.beat - 0.3) / 0.3) * (1 - AvatarPen.ease((p.beat - 1.7) / 0.4))
            return Brows(left: (-0.08 * u, -6 * u), right: (0.08 * u, -6 * u))
        }
    }

    struct Brows {
        var left = (turn: 0.0, lift: 0.0), right = (turn: 0.0, lift: 0.0)
    }

    /// A little smaller, so there is room around her head.
    func begin(_ p: AvatarPen) {
        place(p, 160, 314, 0.93, 0.93, from: 178, 306)
        if self == .funny { p.c.translateBy(x: 0, y: sin(p.time * 11) * 0.9 * p.mood) }
    }

    /// Moves with her head.
    func drawOnFace(_ p: AvatarPen) {
        switch self {
        case .funny:
            tear(p, 114, 168, 7, turn: 0.5, p.mood)
            tear(p, 243, 152, 7, turn: -0.5, p.mood)
        case .hardOne:
            // One slow tear down the cheek.
            let u = min(1, max(0, (p.beat - 0.7) / 2.6))
            if u > 0, u < 1 { tear(p, 147 - u * 2, 174 + u * 26, 5.4, sin(u * .pi).squareRoot()) }
        default: break
        }
    }

    /// In front of her.
    func finish(_ p: AvatarPen) {
        let u = p.mood
        switch self {
        case .didIt:
            let y = 240 - u * 10
            cut(p) {
                p.forearm([[74, 350], [92, 300], [150, y + 18]])
                p.forearm([[300, 350], [284, 300], [226, y + 16]])
            }
            p.hand(166, y, turn: 0.3, size: 1.08)
            p.hand(209, y - 2, turn: -0.3, size: 1.08, flipped: true)
            sparks(p, 262, 74, turn: 0.8)
            star(p, 52, 84, 11, points: 4)
        case .bigOne:
            let d = (1 - u) * 56
            cut(p) {
                p.forearm([[62, 346], [72, 290 + d * 0.6], [112, 222 + d]])
                p.forearm([[306, 346], [298, 284 + d * 0.6], [251, 212 + d]])
                p.hand(119, 203 + d, turn: 0.35, size: 1.12)
                p.hand(245, 194 + d, turn: -0.35, size: 1.12, flipped: true)
            }
            sparks(p, 264, 76, turn: 0.8)
            star(p, 54, 80, 12, points: 4)
            star(p, 72, 56, 6.5, points: 4)
        case .funny:
            cut(p) { crossArms(p, 290) }
            sparks(p, 262, 70, turn: 0.8)
        case .moment:
            cut(p) { drawCamera(p) }
            sparks(p, 264, 86, turn: 0.9)
        case .avoidedIt:
            cut(p) { crossArms(p, 284 + p.breath * 1.2) }
            drawPuff(p)
        case .hardOne:
            cut(p) {
                p.forearm([[62, 346], [74, 286], [114, 226]])
                p.forearm([[306, 346], [294, 280], [250, 216]])
            }
            p.hand(121, 209, turn: 0.4, size: 1.08)
            p.hand(244, 200, turn: -0.4, size: 1.08, flipped: true)
        case .rest:
            cut(p) { drawHug(p) }
            star(p, 274, 60 + sin(p.time) * 2, 11, points: 5, turn: 0.2)
            star(p, 290, 86 + sin(p.time + 1) * 2, 5.5, points: 5, turn: -0.1)
        case .treat:
            let d = (1 - u) * 70, w = sin(p.time * 2.4) * 0.08
            cut(p) {
                p.forearm([[66, 352], [72, 306 + d * 0.5], [96, 262 + d]])
                p.forearm([[304, 352], [298, 304 + d * 0.5], [274, 258 + d]])
                peace(p, 99, 245 + d, turn: -0.12 + w, size: 1)
                peace(p, 270, 241 + d, turn: 0.12 + w, size: 1, flipped: true)
            }
            sparks(p, 262, 72, turn: 0.8)
        }
    }
}

// MARK: - Small things around her

nonisolated private let sparkInk: Ink = 0xd6b97c

/// Everything inside is as see-through as the mood is far.
nonisolated private func faded(_ p: AvatarPen, _ alpha: Double, _ draw: () -> Void) {
    p.c.saveGState()
    p.c.setAlpha(alpha)
    draw()
    p.c.restoreGState()
}

nonisolated private func sparks(_ p: AvatarPen, _ x: Double, _ y: Double, turn: Double) {
    faded(p, p.mood) {
        p.c.translateBy(x: x, y: y)
        p.c.rotate(by: turn)
        for (a, length) in [(-0.5, 11.0), (0, 15), (0.5, 11)] {
            let ray = p.straight(sin(a) * 13, -cos(a) * 13, sin(a) * (13 + length), -cos(a) * (13 + length))
            p.line(ray, .outline, 8)
            p.line(ray, sparkInk, 4.4)
        }
    }
}

/// 4 points is a sparkle, 5 is a star.
nonisolated private func star(_ p: AvatarPen, _ x: Double, _ y: Double, _ r: Double, points: Int, turn: Double = 0) {
    let shape = p.path(through: (0..<points * 2).map { i in
        let a = Double(i) * .pi / Double(points) - .pi / 2 + turn
        let far = i % 2 == 0 ? r : r * (points == 4 ? 0.3 : 0.5)
        return CGPoint(x: x + cos(a) * far, y: y + sin(a) * far)
    })
    faded(p, p.mood) {
        p.line(shape, .outline, 4.4)
        p.fill(shape, sparkInk)
    }
}

nonisolated private func tear(_ p: AvatarPen, _ x: Double, _ y: Double, _ r: Double, turn: Double = 0, _ alpha: Double) {
    faded(p, alpha) {
        p.c.translateBy(x: x, y: y)
        p.c.rotate(by: turn)
        p.c.scaleBy(x: r, y: r)
        let drop = "M0 -1.7C0.5 -0.7 1 -0.2 1 0.3C1 0.85 0.55 1.3 0 1.3C-0.55 1.3 -1 0.85 -1 0.3C-1 -0.2 -0.5 -0.7 0 -1.7Z"
        p.line(drop, 0x51718a, 2.4 / r)
        p.fill(drop, 0xa9c6d8)
        p.line("M-0.4 0.1V0.4", 0xffffff, 1.8 / r, 0.8)
    }
}

nonisolated private func crossArms(_ p: AvatarPen, _ y: Double) {
    p.forearm([[306, 330], [266, y + 20], [134, y - 16]])
    p.hand(125, y - 19, turn: -1.2, size: 0.95)
    p.forearm([[56, 330], [98, y + 22], [224, y - 1]])
    p.hand(234, y - 4, turn: 1.3, size: 0.95)
}

nonisolated private func drawPuff(_ p: AvatarPen) {
    let b = sin(p.time * 1.6) * 2, puff = CGMutablePath(), ink: Ink = 0xb98f93
    for (x, y, r) in [(268.0, 62.0, 9.0), (281, 53, 10), (285, 67, 8)] { puff.addPath(p.dot(x, y + b, r)) }
    faded(p, p.mood) {
        p.line(puff, .outline, 5)
        p.fill(puff, ink)
        let tail = p.straight(257, 75 + b, 251, 80 + b)
        p.line(tail, .outline, 6)
        p.line(tail, ink, 3)
    }
}

nonisolated private func drawCamera(_ p: AvatarPen) {
    let u = p.mood, y = 278 - u * 104, x = 184 - u * 26, body: Ink = 0x4c4854
    p.forearm([[58, 350], [66, 300 - u * 22], [x - 54, y + 34]])
    p.forearm([[312, 350], [318, 300 - u * 22], [x + 62, y + 34]])
    p.c.saveGState()
    // From here, 0 is the middle of the camera.
    p.c.translateBy(x: x, y: y)
    p.line("M-21 -28L-14 -44H14L21 -28Z", .outline, 5)
    p.fill("M-21 -28L-14 -44H14L21 -28Z", body)
    let box = CGPath(roundedRect: CGRect(x: -49, y: -30, width: 98, height: 64), cornerWidth: 11, cornerHeight: 11, transform: nil)
    p.line(box, .outline, 5)
    p.fill(box, body)
    p.within(box) {
        p.glow(-28, -20, 44, 0x8d8798, 0x88)
        p.line("M-60 22H60", 0x37333d, 7, 0.6)
    }
    p.line(p.dot(0, 3, 25), .outline, 5)
    p.fill(p.dot(0, 3, 25), 0x6b6675)
    p.fill(p.dot(0, 3, 18), 0x2b2831)
    p.fill(p.dot(0, 3, 11), 0x454a63)
    p.fill(p.dot(-6, -3, 3.6), 0xffffff, 0.67)
    p.fill(p.dot(36, -19, 3.4), 0xb98f8f)
    p.c.restoreGState()
    p.hand(x - 51, y + 10, turn: 0.4, size: 1.05)
    p.hand(x + 53, y + 10, turn: -0.4, size: 1.05, flipped: true)
}

/// Hugs a pillow. First one hand comes up for the yawn.
nonisolated private func drawHug(_ p: AvatarPen) {
    let b = p.breath * 1.4
    let y = AvatarPen.ease((p.beat - 0.2) / 0.4) * (1 - AvatarPen.ease((p.beat - 1.7) / 0.6))
    let pillow = p.still([[104, 250 + b], [98, 290], [106, 330], [190, 336], [272, 330], [280, 286], [270, 246 + b], [190, 240 + b], [104, 250 + b]])
    p.line(pillow, .outline, 4.6)
    p.fill(pillow, 0xd5cabb)
    p.within(pillow) {
        p.glow(150, 262, 60, 0xffffff, 0x55)
        p.glow(262, 310, 60, 0x8a7565, 0x66)
        p.line(p.arc(118, 262 + b, 132, 268, 138, 280), 0x9c8d7e, 2, 0.7)
        p.line(p.arc(258, 258 + b, 246, 266, 242, 276), 0x9c8d7e, 2, 0.7)
    }
    p.forearm([[58, 344], [92, 306 + b], [166, 290 + b]])
    p.hand(178, 288 + b, turn: 1.3, size: 0.98)
    p.forearm([[318, 344], [304 - y * 4, 302 - y * 18 + b], [238 - y * 8, 284 - y * 58 + b]])
    p.hand(228 - y * 10, 278 - y * 70 + b, turn: -1.2 + y * 0.8, size: 0.98, flipped: true)
}
