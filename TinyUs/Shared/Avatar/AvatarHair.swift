//
//  AvatarHair.swift
//  Shared by the watch app and the watch face widget
//
//  Every hairstyle, in up to three layers. A new hairstyle is one new case here.
//

import CoreGraphics
import Foundation

nonisolated enum Layer {
    /// Behind the body, on the shoulders, or over the face.
    case back, over, front
}

nonisolated enum AvatarShade {
    static let long = "M196 62C168 62 152 84 143 108C134 126 122 138 108 146M196 64C224 72 238 100 246 142"
    static let high = "M112 128C122 118 124 100 134 88C160 78 206 72 226 84C234 98 236 110 246 122"
}

nonisolated extension AvatarLook.Hair {
    /// How much of the ears shows beside the hair.
    var ear: Double {
        switch self {
        case .wavy, .straight, .bangs, .bob, .curly: 9
        default: 12
        }
    }

    /// The soft shadow the hair throws on the forehead.
    var shade: String? {
        switch self {
        case .wavy, .straight, .bob, .curly: AvatarShade.long
        case .bangs: "M106 126C140 118 196 112 250 104"
        case .bun, .ponytail, .short, .quiff, .crop: AvatarShade.high
        case .buzz, .bald: nil
        }
    }

    func draw(_ layer: Layer, with p: AvatarPen) {
        switch (self, layer) {
        case (.wavy, .back): wavyBack(p)
        case (.wavy, .over):
            p.lock([[92, 160], [106, 206], [130, 234], [126, 266], [132, 290], [152, 306]], 28, root: 0.8)
            p.lock([[104, 168], [118, 208], [150, 224], [166, 242], [156, 266], [158, 286], [174, 284]], 24, root: 0.8)
        case (.wavy, .front): wavyFront(p)
        case (.straight, .back): longBack(p, 292)
        case (.straight, .front): longFront(p, 290)
        case (.bangs, .back): longBack(p, 280)
        case (.bangs, .front): bangsFront(p)
        case (.bob, .back):
            p.mass([[190, 42], [124, 46], [82, 92], [68, 150], [66, 206], [90, 232], [180, 226], [256, 226], [280, 196], [274, 150], [250, 86], [190, 42]])
            p.lock([[240, 90], [266, 140], [276, 186], [252, 226]], 30, root: 0.8)
            p.lock([[104, 120], [74, 160], [66, 204], [98, 236]], 32, root: 0.8)
            p.lock([[112, 130], [92, 170], [86, 206], [116, 232]], 28, root: 0.8)
        case (.bob, .front):
            p.lock([[196, 58], [232, 62], [254, 104], [266, 150], [266, 188], [244, 212]], 30)
            p.lock([[202, 50], [160, 32], [108, 62], [80, 116], [68, 168], [74, 206], [100, 226]], 38)
            p.lock([[202, 50], [170, 36], [130, 66], [106, 114], [88, 158], [88, 194], [108, 212]], 33)
            p.lock([[198, 58], [172, 44], [146, 72], [126, 108], [104, 142], [96, 172]], 24)
            p.lock([[200, 62], [210, 42], [192, 26], [160, 30], [134, 46]], 17, root: 0.5)
        case (.bun, .back): bunBack(p)
        case (.bun, .front):
            combed(p, to: 194, 36)
            wisp(p, [[122, 112], [106, 136], [100, 168], [108, 190]], 6)
            wisp(p, [[244, 108], [256, 134], [256, 158], [250, 172]], 5)
        case (.ponytail, .back):
            p.lock([[226, 52], [272, 50], [294, 96], [284, 150], [296, 196], [280, 232]], 38, root: 0.6)
            p.lock([[226, 56], [264, 66], [278, 112], [268, 162], [276, 204], [262, 222]], 32, root: 0.6)
            p.lock([[228, 58], [282, 58], [304, 112], [298, 150], [304, 176]], 14, root: 0.6)
            p.line("M240 40Q256 52 250 72", 0x8b6f73, 9)
            p.line("M240 40Q256 52 250 72", .outline, 1.2, 0.4)
        case (.ponytail, .front):
            combed(p, to: 246, 56)
            wisp(p, [[122, 112], [106, 136], [100, 168], [108, 190]], 6)
        case (.curly, .back):
            p.mass([[182, 36], [118, 46], [84, 92], [72, 146], [78, 196], [104, 216], [180, 200], [246, 212], [272, 190], [278, 140], [258, 84], [220, 46], [182, 36]])
            for i in 0..<24 {
                let u = (118 + Double(i) * 304 / 23) * .pi / 180
                p.curl(178 + 99 * cos(u), 130 + 101 * sin(u), Double(17 + i * 7 % 6), Double(i) * 2.3)
            }
        case (.curly, .front):
            for i in 0..<17 {
                let u = (150 + Double(i) * 240 / 16) * .pi / 180
                p.curl(179 + 82 * cos(u), 128 + 82 * sin(u), Double(17 + i * 5 % 6), Double(i) * 1.9 + 1)
            }
            curls(p, [[106, 146, 12], [113, 118, 15], [128, 92, 17], [252, 130, 12], [241, 98, 15], [150, 72, 17], [218, 74, 16], [184, 64, 17], [202, 60, 12], [168, 58, 12]])
        case (.short, .front):
            tightCap(p)
            p.lock([[196, 50], [224, 46], [246, 70], [252, 112]], 30, outline: 1.6)
            p.lock([[214, 52], [176, 30], [132, 46], [110, 82], [108, 116]], 36, outline: 1.6)
            p.lock([[214, 56], [180, 40], [146, 56], [124, 86], [118, 110]], 32, outline: 1.6)
            p.lock([[214, 60], [188, 48], [160, 62], [140, 88]], 28, outline: 1.6)
        case (.quiff, .front): quiffFront(p)
        case (.crop, .front):
            tightCap(p)
            curls(p, [[116, 82, 13], [122, 62, 14], [140, 46, 15], [163, 36, 15], [187, 32, 15], [210, 38, 15], [230, 52, 14], [241, 72, 13], [130, 84, 14], [146, 68, 15], [168, 58, 15], [192, 56, 15], [214, 64, 15], [230, 82, 13], [152, 84, 11], [174, 76, 12], [198, 76, 12]])
        case (.buzz, .front):
            let shape = tight(p)
            p.fill(shape, p.hair.base, 0.82)
            p.line(shape, p.hair.dark, 2, 0.5)
            p.within(shape) {
                p.glow(156, 62, 40, p.hair.light, 0x44)
                for i in 0..<150 {
                    let x = 104 + 148 * scatter(i, 0.6180339), y = 42 + 100 * scatter(i, 0.7548777)
                    let dark = i % 3 != 0
                    p.line(p.straight(x, y, x + 1.5, y - 2), dark ? p.hair.dark : p.hair.light, 1, dark ? 0.5 : 0.35)
                }
            }
        case (.bald, .front):
            p.glow(158, 72, 24, 0xffffff, 0x30)
            p.line("M142 74Q152 60 170 58", 0xffffff, 4, 0.16)
        default: break
        }
    }
}

