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
    private func colours(wristDown: Bool) throws -> Int {
        let screen = ContentView()
            .environment(\.isLuminanceReduced, wristDown)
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
        #expect(try colours(wristDown: false) > 100, "she should be visible")
        #expect(try colours(wristDown: true) == 1, "only the plain background")
    }
}
