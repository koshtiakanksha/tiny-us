//
//  AvatarPainter.swift
//  Shared by the watch app and the watch face widget
//
//  Draws one whole avatar at one moment, from back to front. The same look and
//  the same time always give the same picture.
//

import CoreGraphics
import Foundation

nonisolated enum AvatarPainter {
    /// A moment with open eyes, for when she has to be still.
    static let stillTime = 1.5

    /// A see-through picture of `pixels` by `pixels`.
    static func picture(of look: AvatarLook, doing pose: AvatarPose = .hanging, headphones: Bool = false, at time: Double, pixels: Int) -> CGImage? {
        page(pixels: pixels) { draw(look, doing: pose, headphones: headphones, at: time, in: $0) }
    }

    /// An empty page in the size of a sticker, to draw on.
    static func page(pixels: Int, _ draw: (CGContext) -> Void) -> CGImage? {
        guard let page = CGContext(
            data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0,
            space: Ink.space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        // Core Graphics counts upwards from the bottom. The drawings count downwards.
        let scale = Double(pixels) / 320
        page.translateBy(x: 0, y: Double(pixels))
        page.scaleBy(x: scale, y: -scale)
        draw(page)
        return page.makeImage()
    }

    static func draw(_ look: AvatarLook, doing pose: AvatarPose = .hanging, headphones: Bool = false, at time: Double, in c: CGContext) {
        let look = pose.dressed(look)
        let p = AvatarPen(c, look: look, pose: pose, time: time)
        let hat = look.hat
        // Resting with music: a gentle nod.
        let headphones = headphones || pose == .moment(.music)
        let bops = headphones && (pose == .sleeping || pose == .moment(.music))
        let nod = bops ? sin(time * 3.4) : 0
        let mood: Mood? = if case .mood(let mood) = pose { mood } else { nil }
        let tilt = mood?.tilt(p) ?? 0

        /// Everything that sways with the head.
        func withHead(_ draw: () -> Void) {
            c.saveGState()
            c.translateBy(x: 183, y: 214)
            c.rotate(by: p.sway * 0.022 + nod * 0.035 + tilt)
            c.translateBy(x: -183, y: -214 + p.breath * 1.1 + nod * 1.6)
            draw()
            c.restoreGState()
        }
        func hair(_ layer: Layer) {
            if hat.hidesHair { return hat.draw(layer, with: p) }
            c.saveGState()
            if hat != .none {
                c.addPath(SVG.path(AvatarLook.Hat.hatLine))
                c.clip()
            }
            look.hair.draw(layer, with: p)
            c.restoreGState()
        }

        c.saveGState()
        pose.begin(p)
        withHead { hair(.back) }
        pose.drawArms(p)
        drawBody(look, p, isSmall: pose == .walking)
        pose.drawNearArm(p)
        withHead { hair(.over) }
        withHead {
            drawFace(look, p, pose: pose, brows: mood?.brows(p) ?? .init(), bops: bops, blink: blink(at: time))
            hair(.front)
            if !hat.hidesHair { hat.draw(.front, with: p) }
            mood?.drawOnFace(p)
            if pose == .moment(.bubblegum) { Moment.drawGum(p) }
            if headphones { Headphones.draw(p, top: Headphones.top(for: look)) }
        }
        pose.finish(p, bops: bops)
        c.restoreGState()
    }

    /// 0 is open, 1 is closed. A short blink every 4.3 seconds.
    static func blink(at time: Double) -> Double {
        let beat = time.truncatingRemainder(dividingBy: 4.3)
        return beat < 0.2 ? sin(beat / 0.2 * .pi) : 0
    }

    // MARK: Body

    private static func drawBody(_ look: AvatarLook, _ p: AvatarPen, isSmall: Bool) {
        let c = p.c
        c.saveGState()
        c.translateBy(x: 180, y: 306)
        c.scaleBy(x: (1 + p.breath * 0.004) * (look.body == .male ? 1.1 : 1), y: 1 + p.breath * 0.009)
        c.translateBy(x: -180, y: -306)
        if isSmall {
            // A whole figure has a small body under a big head.
            c.translateBy(x: 180, y: 238)
            c.scaleBy(x: 0.66, y: 0.98)
            c.translateBy(x: -180, y: -238)
        }
        look.top.drawBehind(with: p)

        let neck = SVG.path("M166 200C168 226 167 236 160 244C176 262 206 258 218 238C204 232 201 222 201 200Z")
        p.line(neck, .outline, 4)
        p.fill(neck, p.skin.base)
        p.within(neck) { p.fill("M150 190H220V222Q186 238 150 224Z", p.skin.dark, 0.75) }

        let top = SVG.path(look.top.outline)
        p.line(top, .outline, 4.4)
        p.fill(top, p.cloth.base)
        p.within(top) {
            p.glow(130, 262, 60, p.cloth.light, 0x90)
            p.glow(225, 262, 40, p.cloth.light, 0x70)
            p.glow(180, 312, 70, p.cloth.dark, 0x66)
            p.glow(262, 300, 42, p.cloth.dark, 0x77)
            p.glow(96, 306, 36, p.cloth.dark, 0x77)
            p.line("M241 256C232 276 224 292 218 308", p.cloth.dark, 3, 0.75)
            p.line("M208 276Q204 294 199 308", p.cloth.dark, 5, 0.22)
            p.line("M96 294Q116 288 140 300M262 292Q244 286 220 302", p.cloth.dark, 2, 0.8)
        }
        look.top.drawDetails(with: p)
        c.restoreGState()
    }

    // MARK: Face

    private static let femaleFace = "M115 118C110 150 112 172 124 188C140 206 162 213 184 213C210 212 232 201 241 186C248 172 247 146 242 122C240 68 218 41 179 41C139 41 115 70 115 118Z"
    private static let maleFace = "M114 118C109 150 109 174 118 193C132 211 160 217 184 217C212 216 238 206 247 190C252 174 249 146 243 120C241 68 218 41 179 41C139 41 114 70 114 118Z"

    private static func drawFace(_ look: AvatarLook, _ p: AvatarPen, pose: AvatarPose, brows: Mood.Brows, bops: Bool, blink: Double) {
        let c = p.c, eyes = pose.eyes(p)
        let blink = eyes == .shut ? 1 : eyes == .down || eyes == .glance ? max(blink, 0.3) : blink
        let gaze: (x: Double, y: Double) = switch eyes {
        case .down: (0, 6)
        case .up: (3, -6)
        case .side: (6, -3)
        case .glance: (11, -1)
        case .sad: (2, -3)
        default: (0, 0)
        }
        let isMale = look.body == .male
        let ear = look.hat.hidesHair ? look.hat.ear : look.hair.ear
        let shade = look.hat.hidesHair ? look.hat.shade : look.hair.shade
        if ear > 0 {
            for (x, y, s) in [(111.0, 174.0, 1.0), (247, 162, -1)] {
                let shape = p.oval(x, y, ear, 16, turn: s * -0.12)
                p.line(shape, .outline, 4.4)
                p.fill(shape, p.skin.base)
                let ix = x - s * 4
                p.line(p.arc(ix, y - 7, ix + s * 7, y - 4, ix + s * 4, y + 6), p.skin.dark, 2.2, 0.9)
            }
        }
        let face = SVG.path(isMale ? maleFace : femaleFace)
        p.line(face, .outline, 4.4)
        p.fill(face, p.skin.base)
        p.within(face) {
            p.glow(180, 130, 75, 0xffd9b8, 0x30)
            p.glow(140, 181, 27, p.skin.light, isMale ? 0x48 : 0x78)
            p.glow(227, 167, 25, p.skin.light, isMale ? 0x48 : 0x78)
            p.line(face, p.skin.dark, 9, 0.33)
            if let shade { p.line(shade, p.skin.dark, 12, 0.52) }
            p.line("M134 186l3-7M141 187l3-7M224 172l3-7M231 170l3-7", p.skin.light, 1.3, 0.5)
        }
        c.saveGState()
        if look.beard == .full {
            // A wider jaw needs a wider beard.
            c.translateBy(x: 183, y: 150)
            c.scaleBy(x: isMale ? 1.055 : 1, y: 1.01)
            c.translateBy(x: -183, y: -150)
        }
        look.beard.draw(with: p, face: face)
        c.restoreGState()

        for eye in [Eye.left, .right] { draw(eye, look, p, eyes, eyes == .wink && eye.isRight ? 1 : blink, gaze: gaze) }
        p.line("M126 138C134 131 148 131 159 139M195 133C199 121 212 116 226 119", p.skin.dark, 1.6, 0.85)
        drawBrows(look, p, brows, lift: blink * 1.5 + p.breath * 0.3)
        p.line("M184 166Q188 169 191 165", p.skin.dark, 2.4)
        drawMouth(look, p, pose.mouth(p, bops: bops))
        if ear > 0 { look.earrings.draw(with: p) }
        look.glasses.draw(with: p)
    }

    private struct Eye {
        var shape, lid, wing, lashes, shut, shutLashes, happy: String
        var iris, shine: (x: Double, y: Double)
        /// The lower edge. The eye closes towards it.
        var bottom: Double
        var isRight = false

        static let left = Eye(
            shape: "M119 158C122 146 132 139 144 139C156 140 164 149 165 163C152 164 142 168 132 170C124 169 120 165 119 158Z",
            lid: "M117 157C121 145 131 138 144 138C156 139 163 147 165 160",
            wing: "M116 160C113 154 112 148 109 143C114 146 118 146 124 142L122 154Z",
            lashes: "M116 151l-8-1M121 145l-5-6M124 169l-4 3",
            shut: "M118 160Q142 170 164 157", shutLashes: "M121 162l-6 4M127 164l-4 5",
            happy: "M119 164Q140 140 165 161",
            iris: (146, 153), shine: (152, 149), bottom: 166
        )
        static let right = Eye(
            shape: "M197 156C194 146 196 134 206 127C217 121 229 125 234 134C237 143 234 150 229 153C219 153 208 154 197 156Z",
            lid: "M196 152C194 142 197 133 206 126C217 120 230 124 235 135",
            wing: "M229 125C234 127 237 124 240 118C241 124 241 134 237 143L232 136Z",
            lashes: "M236 131l7-3M231 124l3-7M231 153l5 1",
            shut: "M197 150Q218 156 236 142", shutLashes: "M233 145l6 3M228 148l4 4",
            happy: "M197 154Q214 130 237 145",
            iris: (210, 143), shine: (204, 139), bottom: 154, isRight: true
        )
    }

    private static func draw(_ eye: Eye, _ look: AvatarLook, _ p: AvatarPen, _ eyes: AvatarPose.Eyes, _ blink: Double, gaze: (x: Double, y: Double)) {
        let c = p.c, hasLashes = look.lashes == .long
        if blink > 0.7 || eyes == .happy {
            p.line(eyes == .happy ? eye.happy : eye.shut, .outline, eyes == .happy ? 4.4 : 4)
            if hasLashes { p.line(eye.shutLashes, .outline, 1.7) }
            return
        }
        c.saveGState()
        c.translateBy(x: 0, y: eye.bottom)
        c.scaleBy(x: 1, y: 1 - blink * 0.9)
        c.translateBy(x: 0, y: -eye.bottom)
        var gaze = gaze
        if eyes == .wide {
            c.translateBy(x: eye.iris.x, y: eye.bottom - 14)
            c.scaleBy(x: 1.07, y: 1.13)
            c.translateBy(x: -eye.iris.x, y: 14 - eye.bottom)
        }
        // Both look at her nose.
        if eyes == .crossed { gaze = (eye.isRight ? -10 : 10, 3) }
        p.fill(eye.shape, 0xf6efeb)
        p.within(SVG.path(eye.shape)) {
            let x = eye.iris.x + gaze.x, y = eye.iris.y + gaze.y
            let iris = p.oval(x, y, 17.5, 19), dark: Ink = 0x1d100e
            let colour = AvatarColours.pick(look.eyeColour, from: AvatarColours.eyes)
            let tones = [dark.cg(), colour.mixed(with: dark, 0.62).cg(), colour.mixed(with: 0xffd9a8, 0.16).cg()] as CFArray
            p.within(iris) {
                guard let fade = CGGradient(colorsSpace: Ink.space, colors: tones, locations: [0, 0.42, 1]) else { return }
                c.drawLinearGradient(fade, start: CGPoint(x: 0, y: y - 17), end: CGPoint(x: 0, y: y + 17), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            }
            p.line(iris, dark, 2)
            p.fill(p.oval(x + 1, y - 1, 8, 9), 0x170c0b)
            p.line(eye.lid, .outline, 9, 0.28)
        }
        // Sad eyes shine more.
        let shine = p.oval(eye.shine.x + gaze.x, eye.shine.y + gaze.y, eyes == .sad ? 7 : 5.6, eyes == .sad ? 5.6 : 4.3, turn: -0.25)
        p.within(SVG.path(eye.shape)) { p.fill(shine, 0xffffff) }
        p.fill(p.dot(eye.iris.x + gaze.x - 6, eye.iris.y + gaze.y + 10, 1.5), 0xffdcb8, 0.8)
        p.fill(p.dot(eye.iris.x + gaze.x + 7, eye.iris.y + gaze.y + 9, 1), 0xffdcb8, 0.8)
        p.line(eye.shape, .outline, 1.6)
        p.line(eye.lid, .outline, hasLashes ? 4.8 : 3.8)
        if hasLashes {
            p.fill(eye.wing, .outline)
            p.line(eye.lashes, .outline, 1.7)
        }
        c.restoreGState()
    }

    private static func drawBrows(_ look: AvatarLook, _ p: AvatarPen, _ brows: Mood.Brows, lift: Double) {
        let left = "M121 124C126 113 144 109 157 117C158 119 157 121 155 121C143 118 132 119 121 124Z"
        let right = "M189 113C188 106 200 97 212 97C221 97 228 101 232 106C218 103 203 104 191 114Z"
        // Mostly dark, so they show on every skin and with light hair.
        let ink = p.hair.base.mixed(with: .outline, 0.85)
        for (shape, x, y, move) in [(left, 139.0, 117.0, brows.left), (right, 210, 105, brows.right)] {
            p.c.saveGState()
            // Each one turns around its own middle.
            p.c.translateBy(x: x, y: y + lift + move.lift)
            p.c.rotate(by: move.turn)
            p.c.translateBy(x: -x, y: -y)
            p.fill(shape, ink)
            switch look.brows {
            case .thin: break
            case .natural: p.line(shape, ink, 1.4)
            case .thick: p.line(shape, ink, 3.4)
            }
            p.c.restoreGState()
        }
    }

    private static func drawMouth(_ look: AvatarLook, _ p: AvatarPen, _ mouth: AvatarPose.Mouth) {
        let colour: Ink? = switch look.lips {
        case .natural: nil
        case .rose: 0xc26a70
        case .berry: 0x8f3f52
        }
        if [.kiss, .wow, .sad].contains(mouth) {
            // These bring their own lips.
        } else if let colour {
            p.fill("M173 183Q181 177.5 187 181Q193 176 202 178.5Q196 191 187.5 192Q178 191 173 183Z", colour)
            p.line("M181 188Q188 190 194 186", 0xffffff, 1.6, 0.25)
        } else {
            p.fill("M176 185Q189 190 200 181Q194 191 187 191Q180 191 176 185Z", p.skin.light, 0.6)
        }
        switch mouth {
        case .smile:
            p.line("M174 183Q188 189 201 179", .outline, 2.4)
            if look.beard != .full { p.line("M173.5 183h.1M201.5 178.5h.1", .outline, 4) }
        case .asleep:
            p.line("M180 184Q188 188 196 182", .outline, 2.4)
        case .grin:
            let open = SVG.path("M171 180Q188 187 204 175Q204 195 190 197Q175 197 171 180Z")
            p.fill(open, 0x6b2f30)
            p.within(open) {
                p.fill("M168 176Q188 190 208 172V181Q188 195 168 186Z", 0xefe6e0)
                p.fill(p.oval(190, 197, 9, 5), 0xc77a78)
            }
            p.line(open, .outline, 2.4)
        case .pout:
            p.glow(141, 184, 19, p.skin.light, 0x88)
            p.glow(229, 170, 17, p.skin.light, 0x88)
            p.fill("M178 188Q182 179 188 182Q194 177 199 184Q196 192 188 192Q181 193 178 188Z", colour ?? p.skin.base.mixed(with: p.skin.light, 0.75))
            p.line("M179 188Q188 181 199 185", .outline, 2.4)
            p.line("M184 197Q189 199 194 196", p.skin.dark, 2, 0.8)
        case .laugh:
            let open = SVG.path("M168 179Q188 186 207 173Q209 205 190 208Q170 207 168 179Z")
            p.fill(open, 0x6b2f30)
            p.within(open) {
                p.fill("M164 174Q188 190 212 168V180Q188 195 164 185Z", 0xefe6e0)
                p.fill(p.oval(191, 206, 12, 8), 0xc77a78)
            }
            p.line(open, .outline, 2.6)
        case .wow:
            let open = p.oval(188, 190, 8, 12, turn: -0.1)
            p.fill(open, 0x6b2f30)
            p.within(open) { p.fill(p.oval(188, 200, 7, 5), 0xc77a78) }
            p.line(open, .outline, 2.6)
        case .sad:
            p.fill("M177 192Q180 184 188 185Q196 182 201 188Q196 196 189 195Q182 197 177 192Z", colour ?? p.skin.base.mixed(with: p.skin.light, 0.7))
            p.line("M177 192Q183 185 188 188Q194 183 201 188", .outline, 2.4)
            p.line("M184 200Q189 202 194 199", p.skin.dark, 2, 0.8)
        case .kiss:
            p.glow(141, 184, 19, p.skin.light, 0x66)
            let lips = "M190 178Q202 177 200 184Q198 186 195 186Q201 189 198 194Q192 198 187 193Q183 185 190 178Z"
            p.fill(lips, colour ?? p.skin.base.mixed(with: p.skin.light, 0.8))
            p.line(lips, .outline, 2.2)
            p.line("M188 186H195", .outline, 2)
        case .tongue:
            let tongue = "M180 184V197Q181 207 190 206Q199 205 198 195L197 181Z"
            p.fill(tongue, 0xc77a78)
            p.line(tongue, .outline, 2.4)
            p.line("M189 187L190 196", 0x9d5557, 1.6, 0.8)
            p.line("M173 182Q188 189 203 177", .outline, 2.6)
        // Drawn later, in front of a scarf.
        case .gum: break
        case .yawn:
            let open = p.oval(188, 187, 8.5, 10.5, turn: -0.15)
            p.fill(open, 0x6b2f30)
            p.line(open, .outline, 2.4)
            p.within(open) { p.fill(p.oval(188, 196, 7, 5), 0xc77a78) }
        }
    }
}