/// Spreads dots evenly, without rows. Always the same way, so nothing flickers.
nonisolated func scatter(_ i: Int, _ step: Double) -> Double {
    (Double(i) * step).truncatingRemainder(dividingBy: 1)
}

nonisolated private func wisp(_ p: AvatarPen, _ points: AvatarPen.Points, _ width: Double) {
    p.lock(points, width, root: 0.8, strands: false, outline: 1.2)
}

nonisolated private func curls(_ p: AvatarPen, _ list: AvatarPen.Points) {
    for (i, one) in list.enumerated() { p.curl(one[0], one[1], one[2], Double(i) * 2.1) }
}

nonisolated private func wavyBack(_ p: AvatarPen) {
    p.mass([[190, 42], [122, 48], [74, 90], [52, 150], [44, 205], [40, 250], [56, 292], [100, 304], [180, 290], [250, 290], [276, 262], [276, 205], [270, 150], [250, 88], [190, 42]])
    // Right side
    p.lock([[236, 80], [258, 120], [266, 160], [284, 186], [270, 204]], 13)
    p.lock([[228, 70], [256, 130], [262, 180], [284, 218], [288, 244], [276, 260]], 20)
    p.lock([[238, 110], [250, 165], [246, 205], [268, 240], [278, 268], [270, 286]], 25)
    p.lock([[236, 140], [238, 190], [232, 220], [252, 250], [262, 282]], 24)
    // Left side
    p.lock([[92, 110], [60, 122], [45, 145], [56, 168]], 13)
    p.lock([[84, 150], [56, 180], [36, 200], [42, 220]], 14)
    p.lock([[92, 160], [62, 205], [34, 238], [30, 258], [40, 270]], 18)
    p.lock([[96, 170], [70, 215], [46, 250], [46, 284], [62, 298]], 27)
    p.lock([[108, 175], [84, 220], [66, 255], [74, 290], [98, 303]], 30)
    p.lock([[118, 185], [104, 225], [88, 255], [96, 288], [122, 304]], 30)
}

