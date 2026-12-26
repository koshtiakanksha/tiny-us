//
//  BubbleView.swift
//  Shared by the watch app and the watch face widget
//
//  A soft round bubble with the character inside.
//

import SwiftUI

struct BubbleView: View {
    let page: Page
    let still: Page
    let isPlaying: Bool

    var body: some View {
        Circle()
            .fill(Color.bubble)
            .overlay {
                // Only one of these shows, except while one fades into the other.
                // "plusLighter" adds them up, so she never looks see-through.
                ZStack {
                    PageView(page: still)
                        .opacity(isPlaying ? 0 : 1)
                        .blendMode(.plusLighter)
                    PageView(page: page)
                        .opacity(isPlaying ? 1 : 0)
                        .blendMode(.plusLighter)
                }
                .compositingGroup()
            }
            .mask {
                // Round at the bottom, open at the top, so stars and sparkles
                // can float a little outside the bubble.
                ZStack {
                    Circle()
                    VStack(spacing: 0) {
                        Rectangle()
                        Color.clear
                    }
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Your tiny character")
    }
}

#Preview {
    BubbleView(page: .sticker(""), still: .sticker("Stickers/did-it-0"), isPlaying: false)
}
