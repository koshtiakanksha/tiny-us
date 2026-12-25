//
//  BubbleView.swift
//  TinyUs Watch App
//
//  A soft round bubble with a picture of the character inside.
//

import SwiftUI

struct BubbleView: View {
    /// Names of pictures in Assets, such as "Stickers/did-it-0".
    let restingPicture: String
    let moodPicture: String
    let isResting: Bool

    var body: some View {
        Circle()
            .fill(Color.bubble)
            .overlay {
                // Only one of these shows, except while one fades into the other.
                // "plusLighter" adds them up, so she never looks see-through.
                ZStack {
                    layer(restingPicture, opacity: isResting ? 1 : 0)
                    layer(moodPicture, opacity: isResting ? 0 : 1)
                }
                .compositingGroup()
                    // The drawings end in a flat line. Moving her down lets the
                    // bubble's curve hide it.
                    .offset(y: 9)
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

    private func layer(_ picture: String, opacity: Double) -> some View {
        Image(picture)
            .resizable()
            .scaledToFit()
            .opacity(opacity)
            .blendMode(.plusLighter)
    }
}

#Preview {
    BubbleView(restingPicture: "Stickers/did-it-0", moodPicture: "Stickers/funny-3", isResting: true)
}
