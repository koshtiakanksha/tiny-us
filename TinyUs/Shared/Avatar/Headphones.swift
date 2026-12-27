//
//  Headphones.swift
//  Shared by the iPhone app, the watch app and the watch face widget
//
//  She wears them on top of whatever she is doing. Drawn once, for avatars and
//  for stickers. The numbers are the same as in prototype/avatar.js.
//

import SwiftUI

extension EnvironmentValues {
    /// Set once at the top of the app, and every picture of her inside reads it.
    @Entry var wearsHeadphones = false
}

nonisolated enum Headphones {
    /// The band rests on the hair, so it sits lower on flat hair.
    static func top(for look: AvatarLook) -> Double {
        guard look.hat == .none else { return 14 }
        return switch look.hair {
        case .bald: 38
        case .buzz: 32
        case .bun: 27
        case .ponytail: 25
        case .short, .bangs: 22
        case .straight: 20
        case .quiff: 18
        default: 14
        }
    }

    static func draw(_ p: AvatarPen, top: Double) {
        let plastic: Ink = 0x8a83a0
        let band = "M107 160C100 98 128 \(top + 3) 180 \(top)C234 \(top - 3) 262 84 250 148"
        p.line(band, .outline, 15)
        p.line(band, plastic, 10.4)
        p.line("M112 118C116 74 140 \(top + 12) 178 \(top + 5)", 0xc3bdd3, 2.6, 0.55)
        for (x, y, side) in [(108.0, 172.0, 1.0), (250, 160, -1)] {
            p.c.saveGState()
            p.c.translateBy(x: x, y: y)
            p.c.rotate(by: -0.1)
            let pad = p.oval(side * 6, 0, 11, 22), cup = p.oval(-side * 3, 0, 13, 24)
            p.line(pad, .outline, 4.4)
            p.fill(pad, 0x4d485c)
            p.line(cup, .outline, 4.4)
            p.fill(cup, plastic)
            p.within(cup) { p.glow(-side * 3 - 5, -10, 20, 0xd3cde2, 0x88) }
            p.c.restoreGState()
        }
    }

    /// Two little notes, instead of the z's.
    static func drawNotes(_ p: AvatarPen) {
        for i in 0..<2 {
            let u = (p.time * 0.17 + Double(i) / 2).truncatingRemainder(dividingBy: 1)
            let x = 262 + u * 26 + sin(u * 6 + Double(i)) * 4, y = 78 - u * 54, ink: Ink = 0xcfc4e6
            let alpha = 0.75 * sin(u * .pi)
            p.fill(p.oval(x, y, 4.6, 3.5, turn: -0.35), ink, alpha)
            p.line(p.shape {
                $0.move(to: CGPoint(x: x + 4, y: y - 1))
                $0.addLine(to: CGPoint(x: x + 4, y: y - 16))
                $0.addQuadCurve(to: CGPoint(x: x + 10, y: y - 7), control: CGPoint(x: x + 10, y: y - 13))
            }, ink, 2.2, alpha)
        }
    }

    // MARK: On stickers

    /// Where her head is in a sticker, compared with the avatar's head.
    private struct Place { var x, y, degrees, size, top: Double }

    /// Only the stickers she rests on between animations.
    private static let places: [String: Place] = [
        "Stickers/did-it-0": Place(x: 0, y: -8, degrees: 0, size: 1, top: 32),
        "Stickers/funny-0": Place(x: 2, y: -3, degrees: -1, size: 1, top: 28),
        "Stickers/treat-0": Place(x: 0, y: -9, degrees: 0, size: 0.95, top: 34),
        "Stickers/rest-8": Place(x: -39, y: 24, degrees: -15, size: 1, top: 24),
        "Stickers/rest-6": Place(x: -20, y: 19, degrees: -15, size: 1, top: 20),
        "Stickers/studying-0": Place(x: -6, y: 19, degrees: -12, size: 1, top: 18),
    ]

    /// Drawn the first time it is needed, then kept.
    @MainActor private static var pictures: [String: CGImage] = [:]

    /// As big as the sticker, and empty except for the headphones.
    @MainActor static func picture(for sticker: String) -> CGImage? {
        if let picture = pictures[sticker] { return picture }
        guard let place = places[sticker] else { return nil }
        let picture = AvatarPainter.page(pixels: 360) { c in
            c.translateBy(x: 180 + place.x, y: 100 + place.y)
            c.rotate(by: place.degrees * .pi / 180)
            c.scaleBy(x: place.size, y: place.size)
            c.translateBy(x: -180, y: -100)
            draw(AvatarPen(c, look: .female, time: 0), top: place.top)
        }
        pictures[sticker] = picture
        return picture
    }
}

/// One of the stickers, with headphones if she wears them.
struct StickerView: View {
    let name: String
    @Environment(\.wearsHeadphones) private var wearsHeadphones
    @Environment(\.staysStill) private var staysStill
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Resting with music: a gentle nod.
    private var bops: Bool { wearsHeadphones && name == StickerCharacter.resting }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 15, paused: !bops || staysStill || reduceMotion)) { moment in
            let time = moment.date.timeIntervalSinceReferenceDate
            Image(name)
                .resizable()
                .scaledToFit()
                .overlay {
                    if wearsHeadphones, let picture = Headphones.picture(for: name) {
                        Image(decorative: picture, scale: 1).resizable().scaledToFit()
                    }
                }
                // One picture before it is faded, or the two would light each other up.
                .compositingGroup()
                .rotationEffect(.degrees(bops && !staysStill && !reduceMotion ? sin(time * 3.4) * 1.3 : 0), anchor: .bottom)
        }
    }
}