nonisolated private func wavyFront(_ p: AvatarPen) {
    // Right of the parting
    p.lock([[196, 60], [226, 66], [246, 104], [250, 150], [262, 190], [250, 222]], 26)
    p.lock([[194, 56], [228, 50], [256, 92], [262, 138], [276, 172], [268, 200]], 27)
    // Left of the parting, outside in
    p.lock([[204, 50], [160, 32], [108, 60], [82, 108], [60, 150], [60, 196]], 36)
    p.lock([[204, 48], [172, 27], [122, 50], [98, 102], [70, 140], [54, 174], [64, 212]], 36)
    p.lock([[202, 50], [172, 34], [136, 62], [116, 108], [82, 144], [66, 182], [80, 216]], 34)
    p.lock([[198, 56], [170, 42], [142, 70], [122, 108], [94, 140], [78, 176], [90, 206]], 27)
    // The little lift at the top
    p.lock([[200, 62], [210, 42], [192, 25], [160, 28], [132, 44]], 19, root: 0.5)
    p.lock([[196, 62], [184, 46], [163, 54], [146, 78], [130, 106], [112, 130]], 13)
    p.line("M150 78Q143 100 134 114Q126 126 113 137", p.hair.dark, 1.3, 0.8)
    // Loose wisps
    wisp(p, [[82, 104], [56, 116], [42, 138], [46, 158], [54, 166]], 5)
    wisp(p, [[52, 178], [36, 190], [32, 206], [42, 220]], 5)
    wisp(p, [[46, 226], [28, 240], [27, 258], [38, 270]], 5)
    wisp(p, [[258, 98], [270, 116], [276, 132], [272, 146]], 5)
    wisp(p, [[266, 150], [284, 172], [284, 192], [270, 202]], 5)
    wisp(p, [[276, 214], [292, 234], [290, 250], [278, 258]], 5)
}

nonisolated private func longBack(_ p: AvatarPen, _ end: Double) {
    p.mass([[190, 42], [126, 46], [86, 88], [74, 150], [68, 210], [66, end - 14], [84, end], [180, end - 6], [256, end], [272, end - 14], [270, 200], [264, 140], [248, 86], [190, 42]])
}

nonisolated private func longFront(_ p: AvatarPen, _ end: Double) {
    p.sheet([[194, 54], [232, 44], [260, 88], [270, 150], [272, 215], [264, end - 12]],
            [[194, 60], [222, 72], [240, 112], [250, 166], [250, 220], [242, end]])
    p.sheet([[206, 46], [156, 22], [104, 54], [78, 118], [67, 200], [72, end - 8]],
            [[206, 58], [172, 58], [138, 94], [112, 138], [110, 206], [124, end + 4]], 8)
    p.lock([[202, 60], [208, 42], [190, 27], [158, 30], [132, 46]], 16, root: 0.5)
}

