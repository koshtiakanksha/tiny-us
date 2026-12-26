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
            desk(step, nil) { Image(name).resizable().scaledToFit() }
        case .avatar(let look, .walking):
            // Her feet have to stay above the word.
            AvatarView(look: look, pose: .walking)
                .scaleEffect(0.9)
                .offset(y: -9)
        case .avatar(let look, let pose):
            AvatarView(look: look, pose: pose)
                .offset(y: 9)
        case .avatarAtDesk(let look, let step):
            desk(step, look) { AvatarView(look: look, pose: .hanging) }
        }
    }

    private func desk(_ step: Int, _ look: AvatarLook?, her: () -> some View) -> some View {
        let her = her()
        return GeometryReader { space in
            let size = space.size.width
            her
                .frame(width: size * 0.82)
                .position(x: size * 0.5, y: size * 0.44)
            StudyDesk(step: step, look: look)
        }
        // Flatten her and the desk into one picture before it is faded.
        .compositingGroup()
    }
}
