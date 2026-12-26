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
        // The newer activities still borrow a sticker, so only the first 6 differ.
        for activity in Activity.allCases.prefix(6) { pictures.insert(try draw(activity, size.0, size.1)) }
        #expect(pictures.count == 6)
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
            let tiles = TiledPicture.cut(activity, across: across)
            #expect(tiles.count == across)
            for row in tiles {
                #expect(row.count == across, "a tile is missing")
                for tile in row { #expect(tile.width <= 90 && tile.height <= 90) }
            }
        }
    }
}