nonisolated private func bangsFront(_ p: AvatarPen) {
    p.sheet([[206, 44], [244, 60], [264, 110], [270, 160], [271, 215], [262, 268]],
            [[206, 60], [232, 92], [242, 130], [249, 170], [250, 220], [242, 278]])
    p.sheet([[160, 34], [112, 58], [84, 116], [74, 170], [68, 225], [76, 270]],
            [[160, 60], [128, 92], [112, 130], [108, 172], [108, 225], [112, 280]])
    let fringe = p.blob([[104, 132], [102, 92], [124, 52], [158, 34], [196, 30], [232, 46], [250, 82], [253, 112], [242, 108], [232, 101], [222, 104], [212, 100], [200, 106], [188, 103], [176, 110], [162, 108], [150, 116], [138, 115], [126, 124], [116, 124], [104, 132]])
    p.line(fringe, p.hair.dark, 3)
    p.fill(fringe, p.hair.base)
    p.within(fringe) {
        p.glow(156, 66, 44, p.hair.light, 0x66)
        p.glow(222, 66, 28, p.hair.light, 0x44)
        func strand(_ x: Double, _ y: Double) -> CGPath { p.arc(x, y, x * 0.8 + 34, y - 40, x * 0.35 + 124, 34) }
        for (x, y) in [(116.0, 124.0), (138, 115), (162, 108), (188, 103), (212, 100), (232, 101)] {
            p.line(strand(x, y), p.hair.dark, 1.7, 0.7)
        }
        for (x, y) in [(127.0, 122.0), (150, 114), (175, 108), (200, 104), (222, 102), (243, 106)] {
            p.line(strand(x, y), p.hair.dark, 0.9, 0.5)
            p.line(p.arc(x - 4, y - 8, x * 0.8 + 30, y - 42, x * 0.4 + 112, 44), p.hair.light, 4, 0.15)
        }
    }
}

nonisolated private func bunBack(_ p: AvatarPen) {
    let bun = p.blob([[170, 42], [160, 26], [170, 9], [192, 4], [214, 9], [224, 26], [214, 42], [192, 48], [170, 42]])
    p.line(bun, p.hair.dark, 3.4)
    p.fill(bun, p.hair.base)
    p.within(bun) {
        p.glow(182, 16, 20, p.hair.light, 0x77)
        p.line("M164 32Q180 8 206 14Q222 24 206 36Q188 42 182 30Q184 20 198 24", p.hair.dark, 1.7, 0.75)
        p.line("M170 20Q188 6 208 10", p.hair.light, 2, 0.35)
        p.line("M166 38Q190 50 218 38", p.hair.dark, 6, 0.5)
    }
}

/// Hair combed tightly back towards one point.
nonisolated private func combed(_ p: AvatarPen, to tx: Double, _ ty: Double) {
    let cap = p.blob([[107, 148], [101, 104], [118, 60], [150, 38], [184, 32], [222, 40], [248, 72], [253, 112], [248, 136], [243, 116], [234, 92], [212, 72], [186, 65], [158, 71], [136, 92], [122, 120], [107, 148]])
    p.line(cap, p.hair.dark, 3.4)
    p.fill(cap, p.hair.base)
    p.within(cap) {
        p.glow(150, 58, 44, p.hair.light, 0x66)
        p.glow(222, 62, 26, p.hair.light, 0x44)
        let roots: [(Double, Double)] = [(112, 134), (120, 116), (128, 102), (138, 88), (150, 76), (166, 69), (184, 66), (202, 69), (216, 76), (228, 87), (238, 102), (245, 122)]
        for (i, (x, y)) in roots.enumerated() {
            let bx = (x + tx) / 2 + (x - tx) * 0.28, by = (y + ty) / 2
            p.line(p.arc(x, y, bx, by - 14, tx, ty), p.hair.dark, i % 3 != 0 ? 1 : 2, 0.65)
            p.line(p.arc(x + 4, y - 3, bx + 4, by - 13, tx, ty), p.hair.light, i % 2 != 0 ? 3 : 1, 0.2)
        }
        for (x, y) in [(103.0, 128.0), (103, 104), (110, 82), (122, 62), (138, 47)] {
            let strand = p.arc(x, y, x + (tx - x) * 0.3, min(y, ty) - 26 + (y - 47) * 0.3, tx, ty)
            p.line(strand, p.hair.dark, 1.2, 0.5)
            p.line(strand, p.hair.light, 5, 0.1)
        }
        p.line("M107 148C122 120 136 92 158 71C176 63 200 64 212 72C234 92 243 116 248 136", p.hair.dark, 5, 0.3)
    }
}

