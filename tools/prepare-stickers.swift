// Copies assets/stickers into the watch app, and cleans the copies.
// The originals are only read, never changed. Run it again when there is new art:
//   swift tools/prepare-stickers.swift
//
// Some frames have scraps of the old white background caught in the hair, which
// show up on our dark screen. A scrap is: pale and grey-ish, small, touching the
// see-through area, and next to dark hair. Those become see-through.

import AppKit

// Not "rest": her grey sleeve and cream pillow look too much like scraps.
let moodsToClean: Set = ["treat", "avoided-it", "funny"]
// Scraps closed in by hair on every side look just like the white of an eye,
// so these were found by looking. Each box surrounds one scrap.
let scrapsFoundByEye: [String: CGRect] = [
    "treat-3": CGRect(x: 37, y: 157, width: 21, height: 10),
    "treat-5": CGRect(x: 54, y: 206, width: 18, height: 18),
    "rest-5": CGRect(x: 224, y: 107, width: 18, height: 29),
    "rest-7": CGRect(x: 225, y: 102, width: 16, height: 26),
    "rest-8": CGRect(x: 208, y: 98, width: 21, height: 34),
    "avoided-it-7": CGRect(x: 225, y: 61, width: 18, height: 32),
]
let source = URL(fileURLWithPath: "assets/stickers")
let output = URL(fileURLWithPath: "TinyUs/TinyUs Watch App/Assets.xcassets/Stickers")
let files = FileManager.default

struct Picture {
    let width: Int, height: Int
    var bytes: [UInt8]   // red, green, blue, alpha for each pixel

    init(_ url: URL) {
        let image = NSBitmapImageRep(data: try! Data(contentsOf: url))!.cgImage!
        width = image.width
        height = image.height
        bytes = [UInt8](repeating: 0, count: width * height * 4)
        Picture.context(&bytes, width, height)
            .draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
    }

    static func context(_ bytes: UnsafeMutableRawPointer, _ w: Int, _ h: Int) -> CGContext {
        CGContext(data: bytes, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                  space: CGColorSpace(name: CGColorSpace.sRGB)!,
                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }

    func alpha(_ p: Int) -> Int { Int(bytes[p * 4 + 3]) }
    func darkest(_ p: Int) -> Int { Int(min(bytes[p * 4], bytes[p * 4 + 1], bytes[p * 4 + 2])) }
    func brightest(_ p: Int) -> Int { Int(max(bytes[p * 4], bytes[p * 4 + 1], bytes[p * 4 + 2])) }
    func isPale(_ p: Int, over level: Int) -> Bool {
        darkest(p) > level && brightest(p) - darkest(p) < 42
    }

    func around(_ p: Int, _ reach: Int) -> [Int] {
        let x = p % width, y = p / width
        var found: [Int] = []
        for ny in max(0, y - reach)...min(height - 1, y + reach) {
            for nx in max(0, x - reach)...min(width - 1, x + reach) where nx != x || ny != y {
                found.append(ny * width + nx)
            }
        }
        return found
    }

    /// Clears the scraps and returns how many pixels changed.
    mutating func clean(_ box: CGRect?, onlyBox: Bool) -> Int {
        var seen = Set<Int>()
        var scraps = Set<Int>()
        for start in 0..<(width * height) where !seen.contains(start) && isPale(start, over: 135) {
            // Collect the whole pale patch this pixel belongs to.
            var patch: Set = [start], queue = [start]
            while let p = queue.popLast() {
                for n in around(p, 1) where !patch.contains(n) && isPale(n, over: 95) {
                    patch.insert(n)
                    queue.append(n)
                }
            }
            seen.formUnion(patch)
            guard patch.count < 260 else { continue }

            if let box, patch.allSatisfy({ box.contains(CGPoint(x: $0 % width, y: $0 / width)) }) {
                scraps.formUnion(patch)
                continue
            }
            if onlyBox { continue }

            var edge = Set<Int>()
            for p in patch { edge.formUnion(around(p, 3)) }
            edge.subtract(patch)
            let clear = edge.filter { alpha($0) < 40 }.count
            let hair = edge.filter { alpha($0) > 200 && brightest($0) < 105 }.count
            if clear > 0 && Double(hair) > Double(edge.count) * 0.3 { scraps.formUnion(patch) }
        }
        for p in scraps { for i in 0..<4 { bytes[p * 4 + i] = 0 } }
        return scraps.count
    }

    mutating func save(_ url: URL) {
        let image = Picture.context(&bytes, width, height).makeImage()!
        try! NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])!.write(to: url)
    }
}

func writeJSON(_ text: String, in folder: URL) {
    try! text.write(to: folder.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
}

try! files.createDirectory(at: output, withIntermediateDirectories: true)
writeJSON("""
{ "info" : { "author" : "xcode", "version" : 1 }, "properties" : { "provides-namespace" : true } }
""", in: output)

let moods = try! files.contentsOfDirectory(at: source, includingPropertiesForKeys: nil)
    .filter(\.hasDirectoryPath).sorted { $0.path < $1.path }
let started = moods.flatMap { mood in
    try! files.contentsOfDirectory(at: mood, includingPropertiesForKeys: nil)
        .filter { $0.pathExtension == "png" }.map { (mood.lastPathComponent, $0) }
}
DispatchQueue.concurrentPerform(iterations: started.count) { i in
    let (mood, file) = started[i]
    let name = file.deletingPathExtension().lastPathComponent
    let folder = output.appendingPathComponent(name + ".imageset")
    let copy = folder.appendingPathComponent(file.lastPathComponent)
    try! files.createDirectory(at: folder, withIntermediateDirectories: true)
    writeJSON("""
    { "images" : [ { "filename" : "\(file.lastPathComponent)", "idiom" : "universal" } ], "info" : { "author" : "xcode", "version" : 1 } }
    """, in: folder)
    var picture = Picture(file)
    let box = scrapsFoundByEye[name], cleanAll = moodsToClean.contains(mood)
    let changed = cleanAll || box != nil ? picture.clean(box, onlyBox: !cleanAll) : 0
    if changed > 0 {
        picture.save(copy)
        print("\(name): cleared \(changed) pixels")
    } else {
        try! (try! Data(contentsOf: file)).write(to: copy)
    }
}
print("\(started.count) pictures ready")

// The widget is a separate small program with its own pictures. It only needs
// the still ones, so it stays light.
let stills = ["did-it-0", "treat-0", "rest-6", "rest-8", "studying-0"]
let widget = URL(fileURLWithPath: "TinyUs/TinyUs Widget/Assets.xcassets")
let widgetStickers = widget.appendingPathComponent("Stickers")
try! files.createDirectory(at: widgetStickers, withIntermediateDirectories: true)
for folder in [output, widgetStickers] {
    writeJSON("""
    { "info" : { "author" : "xcode", "version" : 1 }, "properties" : { "provides-namespace" : true } }
    """, in: folder)
}
writeJSON("""
{ "info" : { "author" : "xcode", "version" : 1 } }
""", in: widget)
for still in stills {
    let copy = widgetStickers.appendingPathComponent(still + ".imageset")
    try? files.removeItem(at: copy)
    try! files.copyItem(at: output.appendingPathComponent(still + ".imageset"), to: copy)
}
print("\(stills.count) still pictures ready for the widget")
