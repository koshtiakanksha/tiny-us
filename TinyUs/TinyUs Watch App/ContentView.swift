//
//  ContentView.swift
//  TinyUs Watch App
//
//  Created by akoshti on 12/25/26.
//

import SwiftUI

struct ContentView: View {
    @State private var player = Player()

    var body: some View {
        ZStack {
            Color.night
                .ignoresSafeArea()
            BubbleView(
                restingPicture: Player.restingPicture,
                moodPicture: player.moodPicture,
                isResting: player.mood == nil
            )
                .padding(4)
                .ignoresSafeArea(edges: .bottom)
                .onTapGesture { player.playNextMood() }
                .accessibilityAddTraits(.isButton)
                .accessibilityValue(player.mood?.rawValue ?? "resting")
        }
        .onAppear { player.play(.didIt) }
    }
}

#Preview {
    ContentView()
}
