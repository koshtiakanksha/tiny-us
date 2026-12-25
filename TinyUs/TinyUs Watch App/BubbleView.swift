//
//  BubbleView.swift
//  TinyUs Watch App
//
//  A soft round bubble with a picture of the character inside.
//

import SwiftUI

struct BubbleView: View {
    /// The picture's name in Assets, such as "Stickers/did-it-0".
    let picture: String

    var body: some View {
        Circle()
            .fill(Color.bubble)
            .overlay {
                Image(picture)
                    .resizable()
                    .scaledToFit()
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
}

#Preview {
    BubbleView(picture: "Stickers/did-it-0")
}
