//
//  AvatarMoments.swift
//  Shared by the iPhone app, the watch app and the watch face widget
//
//  Little things she does when nothing else is going on.
//  The numbers are the same as in prototype/avatar.js.
//

import CoreGraphics
import Foundation

nonisolated enum Moment: String, CaseIterable, Sendable {
    case selfie, music, pouting, posing, bubblegum, daydreaming
}

nonisolated extension Moment {
    /// Moves the whole figure a little.
    func begin(_ p: AvatarPen) {
        switch self {
        case .selfie: place(p, 148, 314, turn: -0.05 + sin(p.time * 0.9) * 0.015, 0.9, 0.9, from: 180, 306)
        case .posing: place(p, 160, 314, turn: 0.05 + sin(p.time * 1.1) * 0.03, 0.94, 0.94, from: 172, 306)
        default: break
        }
    }

    /// In front of her.
    func finish(_ p: AvatarPen) {
        switch self {
        case .selfie: drawSelfie(p)
        case .pouting:
            let b = p.breath * 1.2
            cut(p) {
                p.forearm([[296, 340], [270, 296 + b], [150, 284 + b]])
                p.hand(140, 283 + b, turn: -1.4, size: 0.95)
                p.forearm([[66, 340], [98, 300 + b], [226, 276 + b]])
                p.hand(236, 273 + b, turn: 1.3, size: 0.95)
            }
        case .posing:
            cut(p) { p.forearm([[286, 350], [312, 284], [278, 222]]) }
            peace(p, 268, 206, turn: -0.55, size: 1.05)
        case .daydreaming:
            cut(p) {
                p.forearm([[62, 346], [74, 284], [112, 222]])
                p.forearm([[306, 346], [294, 278], [250, 212]])
            }
            p.hand(119, 205, turn: 0.4, size: 1.08)
            p.hand(244, 196, turn: -0.4, size: 1.08, flipped: true)
            drawThought(p)
        case .music: Headphones.drawNotes(p)
        case .bubblegum: break
        }
    }

    /// Drawn with her head, in front of a scarf.
    static func drawGum(_ p: AvatarPen) {
        let r = 3 + p.gum * 22, bubble = p.dot(189, 184 + r * 0.45, r)
        p.line(bubble, .outline, 4)
        p.fill(bubble, 0xc495a2)
        p.within(bubble) { p.glow(189 - r * 0.35, 184 + r * 0.1, r * 0.8, 0xf0d5dc, 0x99) }
    }

    private func drawSelfie(_ p: AvatarPen) {
        let y = sin(p.time * 1.1) * 2
        cut(p) {
            p.forearm([[288, 352], [336, 278], [318, 186 + y]])
            p.forearm([[70, 346], [62, 284], [92, 238]])
        }
        p.c.saveGState()
        p.c.translateBy(x: 306, y: 132 + y)
        p.c.rotate(by: 0.2)
        let phone = CGPath(roundedRect: CGRect(x: -20, y: -37, width: 40, height: 74), cornerWidth: 8, cornerHeight: 8, transform: nil)
        p.line(phone, .outline, 4.6)
        p.fill(phone, 0x5d6275)
        p.within(phone) { p.glow(-8, -22, 42, 0x9aa0b8, 0x88) }
        p.fill(CGPath(roundedRect: CGRect(x: -15, y: -32, width: 15, height: 15), cornerWidth: 4.5, cornerHeight: 4.5, transform: nil), 0x3b3e4d)
        p.fill(p.dot(-7.5, -24.5, 3.4), 0x8b90a6)
        p.c.restoreGState()
        p.hand(314, 168 + y, turn: -0.2, flipped: true)
        peace(p, 96, 226, turn: -0.2, size: 0.95)
    }

    private func drawThought(_ p: AvatarPen) {
        let b = sin(p.time * 0.8) * 2, ink: Ink = 0xbdb2d0
        p.fill(p.dot(238, 82 + b * 0.5, 3), ink, 0.8)
        p.fill(p.dot(248, 68 + b * 0.5, 4.6), ink, 0.8)
        let cloud = CGMutablePath()
        for (x, y, r) in [(258.0, 44.0, 10.0), (272, 36, 13), (287, 42, 11), (273, 48, 12)] { cloud.addPath(p.dot(x, y + b, r)) }
        p.fill(cloud, ink, 0.8)
        p.fill(p.shape {
            $0.move(to: CGPoint(x: 273, y: 53 + b))
            $0.addCurve(to: CGPoint(x: 273, y: 41 + b), control1: CGPoint(x: 263, y: 45 + b), control2: CGPoint(x: 265, y: 37 + b))
            $0.addCurve(to: CGPoint(x: 273, y: 53 + b), control1: CGPoint(x: 281, y: 37 + b), control2: CGPoint(x: 283, y: 45 + b))
        }, 0xa8707c, 0.8)
    }
}

/// Two fingers up.
nonisolated func peace(_ p: AvatarPen, _ x: Double, _ y: Double, turn: Double, size: Double, flipped: Bool = false) {
    p.c.saveGState()
    p.c.translateBy(x: x, y: y)
    p.c.rotate(by: turn)
    p.c.scaleBy(x: flipped ? -size : size, y: size)
    p.line("M-6 -8L-13 -35M4 -10L11 -36", .outline, 15)
    p.line("M-6 -8L-13 -35M4 -10L11 -36", p.skin.base, 10.6)
    p.c.restoreGState()
    p.hand(x, y, turn: turn, size: size, flipped: flipped)
}
