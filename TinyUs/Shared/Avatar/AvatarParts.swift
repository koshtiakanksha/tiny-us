//
//  AvatarParts.swift
//  Shared by the watch app and the watch face widget
//
//  Hats, clothes, beards, glasses and earrings. A new one is one new case.
//

import CoreGraphics
import Foundation

// MARK: - Hats

nonisolated extension AvatarLook.Hat {
    /// A scarf or turban is drawn instead of the hair. The others sit on top of it.
    var hidesHair: Bool { self == .headscarf || self == .turban }

    /// With a hat on top, hair is only drawn below this line.
    static let hatLine = "M-20 330V236Q44 124 100 106Q176 66 254 92Q306 104 326 226V330Z"

    var ear: Double { self == .headscarf ? 0 : 12 }
    var shade: String {
        self == .headscarf ? "M112 176C108 110 136 72 182 68C226 70 246 112 246 172" : AvatarShade.high
    }

    func draw(_ layer: Layer, with p: AvatarPen) {
        switch (self, layer) {
        case (.beanie, .front): beanieFront(p)
        case (.cap, .front): capFront(p)
        case (.turban, .front): turbanFront(p)
        case (.headscarf, .back):
            let shape = p.blob([[180, 28], [122, 42], [92, 92], [88, 150], [96, 206], [112, 250], [250, 250], [266, 200], [270, 146], [254, 82], [222, 40], [180, 28]])
            p.line(shape, .outline, 4)
            p.fill(shape, p.scarf.dark)
        case (.headscarf, .over):
            let shape = p.blob([[104, 196], [96, 232], [108, 262], [140, 284], [182, 292], [224, 282], [256, 256], [262, 226], [250, 190], [180, 206], [104, 196]])
            p.line(shape, .outline, 4)
            p.fill(shape, p.scarf.base)
            p.within(shape) {
                p.glow(150, 262, 50, p.scarf.light, 0x99)
                p.line("M108 214C140 244 206 250 256 206", p.scarf.dark, 16, 0.45)
                p.line("M102 226C140 262 214 262 258 222M108 246C146 276 200 278 240 258M132 238C150 262 176 278 196 288", p.scarf.dark, 2, 0.75)
            }
        case (.headscarf, .front): headscarfFront(p)
        default: break
        }
    }
}

nonisolated private func beanieFront(_ p: AvatarPen) {
    let dome = p.blob([[102, 112], [100, 74], [122, 36], [164, 16], [208, 18], [242, 44], [256, 84], [252, 96], [230, 86], [184, 78], [134, 90], [102, 112]])
    p.line(dome, .outline, 4.4)
    p.fill(dome, p.scarf.base)
    p.within(dome) {
        p.glow(146, 48, 46, p.scarf.light, 0xaa)
        p.glow(240, 70, 36, p.scarf.dark, 0x66)
        p.line("M126 100Q120 56 150 24M152 90Q148 48 172 18M180 84Q182 46 190 18M208 84Q216 50 208 20M234 90Q240 60 226 32", p.scarf.dark, 1.8, 0.5)
    }
    let band = p.blob([[94, 122], [93, 102], [126, 78], [180, 64], [230, 72], [260, 92], [262, 110], [232, 94], [184, 87], [134, 99], [94, 122]])
    p.line(band, .outline, 4)
    p.fill(band, p.scarf.light)
    p.within(band) {
        for i in 0..<15 {
            let u = Double(i) / 14, x = 98 + u * 160, y = 112 - sin(u * 2.5) * 40 + u * 8
            p.line(p.straight(x, y - 16, x + (u - 0.5) * -3, y + 14), p.scarf.dark, 1.7, 0.6)
        }
    }
}

