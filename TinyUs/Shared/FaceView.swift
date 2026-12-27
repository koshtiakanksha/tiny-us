//
//  FaceView.swift
//  Shared by the watch app and the watch face widget
//
//  How she looks on the watch face: one still picture. No animation.
//

import SwiftUI
import WidgetKit

struct FaceView: View {
    /// The name the system uses for our widget.
    static let kind = "TinyUsFace"

    let scene: FaceScene
    var isWide = false

    /// True when the wrist is down and the always-on screen is dimmed.
    @Environment(\.isLuminanceReduced) private var isDimmed
    /// Contains .privacy when the watch is hiding private things.
    @Environment(\.redactionReasons) private var redactionReasons

    private var isHidden: Bool { isDimmed || redactionReasons.contains(.privacy) }

    var body: some View {
        if isWide {
            HStack(spacing: 10) {
                bubble
                if !isHidden {
                    Text(scene.activity.word)
                        .font(.system(size: 17, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.softText)
                        .minimumScaleFactor(0.7)
                }
                Spacer(minLength: 0)
            }
        } else {
            GeometryReader { space in
                bubble
                    .overlay(alignment: .bottom) {
                        if !isHidden { word(for: space.size.width) }
                    }
                    .frame(width: space.size.width, height: space.size.height)
            }
        }
    }

    @ViewBuilder private var bubble: some View {
        if isHidden {
            // Wrist down: nobody else should see her, or what she is doing.
            Circle()
                .fill(Color.bubble.opacity(0.5))
                .scaledToFit()
        } else {
            GeometryReader { space in
                TiledPicture(scene: scene, side: min(space.size.width, space.size.height))
                    .frame(width: space.size.width, height: space.size.height)
            }
            .aspectRatio(1, contentMode: .fit)
            .accessibilityElement()
            .accessibilityLabel("Your tiny character, \(scene.activity.word)")
        }
    }

    /// The watch draws the X-Large face small and then enlarges it, so every
    /// size here is a share of her size, never a fixed number.
    private func word(for side: Double) -> some View {
        Text(scene.activity.word)
            .font(.system(size: side * 0.1, weight: .medium, design: .rounded))
            .foregroundStyle(Color.softText)
            .padding(.horizontal, side * 0.06)
            .padding(.vertical, side * 0.015)
            .background(Color.night, in: Capsule())
            .padding(.bottom, side * 0.02)
    }
}

/// Her picture, sharp enough for the biggest watch face.
///
/// The watch shows a blank circle if any one picture in a widget is bigger than
/// about 112 pixels a side on a 42mm watch, and less on smaller ones. X-Large needs
/// about 240 to look sharp. The limit is per picture, so she is cut into a grid
/// of small tiles, with one small whole picture underneath to hide the joins.
struct TiledPicture: View {
    static let largestTile = 90

    let scene: FaceScene
    let side: Double

    @Environment(\.widgetRenderingMode) private var renderingMode

    var body: some View {
        ZStack {
            tiles(across: 1)
            // On faces that tint everything one colour, two layers would add up
            // and look too bright, so there she stays a little softer.
            if renderingMode == .fullColor { tiles(across: 3) }
        }
        .frame(width: side, height: side)
    }

    private func tiles(across count: Int) -> some View {
        let tiles = Self.cut(scene, across: count)
        let size = side / Double(count)
        return VStack(spacing: 0) {
            ForEach(tiles.indices, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(tiles[row].indices, id: \.self) { column in
                        Image(decorative: tiles[row][column], scale: 1)
                            .resizable()
                            // Keeps her features on tinted faces. Without it she
                            // would become a plain disc.
                            .widgetAccentedRenderingMode(.desaturated)
                            .frame(width: size, height: size)
                    }
                }
            }
        }
    }

    /// Draws the same bubble as in the app, once, and cuts it up in rows.
    static func cut(_ scene: FaceScene, across count: Int) -> [[CGImage]] {
        let tile = count == 1 ? largestTile : 80
        let her = chosenCharacter(usesStickers: scene.usesStickers, hasHeadphones: scene.hasHeadphones)
        let still = (scene.moment.map(her.book(for:)) ?? her.book(for: scene.activity)).still
        let sizeInApp = 170.0
        let renderer = ImageRenderer(
            content: BubbleView(page: still, still: still, isPlaying: false)
                .frame(width: sizeInApp, height: sizeInApp)
                .environment(\.staysStill, true)
                .environment(\.wearsHeadphones, scene.hasHeadphones)
        )
        renderer.scale = Double(tile * count) / sizeInApp
        guard let whole = renderer.cgImage else { return [] }
        return (0..<count).map { row in
            (0..<count).compactMap { column in
                whole.cropping(to: CGRect(x: column * tile, y: row * tile, width: tile, height: tile))
            }
        }
    }
}
