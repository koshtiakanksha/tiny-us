//
//  ContentView.swift
//  TinyUs Watch App
//
//  The whole app: her, and one small word. Tap for a mood, turn the crown for
//  an activity.
//

import SwiftUI

struct ContentView: View {
    @State private var player: Player
    @State private var crown: Double

    init() {
        let player = Player()
        _player = State(initialValue: player)
        _crown = State(initialValue: Double(Activity.allCases.firstIndex(of: player.activity)!))
    }

    var body: some View {
        ZStack {
            Color.night
                .ignoresSafeArea()
            BubbleView(page: player.page, still: player.stillPage, isPlaying: player.isPlaying)
                .overlay(alignment: .bottom) { word }
                .padding(4)
                .ignoresSafeArea(edges: .bottom)
                .onTapGesture { player.playNextMood() }
                .accessibilityAddTraits(.isButton)
                .accessibilityValue(player.mood?.rawValue ?? player.activity.rawValue)
                .accessibilityHint("Tap for a mood. Turn the crown to change what she is doing.")
        }
        .focusable()
        .digitalCrownRotation(
            $crown,
            from: 0,
            through: Double(Activity.allCases.count - 1),
            by: 1,
            sensitivity: .low,
            isContinuous: false,
            isHapticFeedbackEnabled: true
        )
        .digitalCrownAccessory(.hidden)
        .onChange(of: crown) {
            player.turn(to: Activity.allCases[Int(crown.rounded())])
        }
        .onAppear { player.playActivity() }
    }

    private var word: some View {
        Text(player.activity.rawValue)
            .font(.system(size: 13, weight: .medium, design: .rounded))
            .foregroundStyle(Color.softText)
            .padding(.horizontal, 10)
            .padding(.vertical, 3)
            .background(Color.night, in: Capsule())
            .accessibilityHidden(true)
    }
}

#Preview {
    ContentView()
}
