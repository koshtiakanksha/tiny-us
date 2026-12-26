//
//  StudyDesk.swift
//  Shared by the watch app and the watch face widget
//
//  The desk, notebook, arms and pencil, drawn in code in front of her.
//  The shapes come from the study scene in prototype/index.html, so the numbers
//  below are positions in that drawing. The colours are calmer, and match her
//  sticker.
//

import SwiftUI

struct StudyDesk: View {
    /// 4 lines of writing, 9 steps each.
    static let steps = 36

    let step: Int
    /// An avatar brings its own sleeves and skin.
    var look: AvatarLook?

    private let ink = Color(hex: 0x2b1a16)
    private var sleeve: Color {
        look.map { Color(cgColor: AvatarColours.pick($0.clothColour, from: AvatarColours.cloth).cg()) } ?? Color(hex: 0x7a7b88)
    }
    private var skin: Color {
        look.map { Color(cgColor: AvatarColours.pick($0.skin, from: AvatarColours.skin).cg()) } ?? Color(hex: 0xd5a386)
    }

    var body: some View {
        Canvas { context, size in
            // Fit the prototype's drawing into our square.
            let scale = size.width / 445
            context.translateBy(x: size.width / 2 - 203 * scale, y: size.height * 0.62 - 368 * scale)
            context.scaleBy(x: scale, y: scale)

            drawDesk(context)
            drawNotebook(context)
            drawWriting(context)

            // Her arms reach over the edge of the desk, so nothing of them is
            // drawn above it. Her hair and hood stay in front of her shoulders.
            context.clip(to: Path(CGRect(x: -200, y: 368, width: 800, height: 400)))
            drawLeftArm(context)
            drawRightArm(context)
        }
        .accessibilityHidden(true)
    }

    private var line: Int { min(step / 9, 3) }
    private var alongLine: Double { Double(step % 9) / 8 }

    private func drawDesk(_ context: GraphicsContext) {
        context.fill(Path(CGRect(x: -200, y: 368, width: 800, height: 400)), with: .color(Color(hex: 0x5a4038)))
        context.fill(Path(CGRect(x: -200, y: 368, width: 800, height: 7)), with: .color(Color(hex: 0x6f5146)))
    }

    private func drawNotebook(_ context: GraphicsContext) {
        let cover = Path { p in
            p.move(to: at(96, 404))
            p.addLine(to: at(306, 404))
            p.addLine(to: at(338, 478))
            p.addLine(to: at(64, 478))
            p.closeSubpath()
        }
        outlined(cover, fill: Color(hex: 0x8f5f60), context)

        let pages = Path { p in
            p.move(to: at(201, 402))
            p.addCurve(to: at(104, 398), control1: at(176, 392), control2: at(134, 392))
            p.addLine(to: at(76, 468))
            p.addCurve(to: at(201, 472), control1: at(116, 460), control2: at(168, 460))
            p.addCurve(to: at(326, 468), control1: at(234, 460), control2: at(286, 460))
            p.addLine(to: at(298, 398))
            p.addCurve(to: at(201, 402), control1: at(268, 392), control2: at(226, 392))
            p.closeSubpath()
        }
        outlined(pages, fill: Color(hex: 0xd9cdbb), context)

        let fold = Path { p in
            p.move(to: at(201, 402))
            p.addLine(to: at(201, 472))
        }
        stroke(fold, Color(hex: 0xb5a28a), 3, context)
    }

