//
//  AvatarPose.swift
//  Shared by the watch app and the watch face widget
//
//  What the avatar is doing. Each pose is drawn once and fits every avatar.
//  The numbers are the same as in prototype/avatar.js.
//

import CoreGraphics
import Foundation

nonisolated enum Drink: String, Codable, CaseIterable, Sendable { case coffee, chai, tea }

nonisolated enum AvatarPose: Equatable, Hashable, Sendable {
    /// Calm is hanging out with closed eyes.
    case hanging, calm, sleeping, drinking(Drink), eating, walking, stretching, working, scrolling, packing
    case moment(Moment)
    case mood(Mood)

    static let all: [AvatarPose] = [.hanging, .calm, .sleeping, .eating, .walking, .stretching, .working, .scrolling, .packing]
        + Drink.allCases.map { .drinking($0) } + Moment.allCases.map { .moment($0) } + Mood.allCases.map { .mood($0) }

    enum Eyes { case open, down, shut, up, side, wink, happy, wide, glance, sad, crossed }
    enum Mouth { case smile, asleep, yawn, grin, pout, gum, laugh, wow, sad, kiss, tongue }

    /// A mood plays once, from its beginning. Everything else goes on and on.
    var startTime: Double {
        if case .mood = self { return 0 }
        return AvatarPainter.stillTime
    }
    /// The moment that shows it best, for when she has to be still.
    var stillTime: Double {
        if case .mood = self { return Mood.bestTime }
        return AvatarPainter.stillTime
    }

    func eyes(_ p: AvatarPen) -> Eyes {
        switch self {
        case .hanging, .walking: .open
        case .calm, .sleeping, .stretching: .shut
        case .drinking: p.sip > 0.55 ? .shut : .down
        case .eating: p.sip > 0.55 ? .happy : .down
        case .working, .scrolling, .packing: .down
        case .mood(let mood): mood.eyes(p)
        case .moment(let moment):
            switch moment {
            case .selfie: .side
            case .music: .shut
            case .pouting, .daydreaming: .up
            case .posing: .wink
            case .bubblegum: p.gum > 0.5 ? .down : .open
            }
        }
    }

    func mouth(_ p: AvatarPen, bops: Bool) -> Mouth {
        switch self {
        case .sleeping: bops ? .smile : .asleep
        case .stretching: p.reach > 0.6 ? .yawn : .smile
        case .moment(.selfie), .moment(.posing): .grin
        case .moment(.pouting): .pout
        case .moment(.bubblegum): .gum
        case .mood(let mood): mood.mouth(p)
        default: .smile
        }
    }

    /// Nobody wears glasses or a hat in bed. A scarf or turban stays on.
    func dressed(_ look: AvatarLook) -> AvatarLook {
        guard self == .sleeping else { return look }
        var look = look
        look.glasses = .none
        if !look.hat.hidesHair { look.hat = .none }
        return look
    }

    // MARK: Layers

    /// Moves and sizes the whole figure, and draws what is behind it.
    func begin(_ p: AvatarPen) {
        let c = p.c
        switch self {
        case .sleeping:
            place(p, 160, 190, turn: -0.2, 0.9, 0.9, from: 172, 178)
            drawPillow(p)
        case .walking:
            drawGround(p)
            place(p, 160, 8 - (1 - cos(p.step * 2)) * 1.6, 0.795, 0.795, from: 178, 6)
        case .stretching:
            place(p, 160, 314, turn: sin(p.time * 0.9) * 0.05 * p.reach, 0.86, 0.86 * (1 + p.reach * 0.03), from: 180, 306)
        case .moment(let moment): moment.begin(p)
        case .mood(let mood): mood.begin(p)
        default: break
        }
        c.setLineCap(.round)
    }

    /// Between the hair and the body.
    func drawArms(_ p: AvatarPen) {
        switch self {
        case .stretching:
            let u = p.reach
            func x(_ a: Double, _ b: Double) -> Double { a + (b - a) * u }
            p.forearm([[112, 276], [x(62, 58), x(218, 190)], [x(74, 70), x(150, 92)], [x(122, 150), x(78, 12)]])
            p.forearm([[250, 276], [x(298, 304), x(214, 186)], [x(288, 282), x(146, 88)], [x(238, 204), x(76, 10)]])
            p.hand(x(128, 164), x(64, -6), turn: 0.5, size: 1.15)
            p.hand(x(232, 190), x(62, -7), turn: -0.5, size: 1.15, flipped: true)
        case .walking:
            drawLegs(p)
            swing(p, right: true)
        default: break
        }
    }

    /// After the body, before the head.
    func drawNearArm(_ p: AvatarPen) {
        if self == .walking { swing(p, right: false) }
    }

    /// In front of everything.
    func finish(_ p: AvatarPen, bops: Bool) {
        switch self {
        case .sleeping:
            drawBlanket(p)
            if bops { Headphones.drawNotes(p) } else { drawSnore(p) }
        case .drinking(let drink): cut(p) { drawDrink(drink, p) }
        case .eating: cut(p) { drawLunch(p) }
        case .working: cut(p) { drawLaptop(p) }
        case .packing: cut(p) { drawBag(p) }
        case .scrolling: cut(p) { drawPhone(p) }; drawHeart(p)
        case .moment(let moment): moment.finish(p)
        case .mood(let mood): mood.finish(p)
        default: break
        }
    }
}

