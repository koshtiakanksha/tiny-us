//
//  AvatarPen.swift
//  Shared by the watch app and the watch face widget
//
//  The drawing tools for avatars: lines, soft glows, and locks of hair.
//  Everything is drawn in the stickers' own 320 x 320 space.
//

import CoreGraphics
import Foundation

/// A colour. Written like on the web: 0x2a1917.
nonisolated struct Ink: ExpressibleByIntegerLiteral, Equatable, Sendable {
    var r, g, b: Double

    init(integerLiteral hex: Int) {
        r = Double(hex >> 16 & 0xff) / 255
        g = Double(hex >> 8 & 0xff) / 255
        b = Double(hex & 0xff) / 255
    }

    func mixed(with other: Ink, _ amount: Double) -> Ink {
        var ink = self
        ink.r += (other.r - r) * amount
        ink.g += (other.g - g) * amount
        ink.b += (other.b - b) * amount
        return ink
    }

    func cg(_ alpha: Double = 1) -> CGColor {
        CGColor(colorSpace: Self.space, components: [r, g, b, alpha])!
    }

    static let space = CGColorSpace(name: CGColorSpace.sRGB)!
    static let outline: Ink = 0x2a1917
}

/// One colour with its darker and lighter shade.
nonisolated struct Tones {
    var base, dark, light: Ink

    static func skin(_ c: Ink) -> Tones {
        Tones(base: c, dark: c.mixed(with: 0x6b2a1a, 0.32), light: c.mixed(with: 0xb52f35, 0.45))
    }
    static func hair(_ c: Ink) -> Tones {
        Tones(base: c, dark: c.mixed(with: 0x0c0506, 0.45), light: c.mixed(with: 0xe8cfc6, 0.42))
    }
    static func cloth(_ c: Ink) -> Tones {
        Tones(base: c, dark: c.mixed(with: 0x4a2a14, 0.36), light: c.mixed(with: 0xfff4dd, 0.36))
    }
}