    private func drawWriting(_ context: GraphicsContext) {
        // The left page is already full.
        for (x, y, width) in [(116.0, 410.0, 70.0), (111, 422, 75), (106, 434, 80), (101, 446, 85)] {
            let old = Path { p in
                p.move(to: at(x, y))
                p.addQuadCurve(to: at(x + width, y + 2), control: at(x + width / 2, y - 5))
            }
            stroke(old, Color(hex: 0xa8957c), 2.6, context)
        }
        // The right page fills up as the pencil moves.
        for row in 0...line {
            let y = 414 + Double(row) * 10
            let squiggle = Path { p in
                p.move(to: at(216, y))
                p.addQuadCurve(to: at(222, y), control: at(219, y - 5))
                p.addQuadCurve(to: at(228, y - 1), control: at(225, y + 5))
                p.addQuadCurve(to: at(234, y), control: at(231, y - 7))
                p.addQuadCurve(to: at(240, y - 1), control: at(237, y + 5))
            }
            let written = row < line ? 1 : alongLine
            stroke(squiggle.trimmedPath(from: 0, to: written), Color(hex: 0x4a4f7c), 2.6, context)
        }
    }

    private func drawLeftArm(_ context: GraphicsContext) {
        let arm = Path { p in
            p.move(to: at(124, 358))
            p.addQuadCurve(to: at(116, 420), control: at(84, 404))
        }
        stroke(arm, ink, 43, context)
        stroke(arm, sleeve, 36, context)

        let hand = Path { p in
            p.move(to: at(122, 408))
            p.addQuadCurve(to: at(158, 412), control: at(144, 402))
            p.addQuadCurve(to: at(158, 428), control: at(167, 420))
            p.addQuadCurve(to: at(120, 432), control: at(138, 438))
            p.closeSubpath()
        }
        outlined(hand, fill: skin, context)

        let fingers = Path { p in
            p.move(to: at(146, 414))
            p.addLine(to: at(158, 417))
            p.move(to: at(144, 421))
            p.addLine(to: at(156, 424))
        }
        stroke(fingers, ink, 2.4, context)
    }

    private func drawRightArm(_ context: GraphicsContext) {
        // How far the hand has moved along and down the page.
        let across = alongLine * 24
        let down = Double(line) * 10 + (step.isMultiple(of: 2) ? 0 : -1.8)

        // The shoulder stays put, while the elbow and wrist follow the hand.
        let arm = Path { p in
            p.move(to: at(308, 350))
            p.addQuadCurve(to: at(346 + across * 0.6, 404 + down), control: at(350, 362))
            p.addQuadCurve(to: at(292 + across, 428 + down), control: at(340 + across * 0.6, 424 + down))
        }
        stroke(arm, ink, 43, context)
        stroke(arm, sleeve, 36, context)

        // The hand and pencil move together. This copy of the context is
        // shifted, so everything drawn into it is shifted too.
        var context = context
        context.translateBy(x: across, y: down)

        let pencil = Path { p in
            p.move(to: at(216, 416))
            p.addLine(to: at(262, 376))
        }
        stroke(pencil, ink, 11, context)
        let paint = Path { p in
            p.move(to: at(226, 407))
            p.addLine(to: at(262, 376))
        }
        stroke(paint, Color(hex: 0xc98a6e), 6, context)

        let hand = Path { p in
            p.move(to: at(286, 412))
            p.addQuadCurve(to: at(246, 406), control: at(262, 398))
            p.addQuadCurve(to: at(238, 422), control: at(234, 413))
            p.addQuadCurve(to: at(260, 434), control: at(243, 434))
            p.addQuadCurve(to: at(284, 432), control: at(274, 434))
            p.closeSubpath()
        }
        outlined(hand, fill: skin, context)

        let fingers = Path { p in
            p.move(to: at(240, 415))
            p.addQuadCurve(to: at(257, 417), control: at(250, 412))
            p.move(to: at(243, 424))
            p.addQuadCurve(to: at(258, 426), control: at(252, 421))
        }
        stroke(fingers, ink, 2.4, context)
    }

    // MARK: Small helpers

    private func at(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x, y: y) }

    private func stroke(_ path: Path, _ color: Color, _ width: Double, _ context: GraphicsContext) {
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }

    private func outlined(_ path: Path, fill: Color, _ context: GraphicsContext) {
        context.fill(path, with: .color(fill))
        stroke(path, ink, 3.5, context)
    }
}

#Preview {
    BubbleView(page: .sticker(""), still: .stickerAtDesk("Stickers/studying-0", step: 20), isPlaying: false)
}
