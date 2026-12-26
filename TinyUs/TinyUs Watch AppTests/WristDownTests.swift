//
//  WristDownTests.swift
//  TinyUs Watch AppTests
//
//  Draws the real screen as if the wrist were down, and looks at every pixel.
//

import SwiftUI
import Testing
@testable import TinyUs_Watch_App

struct WristDownTests {
    /// How many different colours the screen contains.
    private func colours(dimmed: Bool, phase: ScenePhase) throws -> Int {
        let screen = ContentView()
            .environment(\.isLuminanceReduced, dimmed)
            .environment(\.scenePhase, phase)
            .frame(width: 187, height: 223)
        let image = try #require(ImageRenderer(content: screen).cgImage)
        var pixels = [UInt32](repeating: 0, count: image.width * image.height)
        let context = try #require(CGContext(
            data: &pixels, width: image.width, height: image.height, bitsPerComponent: 8,
            bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return Set(pixels).count
    }

    @Test func nothingShowsWhenTheWristIsDown() throws {
        #expect(try colours(dimmed: false, phase: .active) > 100, "she should be visible")
        // Either sign that the wrist is down must be enough by itself.
        #expect(try colours(dimmed: true, phase: .active) == 1)
        #expect(try colours(dimmed: false, phase: .inactive) == 1)
        #expect(try colours(dimmed: true, phase: .inactive) == 1)
    }
}
