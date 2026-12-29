//
//  MissingCalendarView.swift
//  TinyUs (iPhone)
//
//  A calendar doesn't show up. Two checks, each with a button that goes there.
//

import SwiftUI

struct MissingCalendarView: View {
    private let keeper = DayKeeper.shared
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                check("1. Is it in the iPhone's Calendar app?",
                      "TinyUs sees what that app sees. If your events are there, come back and pull down in the list.") {
                    Button("Open Calendar") { openURL(URL(string: "calshow://")!) }
                }
                check("2. Not there? Look at your accounts",
                      "TinyUs can open Settings, but the last few taps are yours:",
                      steps: [
                          "Are you on the TinyUs page? Tap the back arrow first",
                          "Tap Apps if you see it (at the bottom), then Calendar",
                          "Tap Calendar Accounts",
                          "Is your account there? Tap it, and turn Calendars on",
                          "Is it missing? Tap Add Account",
                      ]) {
                    OpenSettingsButton()
                }
                VStack(alignment: .leading, spacing: 10) {
                    Text("What TinyUs sees now").foregroundStyle(Color.quietText)
                    if keeper.accounts.isEmpty { Text("No accounts yet") }
                    ForEach(keeper.accounts) { account in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(account.name)
                            Text(account.isOn ? account.summary : "Switched off")
                                .font(.system(.footnote, design: .rounded))
                                .foregroundStyle(Color.quietText)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
        }
        .refreshable { keeper.fetch() }
        .background(Color.night)
        .navigationTitle("Something missing?")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func check(_ title: String, _ text: String, steps: [String] = [], @ViewBuilder button: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).accessibilityAddTraits(.isHeader)
            Text(text)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(Color.quietText)
            StepList(steps: steps)
            button().buttonStyle(QuietButton())
        }
    }
}

/// Apple lets an app open only its own page in Settings. Sometimes iOS shows the
/// main page instead, so the steps next to this button have to fit both.
struct OpenSettingsButton: View {
    @Environment(\.openURL) private var openURL
    var body: some View {
        Button("Open Settings") { openURL(URL(string: UIApplication.openSettingsURLString)!) }
    }
}

struct QuietButton: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 24)
            .frame(minHeight: 48)
            .background(Color.chosen, in: .capsule)
            .opacity(configuration.isPressed ? 0.7 : isEnabled ? 1 : 0.5)
    }
}

struct StepList: View {
    let steps: [String]
    var body: some View {
        ForEach(steps.indices, id: \.self) { i in
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text("\(i + 1)").foregroundStyle(Color.quietText)
                Text(steps[i])
            }
        }
    }
}

#Preview {
    NavigationStack { MissingCalendarView() }
}