/// Holds the page being drawn on, the colours, and how far she has moved.
nonisolated final class AvatarPen {
    typealias Points = [[Double]]

    let c: CGContext
    var skin, hair, cloth, scarf: Tones
    /// Her breath and her sway, each from -1 to 1.
    let breath, sway: Double
    let time: Double

    init(_ context: CGContext, look: AvatarLook, pose: AvatarPose = .hanging, time: Double) {
        c = context
        self.time = time
        // Asleep she breathes slower and hardly sways.
        let isAsleep = pose == .sleeping
        breath = sin(time * 1.15 * (isAsleep ? 0.6 : 1))
        sway = sin(time * 0.8) * (isAsleep ? 0.35 : 1)
        let clothInk = AvatarColours.pick(look.clothColour, from: AvatarColours.cloth)
        skin = .skin(AvatarColours.pick(look.skin, from: AvatarColours.skin))
        hair = .hair(AvatarColours.pick(look.hairColour, from: AvatarColours.hair))
        cloth = .cloth(clothInk)
        // A scarf or hat is a lighter shade of the clothes, so the two don't melt together.
        scarf = .cloth(clothInk.mixed(with: 0xefe2d2, 0.3))
        c.setLineCap(.round)
        c.setLineJoin(.round)
    }

    // MARK: Moving

    /// Her steps, and how high the cup and the arms are, from 0 to 1.
    static let pace = 5.2
    var step: Double { time * Self.pace }
    var sip: Double { Self.lift(time, 1.1, 1.5, 1.1, 2.6) }
    var reach: Double { Self.lift(time, 1.4, 2.2, 1.4, 1.2) }

    /// Seconds since a mood began, and how far it has come up, from 0 to 1.
    var beat: Double { min(time, Mood.length) }
    var mood: Double { Self.lift(min(time, Mood.length - 0.01), 0.35, 2.8, 0.45, 0.7) }

    /// How big the bubble of gum is.
    var gum: Double { Self.lift(time, 2.2, 1, 0.7, 1.6) }

    /// Starts and ends softly.
    static func ease(_ x: Double) -> Double {
        let x = min(1, max(0, x))
        return x * x * (3 - 2 * x)
    }

    /// Goes up, stays, comes down and rests, again and again.
    private static func lift(_ time: Double, _ up: Double, _ stay: Double, _ down: Double, _ rest: Double) -> Double {
        let t = time.truncatingRemainder(dividingBy: up + stay + down + rest)
        if t < up { return ease(t / up) }
        if t < up + stay { return 1 }
        return t < up + stay + down ? 1 - ease((t - up - stay) / down) : 0
    }

    /// Hair follows the head a moment later, and the lower it hangs, the later.
    func late(_ y: Double) -> Double { sin(time * 0.8 - 0.5 - (y - 60) / 170) }

    func warp(_ p: [Double]) -> CGPoint {
        let k = max(0, (p[1] - 70) / 230)
        return CGPoint(x: p[0] + late(p[1]) * 7 * k * pow(k, 0.3), y: p[1])
    }

    // MARK: Basic tools

    func fill(_ path: CGPath, _ ink: Ink, _ alpha: Double = 1) {
        c.setFillColor(ink.cg(alpha))
        c.addPath(path)
        c.fillPath()
    }

    func line(_ path: CGPath, _ ink: Ink = .outline, _ width: Double = 2.4, _ alpha: Double = 1) {
        c.setStrokeColor(ink.cg(alpha))
        c.setLineWidth(width)
        c.addPath(path)
        c.strokePath()
    }

    func fill(_ d: String, _ ink: Ink, _ alpha: Double = 1) { fill(SVG.path(d), ink, alpha) }
    func line(_ d: String, _ ink: Ink = .outline, _ width: Double = 2.4, _ alpha: Double = 1) {
        line(SVG.path(d), ink, width, alpha)
    }

    /// A soft round spot of colour that fades to nothing.
    func glow(_ x: Double, _ y: Double, _ radius: Double, _ ink: Ink, _ alpha: Int) {
        let colours = [ink.cg(Double(alpha) / 255), ink.cg(0)] as CFArray
        guard let fade = CGGradient(colorsSpace: Ink.space, colors: colours, locations: [0, 1]) else { return }
        let middle = CGPoint(x: x, y: y)
        c.drawRadialGradient(fade, startCenter: middle, startRadius: 0, endCenter: middle, endRadius: radius, options: [])
    }

    /// Everything drawn inside stays inside the shape.
    func within(_ path: CGPath, evenOdd: Bool = false, _ draw: () -> Void) {
        c.saveGState()
        c.addPath(path)
        c.clip(using: evenOdd ? .evenOdd : .winding)
        draw()
        c.restoreGState()
    }

    // MARK: Shapes

    func oval(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double, turn: Double = 0) -> CGPath {
        var place = CGAffineTransform(translationX: x, y: y).rotated(by: turn)
        return CGPath(ellipseIn: CGRect(x: -rx, y: -ry, width: rx * 2, height: ry * 2), transform: &place)
    }

    func dot(_ x: Double, _ y: Double, _ r: Double) -> CGPath { oval(x, y, r, r) }

    /// A curve with one bend.
    func arc(_ x: Double, _ y: Double, _ bx: Double, _ by: Double, _ ex: Double, _ ey: Double) -> CGPath {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: x, y: y))
        path.addQuadCurve(to: CGPoint(x: ex, y: ey), control: CGPoint(x: bx, y: by))
        return path
    }

    func straight(_ x: Double, _ y: Double, _ ex: Double, _ ey: Double) -> CGPath {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: x, y: y))
        path.addLine(to: CGPoint(x: ex, y: ey))
        return path
    }

    /// A smooth curve through all the points (a Catmull-Rom spline).
    func smooth(_ p: [CGPoint]) -> [CGPoint] {
        let steps = 9
        var out: [CGPoint] = []
        out.reserveCapacity(p.count * steps)
        for i in 0..<(p.count - 1) {
            let a = p[max(0, i - 1)], b = p[i], d = p[i + 1], e = p[min(p.count - 1, i + 2)]
            for j in 0..<steps {
                let u = Double(j) / Double(steps), u2 = u * u, u3 = u2 * u
                func at(_ a: Double, _ b: Double, _ d: Double, _ e: Double) -> Double {
                    let one = (d - a) * u
                    let two = (2 * a - 5 * b + 4 * d - e) * u2
                    let three = (3 * b - a - 3 * d + e) * u3
                    return 0.5 * (2 * b + one + two + three)
                }
                out.append(CGPoint(x: at(a.x, b.x, d.x, e.x), y: at(a.y, b.y, d.y, e.y)))
            }
        }
        out.append(p[p.count - 1])
        return out
    }

    func path(through points: [CGPoint], closed: Bool = true) -> CGPath {
        let path = CGMutablePath()
        path.addLines(between: points)
        if closed { path.closeSubpath() }
        return path
    }

    func blob(_ points: Points) -> CGPath { path(through: smooth(points.map(warp))) }

    // MARK: Hair

    /// The dark mass behind everything.
    func mass(_ points: Points) {
        let shape = blob(points)
        line(shape, 0x120d0e, 2, 0.6)
        fill(shape, hair.dark)
    }

    /// One lock of hair: a ribbon that is thin at the tip, with lighter and
    /// darker strands inside.
    func lock(_ points: Points, _ width: Double, root: Double = 0.55, strands: Bool = true, outline: Double = 2) {
        let s = smooth(points.map(warp)), n = s.count - 1
        // For every point: which way is sideways, and how wide the lock is there.
        let side: [CGPoint] = s.indices.map { i in
            let a = s[max(0, i - 1)], b = s[min(n, i + 1)]
            let length = max(hypot(b.x - a.x, b.y - a.y), 0.0001)
            let u = Double(i) / Double(n)
            let wide = u < 0.35
                ? root + (1 - root) * sin(u / 0.35 * .pi / 2)
                : pow(max(0, cos((u - 0.35) / 0.65 * .pi / 2)), 0.75)
            let k = width / 2 * wide / length
            return CGPoint(x: -(b.y - a.y) * k, y: (b.x - a.x) * k)
        }
        func strand(_ k: Double, _ from: Double = 0, _ to: Double = 1) -> CGPath {
            path(through: s.indices.compactMap { i in
                let u = Double(i) / Double(n)
                return u < from || u > to ? nil : CGPoint(x: s[i].x + side[i].x * k, y: s[i].y + side[i].y * k)
            }, closed: false)
        }
        let edge = s.indices.map { CGPoint(x: s[$0].x + side[$0].x, y: s[$0].y + side[$0].y) }
            + s.indices.reversed().map { CGPoint(x: s[$0].x - side[$0].x, y: s[$0].y - side[$0].y) }
        let shape = path(through: edge)
        line(path(through: edge, closed: false), hair.dark, outline * 1.5, 0.85)
        fill(shape, hair.base)
        guard strands else { return }
        within(shape) {
            // Broad and see-through first, so it reads as soft paint and not as stripes.
            line(strand(0.85), hair.dark, width * 0.42, 0.3)
            line(strand(0.95), hair.dark, width * 0.2, 0.35)
            line(strand(-0.3, 0.1, 0.85), hair.light, width * 0.5, 0.12)
            line(strand(-0.35, 0.16, 0.62), hair.light, width * 0.26, 0.17)
            line(strand(-0.4, 0.24, 0.5), hair.light, width * 0.1, 0.3)
            line(strand(0.25, 0.1, 0.95), hair.dark, 0.9, 0.45)
            line(strand(-0.65, 0.3, 1), hair.dark, 0.8, 0.35)
        }
    }

    /// A smooth sheet of hair between two edges. The strands flow from one to the other.
    func sheet(_ outer: Points, _ inner: Points, _ count: Int = 6) {
        let a = smooth(outer.map(warp)), b = smooth(inner.map(warp))
        let shape = CGMutablePath()
        shape.addLines(between: a)
        // A soft, slightly uneven hem with rounded corners.
        let one = a[a.count - 1], two = b[b.count - 1]
        func hem(_ u: Double, _ y: Double) -> CGPoint { CGPoint(x: one.x + (two.x - one.x) * u, y: y) }
        shape.addQuadCurve(to: hem(0.22, one.y + 8), control: hem(0.04, one.y + 8))
        shape.addQuadCurve(to: hem(0.5, one.y + 5), control: hem(0.4, one.y + 10))
        shape.addQuadCurve(to: hem(0.86, two.y + 6), control: hem(0.7, two.y + 10))
        shape.addQuadCurve(to: hem(1, two.y - 6), control: hem(1, two.y + 4))
        for point in b.dropLast().reversed() { shape.addLine(to: point) }
        shape.closeSubpath()
        func strand(_ u: Double) -> CGPath {
            path(through: zip(a, b).map { CGPoint(x: $0.x + ($1.x - $0.x) * u, y: $0.y + ($1.y - $0.y) * u) }, closed: false)
        }
        line(shape, hair.dark, 3)
        fill(shape, hair.base)
        within(shape) {
            line(strand(0), hair.dark, 9, 0.35)
            line(strand(1), hair.dark, 11, 0.35)
            line(strand(0.38), hair.light, 13, 0.13)
            line(strand(0.34), hair.light, 6, 0.15)
            line(strand(0.74), hair.light, 5, 0.12)
            for i in 1..<count {
                let odd = i % 2 == 1
                line(strand(Double(i) / Double(count) + (odd ? 0.03 : -0.02)), hair.dark, odd ? 1.5 : 0.9, 0.5)
            }
            line(strand(0.3), hair.light, 1.1, 0.35)
            line(strand(0.42), hair.light, 0.9, 0.3)
        }
    }

    func curl(_ px: Double, _ py: Double, _ r: Double, _ turn: Double) {
        let middle = warp([px, py]), x = middle.x, y = middle.y
        func at(_ a: Double, _ k: Double) -> CGPoint {
            CGPoint(x: x + cos(turn + a) * r * k, y: y + sin(turn + a) * r * k)
        }
        func swirl(_ k: Double) -> CGPath {
            let path = CGMutablePath()
            path.move(to: at(2.6, 1.1))
            path.addCurve(to: at(-0.9, k * 0.62), control1: at(1.5, k), control2: at(0.1, k))
            return path
        }
        let shape = oval(x, y, r, r * 0.86, turn: turn)
        line(shape, hair.dark, 2.2)
        fill(shape, hair.base)
        within(shape) {
            line(swirl(1.15), hair.dark, r * 0.34, 0.35)
            line(swirl(0.5), hair.light, r * 0.34, 0.2)
            line(swirl(0.56), hair.light, 1.3, 0.4)
            line(swirl(0.82), hair.dark, 1.3, 0.65)
            line(swirl(0.16), hair.dark, 1.2, 0.55)
        }
    }
}