// MARK: - Arms and hands

nonisolated extension AvatarPen {
    func forearm(_ points: Points, _ width: Double = 34) {
        let s = smooth(points.map { CGPoint(x: $0[0], y: $0[1]) })
        let arm = path(through: s, closed: false), cuff = path(through: s.suffix(4), closed: false)
        line(arm, .outline, width + 4.6)
        line(arm, cloth.base, width)
        line(arm, cloth.light, width * 0.4, 0.35)
        line(cuff, cloth.dark, width + 1, 0.45)
        line(cuff, cloth.base, width - 3)
    }

    func hand(_ x: Double, _ y: Double, turn: Double = 0, size: Double = 1, flipped: Bool = false) {
        c.saveGState()
        c.translateBy(x: x, y: y)
        c.rotate(by: turn)
        c.scaleBy(x: flipped ? -size : size, y: size)
        let shape = "M-13 9C-17 -2 -14 -13 -5 -15C3 -18 13 -14 14 -4C15 5 11 14 1 15C-6 16 -11 14 -13 9Z"
        line(shape, .outline, 4.4)
        fill(shape, skin.base)
        line("M-5 -14Q-3 -7 -5 -2M3 -15Q5 -8 3 -3M10 -11Q11 -6 9 -2", skin.dark, 1.6, 0.8)
        c.restoreGState()
    }

    /// A shape made of straight lines and curves that change with time.
    func shape(_ build: (CGMutablePath) -> Void) -> CGPath {
        let path = CGMutablePath()
        build(path)
        return path
    }

    func still(_ points: Points) -> CGPath { path(through: smooth(points.map { CGPoint(x: $0[0], y: $0[1]) })) }
}

nonisolated private func at(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x, y: y) }

nonisolated func place(_ p: AvatarPen, _ x: Double, _ y: Double, turn: Double = 0, _ sx: Double, _ sy: Double, from fx: Double, _ fy: Double) {
    p.c.translateBy(x: x, y: y)
    p.c.rotate(by: turn)
    p.c.scaleBy(x: sx, y: sy)
    p.c.translateBy(x: -fx, y: -fy)
}

/// Poses end in the same flat line as the body.
nonisolated func cut(_ p: AvatarPen, _ draw: () -> Void) {
    p.within(CGPath(rect: CGRect(x: -100, y: -200, width: 520, height: 506), transform: nil), draw)
}

// MARK: - Sleeping

nonisolated private func drawPillow(_ p: AvatarPen) {
    let pillow = p.still([[40, 110], [30, 190], [34, 262], [110, 282], [230, 276], [318, 250], [322, 170], [304, 96], [200, 82], [96, 88], [40, 110]])
    p.line(pillow, .outline, 4.4)
    p.fill(pillow, 0xcfc4d2)
    p.within(pillow) {
        p.glow(110, 130, 90, 0xffffff, 0x44)
        p.glow(290, 240, 80, 0x6b5f78, 0x77)
        p.line("M52 120Q70 132 74 150M306 112Q288 126 284 142M50 250Q72 240 80 226", 0x8d8199, 2, 0.6)
    }
}

