//
//  FaceTests.swift
//  TinyUs Watch AppTests
//
//  Draws the watch face picture at the sizes the 42mm watch uses.
//

import SwiftUI
import Testing
@testable import TinyUs_Watch_App

struct FaceTests {
    private func draw(_ activity: Activity, _ width: Double, _ height: Double, dimmed: Bool = false) throws -> Data {
        let view = FaceView(activity: activity, isWide: width > height)
            .environment(\.isLuminanceReduced, dimmed)
            .frame(width: width, height: height)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        let data = try #require(renderer.uiImage?.pngData())
        // Saved so a person can look at them too.
        let name = "face-\(activity)-\(Int(width))\(dimmed ? "-dimmed" : "").png"
        try data.write(to: URL.documentsDirectory.appending(path: name))
        return data
    }

    @Test(arguments: [(120.0, 120.0), (47.0, 47.0), (162.0, 69.0)])
    func everyActivityLooksRight(size: (Double, Double)) throws {
        var pictures = Set<Data>()
        for activity in Activity.allCases { pictures.insert(try draw(activity, size.0, size.1)) }
        #expect(pictures.count == Activity.allCases.count)
    }

    @Test func wristDownGivesNothingAway() throws {
        var pictures = Set<Data>()
        for activity in Activity.allCases { pictures.insert(try draw(activity, 120, 120, dimmed: true)) }
        #expect(pictures.count == 1, "the picture must be the same whatever she is doing")
    }

    /// One picture over the watch's limit and the face shows a blank circle. The
    /// limit is 112.8 pixels a side on a 42mm screen, and less on a 40mm one.
    @Test(arguments: [1, 3])
    func everyTileIsSmallEnoughForTheWatchFace(across: Int) {
        for activity in Activity.allCases {
            let tiles = TiledPicture.cut(activity, usesStickers: false, across: across)
            #expect(tiles.count == across)
            for row in tiles {
                #expect(row.count == across, "a tile is missing")
                for tile in row { #expect(tile.width <= 90 && tile.height <= 90) }
            }
        }
    }

    /// The watch face has its own small set of stickers. One that is missing
    /// there shows an empty bubble, and only on a real watch face.
    @Test func theWatchFaceHasEveryStickerItNeeds() {
        let project = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for activity in Activity.allCases {
            let name: String
            switch StickerCharacter().book(for: activity).still {
            case .sticker(let picture), .stickerAtDesk(let picture, _): name = picture
            case .avatar, .avatarAtDesk: continue
            }
            let file = project.appending(path: "TinyUs Widget/Assets.xcassets/\(name).imageset")
            #expect(FileManager.default.fileExists(atPath: file.path), "\(activity) has no picture on the watch face")
        }
    }
}