nonisolated private func capFront(_ p: AvatarPen) {
    let dome = p.blob([[101, 112], [99, 78], [120, 42], [160, 24], [204, 24], [240, 48], [255, 84], [252, 93], [230, 84], [188, 80], [144, 88], [101, 112]])
    p.line(dome, .outline, 4.4)
    p.fill(dome, p.scarf.base)
    p.within(dome) {
        p.glow(146, 54, 44, p.scarf.light, 0xaa)
        p.line("M182 24Q170 50 172 84M182 24Q130 44 116 100M182 24Q230 40 242 92", p.scarf.dark, 1.8, 0.65)
    }
    let button = p.blob([[182, 20], [176, 24], [182, 28], [189, 24], [182, 20]])
    p.line(button, .outline, 2.4)
    p.fill(button, p.scarf.light)
    let brim = p.blob([[98, 114], [108, 88], [142, 70], [186, 63], [230, 70], [258, 96], [232, 92], [190, 92], [146, 100], [98, 114]])
    p.line(brim, .outline, 4)
    p.fill(brim, p.scarf.dark)
    p.within(brim) {
        p.glow(170, 74, 50, p.scarf.light, 0x66)
        p.line("M106 104Q134 80 186 73Q228 74 250 90", p.scarf.light, 1.4, 0.5)
    }
}

nonisolated private func headscarfFront(_ p: AvatarPen) {
    let shape = p.blob([[180, 26], [122, 40], [92, 90], [88, 150], [98, 200], [132, 230], [184, 238], [236, 224], [264, 190], [270, 144], [254, 82], [222, 38], [180, 26]])
    let hole = p.blob([[180, 70], [144, 82], [122, 114], [116, 152], [124, 184], [150, 205], [184, 212], [218, 206], [240, 186], [245, 152], [238, 112], [216, 82], [180, 70]])
    let both = CGMutablePath()
    both.addPath(shape)
    both.addPath(hole)
    p.line(both, .outline, 4)
    p.within(both, evenOdd: true) {
        p.fill(shape, p.scarf.base)
        p.glow(136, 66, 50, p.scarf.light, 0xaa)
        p.glow(236, 70, 36, p.scarf.light, 0x77)
        p.glow(250, 190, 34, p.scarf.dark, 0x77)
        p.line(hole, p.scarf.dark, 9, 0.5)
        p.line("M150 40C112 70 100 120 104 180M182 32C132 52 110 100 112 160M206 36C246 66 262 116 256 184M104 196C130 224 170 230 214 224", p.scarf.dark, 2, 0.7)
        p.line(hole, p.scarf.light, 2, 0.5)
    }
    p.line(hole, .outline, 2)
}

nonisolated private func turbanFront(_ p: AvatarPen) {
    let shape = p.blob([[108, 136], [94, 104], [98, 64], [126, 30], [170, 12], [212, 14], [248, 38], [264, 78], [258, 114], [249, 128], [236, 98], [212, 82], [190, 76], [160, 82], [134, 98], [108, 136]])
    p.line(shape, .outline, 4.4)
    p.fill(shape, p.scarf.base)
    p.within(shape) {
        p.glow(140, 54, 46, p.scarf.light, 0xaa)
        p.glow(230, 54, 36, p.scarf.light, 0x77)
        p.line("M108 136C134 98 160 82 190 76C212 82 236 98 249 128", p.scarf.dark, 9, 0.45)
        p.line("M190 76C156 74 122 92 100 120M190 70C152 62 116 76 95 100M191 62C158 46 120 54 98 78M192 54C168 32 138 32 116 44", p.scarf.dark, 2.2, 0.8)
        p.line("M192 76C220 78 244 96 256 118M193 68C226 64 250 80 262 100M194 60C224 46 250 56 262 76M194 52C214 30 234 28 250 42", p.scarf.dark, 2.2, 0.8)
        p.line("M186 72C154 67 120 83 100 108M198 72C226 72 248 88 258 108M188 56C160 40 132 42 110 58", p.scarf.light, 2.4, 0.35)
        p.line("M190 76Q194 58 192 40Q190 26 182 14", p.scarf.dark, 2.4, 0.8)
    }
}

// MARK: - Clothes

