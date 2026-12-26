//
//  ContentView.swift
//  TinyUs (iPhone)
//
//  For now: scrolling together. The avatar maker comes here later.
//

import SwiftUI

struct ContentView: View {
    private let link = WatchLink.shared

    private let steps = [
        "Open Shortcuts, tap Automation, then +",
        "Choose App, and pick Instagram and YouTube",
        "Tick Is Opened only, and Run Immediately",
        "Choose the TinyUs action Start Scrolling",
        "Do it once more with Is Closed only, and Stop Scrolling",
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                AvatarView(look: .female, pose: link.isScrolling ? .scrolling : .hanging)
                    .frame(width: 220)
                    .background(Color(hex: 0x2c2c43))
                    .clipShape(.circle)
                    .accessibilityHidden(true)

                Text(link.state == .noWatchApp
                     ? "TinyUs isn't on your watch yet."
                     : "When you scroll, your tiny character scrolls too.")
                    .multilineTextAlignment(.center)

                Button(link.isScrolling ? "Put the phone down" : "Try it") {
                    Task { link.isScrolling ? await link.putDown() : await link.pickUp() }
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color(hex: 0x483f44), in: .capsule)

                VStack(alignment: .leading, spacing: 14) {
                    Text("Set it up once").foregroundStyle(Color(hex: 0x9a8f8c))
                    ForEach(steps.indices, id: \.self) { i in
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text("\(i + 1)").foregroundStyle(Color(hex: 0x9a8f8c))
                            Text(steps[i])
                        }
                    }
                    Link("Open Shortcuts", destination: URL(string: "shortcuts://")!)
                        .foregroundStyle(Color(hex: 0xb7a8c9))
                        .padding(.top, 4)
                }
                .frame(maxWidth: 420, alignment: .leading)
            }
            .foregroundStyle(Color(hex: 0xdccfc6))
            .padding(28)
            .frame(maxWidth: .infinity)
        }
        .background(Color(hex: 0x1d191b))
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