nonisolated private func drawBlanket(_ p: AvatarPen) {
    let b = sin(p.time * 0.7) * 1.6
    let blanket = p.still([[-30, 250], [30, 238 + b], [96, 232 + b], [150, 240 + b], [200, 232 + b], [262, 236 + b], [330, 226], [400, 250], [400, 420], [-60, 420], [-30, 250]])
    p.line(blanket, .outline, 4.4)
    p.fill(blanket, 0x66658c)
    p.within(blanket) {
        p.glow(110, 262, 80, 0xa6a4cf, 0x66)
        p.line(p.shape {
            $0.move(to: at(-30, 266))
            $0.addQuadCurve(to: at(96, 249 + b), control: at(30, 254 + b))
            $0.addQuadCurve(to: at(200, 249 + b), control: at(162, 244 + b))
            $0.addQuadCurve(to: at(330, 243), control: at(238, 254 + b))
        }, 0xa6a4cf, 9, 0.5)
        p.line("M60 300Q90 276 84 262M230 304Q214 280 224 262M150 306Q160 290 154 276", 0x3f3e5e, 2.2, 0.6)
    }
    p.hand(112, 238 + b, turn: -0.1, size: 0.95)
    p.hand(226, 235 + b, turn: 0.15, size: 0.95, flipped: true)
}