nonisolated extension AvatarLook.Top {
    var outline: String {
        switch self {
        case .sweater: "M94 306C97 266 110 243 136 240C148 238 156 238 165 236C174 252 200 254 212 235C244 230 262 262 262 300Q262 306 256 306Z"
        case .hoodie: "M90 306C92 266 108 246 138 241C150 252 168 262 188 264C208 260 224 250 232 238C256 242 268 268 268 300Q268 306 262 306Z"
        case .shirt: "M94 306C97 266 110 243 136 240L163 234L188 268L214 233C246 230 262 262 262 300Q262 306 256 306Z"
        case .kurta: "M94 306C97 266 110 243 136 240L162 234C170 246 178 252 186 256L188 262L191 256C200 252 208 245 214 233C246 230 262 262 262 300Q262 306 256 306Z"
        }
    }

    /// Before the neck is drawn.
    func drawBehind(with p: AvatarPen) {
        switch self {
        case .sweater: break
        case .hoodie:
            let hood = SVG.path("M136 246C132 222 158 214 183 216C210 212 238 218 234 244C224 262 150 264 136 246Z")
            p.line(hood, .outline, 5)
            p.fill(hood, p.cloth.dark)
        case .shirt, .kurta: p.fill("M160 236L188 270L218 234Z", p.skin.base)
        }
    }

    /// Collars, buttons and strings.
    func drawDetails(with p: AvatarPen) {
        switch self {
        case .sweater:
            p.within(SVG.path(outline)) {
                p.line("M160 262C180 272 226 268 229 238", p.cloth.dark, 1.9, 0.8)
                p.line("M181 252 178 264M196 252 199 266M208 246 217 258M171 247 165 258", p.cloth.dark, 1.7, 0.55)
            }
        case .hoodie:
            let collar = SVG.path("M137 240C146 254 166 262 187 264C188 270 188 276 186 280C162 278 136 262 130 243ZM233 237C226 250 208 260 189 264C188 270 189 276 191 280C214 274 236 258 240 240Z")
            p.line(collar, .outline, 2.6)
            p.fill(collar, p.cloth.base)
            p.within(collar) {
                p.glow(150, 258, 26, p.cloth.light, 0xaa)
                p.glow(224, 254, 24, p.cloth.light, 0x99)
            }
            for (x, end) in [(172.0, 298.0), (206, 296)] {
                let swing = p.sway * 1.2
                let string = p.arc(x, 276, x - 1 + swing, 286, x + swing, end)
                p.line(string, .outline, 6.4)
                p.line(string, 0xd9d0c4, 3.6)
            }
        case .shirt:
            p.line("M188 268Q190 288 188 306M197 266Q200 286 198 306", p.cloth.dark, 1.7, 0.8)
            for y in [280.0, 298] {
                p.fill(p.dot(193.5, y, 2.3), p.cloth.light)
                p.line(p.dot(193.5, y, 2.3), p.cloth.dark, 1)
            }
            for d in ["M162 228C158 236 154 246 154 256L170 270L189 266C178 258 168 246 162 228Z", "M215 227C220 236 226 244 228 252L212 268L189 266C200 256 210 244 215 227Z"] {
                p.line(d, .outline, 3)
                p.fill(d, p.cloth.light)
                p.within(SVG.path(d)) { p.glow(190, 268, 34, p.cloth.dark, 0x66) }
            }
        case .kurta:
            let band = "M159 226C164 240 174 250 187 254L186 264C170 260 157 250 152 236ZM217 225C212 239 203 249 191 254L193 264C208 259 219 248 224 235Z"
            p.line(band, .outline, 2.8)
            p.fill(band, p.cloth.light)
            p.line("M181 262H198L199 306H181Z", p.cloth.dark, 2.4, 0.9)
            p.fill("M181 262H198L199 306H181Z", p.cloth.light)
            p.line("M185 266V306M194.5 266V306", p.cloth.dark, 1.1, 0.7)
            for y in [272.0, 285, 298] { p.fill(p.dot(189.8, y, 2), p.cloth.dark) }
        }
    }
}

// MARK: - Facial hair

