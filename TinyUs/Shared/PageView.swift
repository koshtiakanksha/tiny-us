//
//  PageView.swift
//  Shared by the watch app and the watch face widget
//
//  Draws one page of the flip book.
//

import SwiftUI

struct PageView: View {
    let page: Page

    var body: some View {
        switch page {
        case .sticker(let name):
            Image(name)
                .resizable()
                .scaledToFit()
                // The drawings end in a flat line. Moving her down lets the
                // bubble's curve hide it.
                .offset(y: 9)
        case .stickerAtDesk(let name, let step):
            desk(step) { Image(name).resizable().scaledToFit() }
        case .avatar(let look):
            AvatarView(look: look)
                .offset(y: 9)
        case .avatarAtDesk(let look, let step):
            desk(step) { AvatarView(look: look) }
        }
    }

    private func desk(_ step: Int, her: () -> some View) -> some View {
        let her = her()
        return GeometryReader { space in
            let size = space.size.width
            her
                .frame(width: size * 0.82)
                .position(x: size * 0.5, y: size * 0.44)
            StudyDesk(step: step)
        }
        // Flatten her and the desk into one picture before it is faded.
        .compositingGroup()
    }
}