/// Reads the drawing language of web pictures, such as "M10 20L30 40Z", so the
/// shapes can stay exactly as they are in prototype/avatar.js.
nonisolated enum SVG {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var known: [String: CGPath] = [:]

    static func path(_ d: String) -> CGPath {
        lock.lock()
        defer { lock.unlock() }
        if let path = known[d] { return path }
        let path = read(d)
        known[d] = path
        return path
    }

    private static func read(_ d: String) -> CGPath {
        let path = CGMutablePath()
        let text = Array(d.utf8)
        var i = 0, command = UInt8(ascii: "M"), now = CGPoint.zero
        func isLetter(_ c: UInt8) -> Bool { (65...90).contains(c) || (97...122).contains(c) }
        func skip() { while i < text.count, text[i] == 32 || text[i] == 44 { i += 1 } }
        func number() -> Double {
            skip()
            let start = i
            if i < text.count, text[i] == 45 { i += 1 }
            while i < text.count, (48...57).contains(text[i]) || text[i] == 46 { i += 1 }
            return Double(String(decoding: text[start..<i], as: UTF8.self)) ?? 0
        }
        while true {
            skip()
            guard i < text.count else { break }
            if isLetter(text[i]) {
                command = text[i]
                i += 1
                if command | 32 == UInt8(ascii: "z") { path.closeSubpath(); continue }
            }
            // Small letters mean "from where the pen is now".
            let from = command >= 97 ? now : .zero
            func point() -> CGPoint {
                let x = number(), y = number()
                return CGPoint(x: from.x + x, y: from.y + y)
            }
            switch command | 32 {
            case UInt8(ascii: "m"): now = point(); path.move(to: now); command = command >= 97 ? 108 : 76
            case UInt8(ascii: "l"): now = point(); path.addLine(to: now)
            case UInt8(ascii: "h"): now.x = from.x + number(); path.addLine(to: now)
            case UInt8(ascii: "v"): now.y = from.y + number(); path.addLine(to: now)
            case UInt8(ascii: "q"): let a = point(); now = point(); path.addQuadCurve(to: now, control: a)
            case UInt8(ascii: "c"): let a = point(), b = point(); now = point(); path.addCurve(to: now, control1: a, control2: b)
            default: assertionFailure("Unknown drawing command in \(d)"); return path
            }
        }
        return path
    }
}