nonisolated extension AvatarLook.Beard {
    private static let jaw = "M113 150C118 164 122 172 134 178C150 184 158 174 172 171C182 168 192 167 202 168C214 170 222 172 232 164C240 158 243 150 245 140C250 168 248 184 236 198C224 212 206 221 186 222C160 222 134 212 122 194C114 182 111 168 113 150Z"
    private static let small = ["M187 172C178 168 166 173 159 183C169 183 181 182 188 178Z", "M187 172C196 166 208 168 216 176C206 178 196 179 188 178Z"]
    private static let big = ["M187 169C176 164 162 169 151 184C146 188 142 187 140 184C143 194 154 194 163 190C172 186 183 184 188 179Z", "M187 169C198 161 212 163 222 174C228 177 231 175 232 172C231 182 221 185 212 182C203 180 194 181 188 179Z"]

    func draw(with p: AvatarPen, face: CGPath) {
        switch self {
        case .none: break
        case .stubble:
            p.within(face) {
                p.fill(Self.jaw, p.hair.base, 0.24)
                for d in Self.small { p.fill(d, p.hair.base, 0.24) }
                p.within(SVG.path(Self.jaw)) {
                    for i in 0..<120 {
                        let x = 112 + 136 * scatter(i, 0.6180339), y = 150 + 66 * scatter(i, 0.7548777)
                        p.line(p.straight(x, y, x + (x - 184) * 0.012, y + 2.2), p.hair.dark, 0.9, 0.42)
                    }
                }
            }
        case .moustache:
            for d in Self.big {
                p.line(d, p.hair.dark, 2.4)
                p.fill(d, p.hair.base)
                p.within(SVG.path(d)) { p.line("M186 172Q168 170 150 186M189 172Q208 166 226 177", p.hair.light, 1.6, 0.4) }
            }
        case .full:
            p.line(Self.jaw, p.hair.dark, 2.6)
            p.fill(Self.jaw, p.hair.base)
            p.within(SVG.path(Self.jaw)) {
                p.glow(150, 204, 40, p.hair.light, 0x44)
                for i in 0..<17 {
                    let u = Double(i) / 16, k = (u - 0.5) * 9
                    let x = 122 + u * 120 - k * 0.4, y = 184 + sin(u * .pi) * 22 - u * 8
                    let dark = i % 3 != 0
                    p.line(p.arc(x, y, x + k * 0.2, y + 7, x + k, y + 13), dark ? p.hair.dark : p.hair.light, 1.2, dark ? 0.7 : 0.45)
                }
            }
            p.fill("M169 182C176 176 200 173 207 177C205 190 196 195 187 195C178 195 171 191 169 182Z", p.skin.base)
            for d in Self.small {
                p.fill(d, p.hair.base)
                p.line(d, p.hair.dark, 1.2)
            }
        }
    }
}

// MARK: - Glasses and earrings

nonisolated extension AvatarLook.Glasses {
    func draw(with p: AvatarPen) {
        guard self != .none else { return }
        let frame = CGMutablePath()
        let isRound = self == .round
        if isRound {
            frame.addPath(p.oval(141, 154, 29, 27, turn: -0.08))
            frame.addPath(p.oval(215, 140, 27, 26, turn: -0.08))
        } else {
            for (x, y, w, h) in [(140.0, 155.0, 58.0, 44.0), (215, 140, 54, 43)] {
                let place = CGAffineTransform(translationX: x, y: y).rotated(by: -7 * .pi / 180)
                frame.addRoundedRect(in: CGRect(x: -w / 2, y: -h / 2, width: w, height: h), cornerWidth: 9, cornerHeight: 9, transform: place)
            }
        }
        p.fill(frame, 0xffffff, 12.0 / 255)
        p.line(frame, .outline, isRound ? 4.6 : 5)
        p.line(frame, 0x6d5a50, 1.4, 0.8)
        p.line(isRound ? "M170 149Q178 142 188 145M112 151L106 152M242 137L248 137" : "M169 150Q178 143 188 145M111 155L105 153M242 137L248 136", .outline, 4.4)
        p.line(isRound ? "M124 146q4-9 12-11M200 131q4-7 10-9" : "M120 146l10-5M196 131l9-4", 0xffffff, 2.6, 0.22)
    }
}

nonisolated extension AvatarLook.Earrings {
    func draw(with p: AvatarPen) {
        let gold: Ink = 0xd3ae68
        for (x, y) in [(107.0, 187.0), (251, 175)] {
            switch self {
            case .none: break
            case .stud:
                p.line(p.dot(x, y, 3.4), .outline, 1.8)
                p.fill(p.dot(x, y, 3.4), gold)
                p.fill(p.dot(x - 1, y - 1, 1), 0xfff6df)
            case .hoop:
                p.line(p.oval(x, y + 9, 7.5, 9.5), .outline, 4.6)
                p.line(p.oval(x, y + 9, 7.5, 9.5), gold, 2.4)
            }
        }
    }
}