nonisolated private func drawSnore(_ p: AvatarPen) {
    for i in 0..<3 {
        let u = (p.time * 0.16 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
        let z = 6 + u * 8, x = 252 + u * 34 + sin(u * 6 + Double(i)) * 4 - z / 2, y = 74 - u * 58 - z / 2
        p.line(p.path(through: [at(x, y), at(x + z, y), at(x, y + z), at(x + z, y + z)], closed: false), 0xcfc4e6, 2.6, 0.75 * sin(u * .pi))
    }
}

// MARK: - Morning drink and lunch

nonisolated private func drawSteam(_ p: AvatarPen, _ x: Double, _ y: Double, _ alpha: Double) {
    for i in 0..<3 {
        let u = (p.time * 0.28 + Double(i) / 3).truncatingRemainder(dividingBy: 1), n = Double(i)
        let x = x - 10 + n * 10, top = y - u * 34, bend = 5 * sin(p.time + n)
        p.line(p.shape {
            $0.move(to: at(x, top))
            $0.addQuadCurve(to: at(x, top - 13), control: at(x + bend, top - 7))
            $0.addQuadCurve(to: at(x, top - 24), control: at(x - bend, top - 19))
        }, 0xe9dfd8, 3.4, alpha * 0.34 * sin(u * .pi))
    }
}

/// A warm bowl. The spoon goes up as slowly as the morning cup.
nonisolated private func drawLunch(_ p: AvatarPen) {
    func x(_ a: Double, _ b: Double) -> Double { a + (b - a) * p.sip }
    let hand = at(x(250, 238), x(236, 214)), tip = at(x(204, 197), x(252, 196))
    let soup: Ink = 0xc08a55, metal: Ink = 0xa5a7b4
    drawSteam(p, 170, 240, 0.8)
    p.line(p.oval(178, 256, 46, 8), .outline, 4.6)
    p.fill(p.oval(178, 256, 46, 8), soup)
    p.line("M146 255l8 2M166 252l9 1M196 258l9 -2M186 252l5 2", 0x8fa58b, 3.4, 0.9)
    p.forearm([[306, 350], [304, x(300, 292)], [hand.x + 9, hand.y + 16]])
    let spoon = p.straight(hand.x, hand.y, tip.x + 7, tip.y - 3)
    p.line(spoon, .outline, 7)
    p.line(spoon, metal, 3.4)
    p.line(p.oval(tip.x, tip.y, 9, 6, turn: -0.3), .outline, 4)
    p.fill(p.oval(tip.x, tip.y, 9, 6, turn: -0.3), metal)
    p.fill(p.oval(tip.x - 1, tip.y - 3, 6.5, 4.5, turn: -0.3), soup)
    p.hand(hand.x, hand.y, turn: -0.5, flipped: true)
    let bowl = "M132 256Q178 272 224 256Q224 298 196 302H160Q132 298 132 256Z"
    p.line(bowl, .outline, 4.6)
    p.fill(bowl, 0xd9cdbf)
    p.within(SVG.path(bowl)) {
        p.glow(152, 272, 34, 0xffffff, 0x66)
        p.glow(220, 296, 34, 0x8a7565, 0x88)
        p.line("M130 274Q178 290 226 274", 0xb98f8f, 3, 0.7)
    }
    p.forearm([[58, 346], [82, 308], [126, 290]])
    p.hand(137, 284, turn: 1)
}

nonisolated private func drawDrink(_ drink: Drink, _ p: AvatarPen) {
    let c = p.c, y = 262 - p.sip * 58, tilt = -p.sip * 0.22
    if p.sip < 0.9 {
        drawSteam(p, 186, y - 26, 1 - p.sip)
    }
    c.saveGState()
    c.translateBy(x: 186, y: y)
    c.rotate(by: tilt)
    // From here, 0 is the middle of the cup.
    if drink == .chai {
        let glass = "M-26 -26H26L20 30Q0 36 -20 30Z"
        p.line(glass, .outline, 4.6)
        p.fill(glass, 0xb98352)
        p.within(SVG.path(glass)) {
            p.fill("M-36 -30H34V-17H-36Z", 0xe8dccf)
            p.glow(-12, 4, 26, 0xe2b27c, 0x88)
            p.line("M-18 -20L-14 26", 0xffffff, 4, 0.25)
        }
        p.line("M-26 -26H26", 0xefe6dc, 2, 0.8)
    } else {
        let mug = "M-30 -26Q0 -32 30 -26L26 24Q22 34 0 34Q-22 34 -26 24Z"
        p.line(mug, .outline, 4.6)
        p.fill(mug, 0xd9cdbf)
        p.within(SVG.path(mug)) {
            p.glow(-14, -8, 32, 0xffffff, 0x66)
            p.glow(28, 22, 30, 0x8a7565, 0x88)
        }
        p.fill(p.oval(0, -26, 28, 4.6), drink == .tea ? 0xa9793f : 0x4a2f25)
        p.line(p.oval(0, -26, 28, 4.6), .outline, 1.8)
        if drink == .tea {
            p.line("M20 -24Q30 -14 25 -2", 0xf3ebe0, 1.6)
            p.line("M20 -2H30V9H20Z", .outline, 3)
            p.fill("M20 -2H30V9H20Z", 0x8fa58b)
        } else {
            p.line("M0 13C-10 5 -8 -3 0 2C8 -3 10 5 0 13Z", 0xb98f8f, 2.4, 0.9)
        }
    }
    c.restoreGState()
    p.forearm([[84, 346], [108, y + 52], [146, y + 18]])
    p.forearm([[286, 346], [262, y + 52], [226, y + 18]])
    p.hand(157, y + 8, turn: 0.35)
    p.hand(214, y + 8, turn: -0.35, flipped: true)
}

// MARK: - Packing

/// A book goes into the bag, as slowly as the morning cup.
nonisolated private func drawBag(_ p: AvatarPen) {
    let c = p.c, y = 262 - p.sip * 36
    p.line(p.oval(182, 252, 48, 9), .outline, 4.6)
    p.fill(p.oval(182, 252, 48, 9), 0x3b3130)
    let handle = "M164 250Q166 228 182 228Q198 228 200 250"
    p.line(handle, .outline, 9)
    p.line(handle, 0x6f5d51, 5)

    c.saveGState()
    c.translateBy(x: 196, y: y)
    c.rotate(by: 0.1)
    let book = "M-20 -27H16Q20 -27 20 -23V27H-20Z"
    p.line(book, .outline, 4.4)
    p.fill(book, 0xb98f8f)
    p.within(SVG.path(book)) {
        p.glow(-8, -16, 30, 0xe2c3c0, 0x88)
        p.fill("M-20 -27H-13V27H-20Z", 0x8e6869)
    }
    p.line("M-5 -14H11", 0xecdcd6, 3, 0.7)
    c.restoreGState()
    p.forearm([[308, 350], [302, 300 - p.sip * 10], [228, y - 6]])
    p.hand(219, y - 14, turn: -0.5, flipped: true)

    let bag = "M132 251Q182 266 232 251L242 316H122Z"
    p.line(bag, .outline, 4.6)
    p.fill(bag, 0x8b7565)
    p.within(SVG.path(bag)) {
        p.glow(152, 270, 44, 0xc4ab97, 0x88)
        p.glow(232, 306, 40, 0x54443b, 0x99)
        p.line("M130 259Q182 275 234 259", 0x54443b, 2, 0.8)
    }
    let pocket = "M154 282H210Q214 282 214 288V316H150V288Q150 282 154 282Z"
    p.line(pocket, .outline, 2.6, 0.7)
    p.fill(pocket, 0x7d6858)
    p.line("M156 290H208", 0xc4ab97, 2, 0.6)
    p.forearm([[56, 346], [80, 308], [124, 276]])
    p.hand(135, 266, turn: 0.9)
}

// MARK: - Walking

nonisolated private func drawGround(_ p: AvatarPen) {
    p.fill(p.oval(164, 306, 62, 8), 0x000000, 0.25)
    for i in 0..<5 {
        let along = (Double(i) * 83 - p.time * Gait.ground).truncatingRemainder(dividingBy: 415)
        let x = (along + 415).truncatingRemainder(dividingBy: 415) - 45, h = Double(7 + i % 3 * 4)
        p.line(p.arc(x, 312, x - 3, 312 - h, x - 7, 311 - h), 0x6f8570, 2.6, 0.75)
        p.line(p.arc(x, 312, x, 312 - h, x + 2, 307 - h), 0x6f8570, 2.6, 0.75)
        p.line(p.arc(x, 312, x + 4, 313 - h, x + 9, 313 - h), 0x6f8570, 2.6, 0.75)
    }
}

/// One step. The foot stands still on the ground, which moves back under her,
/// then lifts and swings forward.
nonisolated private struct Gait {
    static let stride = 21.0
    /// The part of a step that the foot is on the ground.
    static let stands = 0.56
    /// How fast the grass has to go by, so that the standing foot never slides.
    static let ground = stride * 2 * 0.795 / stands * AvatarPen.pace / (2 * .pi)

    let x, up, turn: Double

    init(_ step: Double, later: Double) {
        let u = (step / (2 * .pi) + later).truncatingRemainder(dividingBy: 1)
        if u < Self.stands {
            let v = u / Self.stands
            x = Self.stride * (1 - 2 * v)
            up = 0
            // Lands on the heel, leaves from the toes.
            turn = v < 0.2 ? -0.3 * (1 - v / 0.2) : v > 0.75 ? 0.42 * AvatarPen.ease((v - 0.75) / 0.25) : 0
        } else {
            let v = (u - Self.stands) / (1 - Self.stands), e = AvatarPen.ease(v)
            x = Self.stride * (2 * e - 1)
            up = sin(v * .pi) * 13
            turn = 0.42 - 0.72 * e
        }
    }
}

/// Seen a little from the side. The far leg is half a step behind, and darker.
nonisolated private func drawLegs(_ p: AvatarPen) {
    let trousers: Ink = 0x4b4f66, shoes: Ink = 0xd8cdc0, night: Ink = 0x1d191b
    p.c.saveGState()
    p.c.translateBy(x: 0, y: 16)
    for (x, isFar) in [(189.0, true), (173, false)] {
        let g = Gait(p.step, later: isFar ? 0.5 : 0)
        let fx = x + g.x, fy = 344 - g.up - max(0, g.turn) * 7
        let leg = p.arc(x, 282, (x + fx) / 2 + 5 + g.up * 0.9, 312 - g.up * 0.3, fx - 3, fy - 8)
        p.line(leg, .outline, 36)
        p.line(leg, isFar ? trousers.mixed(with: night, 0.28) : trousers, 31)
        p.c.saveGState()
        p.c.translateBy(x: fx + 4, y: fy + 2)
        p.c.rotate(by: g.turn)
        let shoe = "M-19 8Q-21 -9 -5 -11Q16 -9 23 2Q26 9 19 9H-17Z"
        p.line(shoe, .outline, 4.4)
        p.fill(shoe, isFar ? shoes.mixed(with: night, 0.22) : shoes)
        p.line("M-17 5H22", 0x8a7c70, 2, 0.7)
        p.c.restoreGState()
    }
    let hips = "M148 258Q147 286 155 293H208Q216 286 214 258Z"
    p.line(hips, .outline, 4.4)
    p.fill(hips, trousers)
    p.c.restoreGState()
}

/// Each arm goes forward when the leg on its side goes back.
nonisolated private func swing(_ p: AvatarPen, right: Bool) {
    let a = -cos(p.step + (right ? .pi : 0)), x = right ? 214.0 : 146
    let hx = x + (right ? 5 : -5) + a * 13, hy = 309 - max(0, a) * 8
    p.hand(hx + a * 4, hy + 9, turn: -a * 0.35, size: 0.78, flipped: right)
    p.forearm([[x, 254], [x + (right ? 4 : -7) + a * 3, 281], [hx, hy]], 25)
}

// MARK: - Working and scrolling

nonisolated private func drawLaptop(_ p: AvatarPen) {
    p.glow(186, 196, 80, 0xbcd0ea, 0x30)
    // Types for a while, then stops to think.
    func tap(_ i: Double) -> Double {
        sin(p.time * 0.9 + i) > -0.4 ? max(0, sin(p.time * 9 + i * 2.4)) * 2.4 : 0
    }
    p.forearm([[62, 330], [88, 282 + tap(0)], [120, 272 + tap(0)]])
    p.forearm([[304, 330], [284, 282 + tap(1)], [252, 272 + tap(1)]])
    p.fill("M-20 290H360V320H-20Z", 0x5b4037)
    p.line("M-20 290H360", .outline, 3)
    let lid = "M112 228Q112 220 120 220H252Q260 220 260 228L266 292H106Z"
    p.line(lid, .outline, 4.6)
    p.fill(lid, 0x8d8f9d)
    p.within(SVG.path(lid)) {
        p.glow(140, 232, 70, 0xc9ccd8, 0x88)
        p.glow(256, 290, 60, 0x5a5c6b, 0x88)
    }
    p.line("M186 266C172 256 174 245 186 251C198 245 200 256 186 266Z", 0xd9d0dc, 2.6, 0.9)
    p.line("M98 294H274", .outline, 8)
    p.line("M98 294H274", 0xa5a7b4, 4)
}

nonisolated private func drawPhone(_ p: AvatarPen) {
    p.glow(196, 186, 70, 0xbcd0ea, 0x38)
    p.forearm([[70, 346], [74, 276], [104, 222]])
    p.hand(112, 202, turn: 0.35, size: 1.08)
    p.forearm([[300, 346], [268, 300], [228, 284]])
    // The thumb belongs to the hand and reaches around the edge to the screen.
    // It pushes up quickly and comes back slowly.
    let swipe = (p.time * 1.1).truncatingRemainder(dividingBy: 1)
    let u = swipe < 0.4 ? AvatarPen.ease(swipe / 0.4) : 1 - AvatarPen.ease((swipe - 0.4) / 0.6)
    let thumb = p.arc(238, 270, 251 - u * 2, 257 - u * 7, 229 - u, 246 - u * 11)
    p.line(thumb, .outline, 14)
    p.line(thumb, p.skin.base, 9.8)
    p.c.saveGState()
    p.c.translateBy(x: 212, y: 250)
    p.c.rotate(by: -0.16)
    let phone = CGPath(roundedRect: CGRect(x: -23, y: -40, width: 46, height: 82), cornerWidth: 9, cornerHeight: 9, transform: nil)
    p.line(phone, .outline, 4.6)
    p.fill(phone, 0x5d6275)
    p.within(phone) { p.glow(-10, -26, 46, 0x9aa0b8, 0x88) }
    p.fill(CGPath(roundedRect: CGRect(x: -18, y: -35, width: 17, height: 17), cornerWidth: 5, cornerHeight: 5, transform: nil), 0x3b3e4d)
    p.fill(p.dot(-13.5, -30.5, 2.6), 0x8b90a6)
    p.fill(p.dot(-6, -23, 2.6), 0x8b90a6)
    p.c.restoreGState()
    p.hand(232, 274, turn: -0.5, size: 1.05, flipped: true)
}

nonisolated private func drawHeart(_ p: AvatarPen) {
    let u = (p.time * 0.22).truncatingRemainder(dividingBy: 1), x = 262 + sin(u * 7) * 6, y = 216 - u * 70
    p.fill(p.shape {
        $0.move(to: at(x, y + 9))
        $0.addCurve(to: at(x, y - 4), control1: at(x - 14, y - 1), control2: at(x - 9, y - 11))
        $0.addCurve(to: at(x, y + 9), control1: at(x + 9, y - 11), control2: at(x + 14, y - 1))
    }, 0xb98f8f, 0.8 * sin(u * .pi))
}