/// Hair cut close to the head.
nonisolated private func tight(_ p: AvatarPen) -> CGPath {
    p.blob([[108, 146], [104, 108], [118, 66], [150, 44], [182, 40], [222, 50], [246, 82], [250, 118], [247, 138], [243, 116], [236, 94], [214, 78], [186, 72], [158, 77], [136, 94], [122, 120], [115, 138], [108, 146]])
}

nonisolated private func tightCap(_ p: AvatarPen) {
    let shape = tight(p)
    p.line(shape, p.hair.dark, 3)
    p.fill(shape, p.hair.base)
    p.within(shape) { sideStrands(p, count: 8, step: 4, left: 140, right: 130, rightX: 247) }
}

nonisolated private func sideStrands(_ p: AvatarPen, count: Int, step: Double, left: Double, right: Double, rightX: Double) {
    for i in 0..<count {
        let n = Double(i)
        let x = 110 + n * 1.6, y = left - n * step, x2 = rightX - n * 1.2, y2 = right - n * step
        p.line(p.arc(x, y, x + 2 + n * 0.3, y - 14, x + 7 + n, y - 26), p.hair.dark, 1.1, 0.5)
        p.line(p.arc(x2, y2, x2 - 1, y2 - 14, x2 - 6, y2 - 26), p.hair.dark, 1.1, 0.5)
    }
}

nonisolated private func quiffFront(_ p: AvatarPen) {
    let cap = SVG.path("M108 142C102 92 118 46 164 34C214 24 250 62 249 128C246 128 243 124 242 116C238 100 234 90 226 82C196 74 160 78 134 90C126 100 124 116 119 126C116 134 113 140 108 142Z")
    p.line(cap, p.hair.dark, 3)
    p.fill(cap, p.hair.base)
    p.within(cap) {
        p.glow(150, 62, 46, p.hair.light, 0x50)
        sideStrands(p, count: 9, step: 3, left: 138, right: 124, rightX: 246)
    }
    // One soft shape, swept back to one side, with fine strands.
    func up(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x + p.late(20) * 2.2 * max(0, (90 - y) / 60), y: y) }
    let points: AvatarPen.Points = [[124, 102], [108, 88], [104, 66], [118, 60], [122, 44], [142, 42], [154, 28], [178, 30], [198, 22], [216, 34], [236, 42], [240, 60], [250, 76], [240, 96], [228, 85], [206, 80], [180, 78], [156, 83], [138, 92], [124, 102]]
    let shape = p.path(through: p.smooth(points.map { up($0[0], $0[1]) }))
    p.line(shape, p.hair.dark, 3.4)
    p.fill(shape, p.hair.base)
    p.within(shape) {
        p.line("M120 102Q180 70 246 96", p.hair.dark, 20, 0.3)
        p.glow(160, 50, 34, p.hair.light, 0x66)
        p.glow(214, 50, 26, p.hair.light, 0x44)
        func strand(_ x: Double, _ y: Double, _ ex: Double, _ ey: Double, _ ink: Ink, _ width: Double, _ alpha: Double) {
            let end = up(ex, ey), path = CGMutablePath()
            path.move(to: CGPoint(x: x, y: y))
            path.addCurve(to: end, control1: CGPoint(x: x + 8, y: y - 24), control2: CGPoint(x: end.x + 20, y: end.y + 6))
            p.line(path, ink, width, alpha)
        }
        for s in [[140, 92, 112, 66], [160, 84, 126, 48], [180, 80, 150, 34], [202, 80, 176, 32], [222, 84, 202, 28], [238, 92, 232, 46]] as AvatarPen.Points {
            strand(s[0], s[1], s[2], s[3], p.hair.dark, 2, 0.75)
        }
        for s in [[133, 94, 108, 76], [150, 87, 122, 60], [170, 81, 142, 44], [191, 79, 166, 34], [212, 81, 192, 30], [230, 87, 220, 40]] as AvatarPen.Points {
            strand(s[0], s[1], s[2], s[3], p.hair.light, 4, 0.16)
            strand(s[0] + 4, s[1], s[2] + 4, s[3], p.hair.dark, 0.9, 0.6)
            strand(s[0] - 3, s[1], s[2] - 2, s[3] + 3, p.hair.light, 1, 0.4)
        }
    }
}
