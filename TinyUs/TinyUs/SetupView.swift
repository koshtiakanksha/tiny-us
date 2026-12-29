//
//  SetupView.swift
//  TinyUs (iPhone)
//
//  Scrolling and headphones: try them, and how to set up Shortcuts.
//

import SwiftUI

struct SetupView: View {
    let look: AvatarLook
    @Environment(\.dismiss) private var dismiss
    private let link = WatchLink.shared

    private struct Setup: Identifiable {
        let id: String
        let steps: [String]
    }

    private let setups = [
        Setup(id: "Scrolling, set up once", steps: [
            "Open Shortcuts, tap Automation, then +",
            "Tap the trigger called App, and choose Instagram and YouTube",
            "Tick Is Opened only, and Run Immediately",
            "Choose the TinyUs action Start Scrolling",
            "Do it once more with Is Closed only, and Stop Scrolling",
        ]),
        Setup(id: "Headphones, set up once", steps: [
            "In Automation, tap +, then Bluetooth",
            "Choose your headphones, Is Connected only, and Run Immediately",
            "Choose the TinyUs action Headphones On",
            "Do it once more with Is Disconnected only, and Headphones Off",
        ]),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                // Looks again every minute, so scrolling also ends here by itself.
                TimelineView(.everyMinute) { _ in page(isScrolling: link.news.isScrolling(at: .now)) }
            }
            .background(Color.night)
            .navigationTitle("Scrolling and headphones")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .tint(Color.softText)
        .preferredColorScheme(.dark)
    }

    private func page(isScrolling: Bool) -> some View {
        VStack(spacing: 28) {
            AvatarView(look: look, pose: isScrolling ? .scrolling : .hanging)
                .environment(\.wearsHeadphones, link.news.hasHeadphones)
                .frame(width: 200)
                .inBubble()
                .accessibilityHidden(true)

            Text(link.state == .noWatchApp
                 ? "TinyUs isn't on your watch yet."
                 : "Your tiny character scrolls and listens when you do.")
                .multilineTextAlignment(.center)

            VStack(spacing: 12) {
                button(isScrolling ? "Put the phone down" : "Try scrolling") {
                    if isScrolling { await link.putDown() } else { await link.pickUp() }
                }
                button(link.news.hasHeadphones ? "Take headphones off" : "Try headphones") {
                    await link.wear(headphones: !link.news.hasHeadphones)
                }
            }

            ForEach(setups) { setup in
                VStack(alignment: .leading, spacing: 14) {
                    Text(setup.id).foregroundStyle(Color.quietText)
                    ForEach(setup.steps.indices, id: \.self) { i in
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text("\(i + 1)").foregroundStyle(Color.quietText)
                            Text(setup.steps[i])
                        }
                    }
                }
                .frame(maxWidth: 420, alignment: .leading)
            }

            Link("Open Shortcuts", destination: URL(string: "shortcuts://")!)
                .foregroundStyle(Color(hex: 0xb7a8c9))
        }
        .foregroundStyle(Color.words)
        .padding(28)
        .frame(maxWidth: .infinity)
    }

    private func button(_ title: String, action: @escaping () async -> Void) -> some View {
        Button(title) { Task { await action() } }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(Color.chosen, in: .capsule)
    }
}

#Preview {
    SetupView(look: .female)
}
