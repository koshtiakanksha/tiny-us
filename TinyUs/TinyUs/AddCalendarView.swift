//
//  AddCalendarView.swift
//  TinyUs (iPhone)
//
//  How to bring in another Google or Outlook account. The iPhone signs in, not
//  TinyUs, so TinyUs never sees a password.
//

import SwiftUI

struct AddCalendarView: View {
    @State private var link = ""
    @State private var problem: String?
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
                steps("Google or Outlook", [
                    "Open the iPhone's Settings",
                    "Tap Apps, then Calendar, then Calendar Accounts",
                    "Tap Add Account",
                    "Choose Google, or Outlook.com. For work or school, choose Microsoft Exchange",
                    "Sign in, and leave Calendars on",
                    "Come back here. It's in the list by itself",
                ])
                note("You can add as many accounts as you like. Signing in to the Outlook or Gmail app isn't enough, because those keep their calendar to themselves.")

                VStack(alignment: .leading, spacing: 14) {
                    steps("Does work or school block that? Use a link", [
                        "On a computer, open Outlook in the browser",
                        "Go to Settings, Calendar, Shared calendars",
                        "Under Publish a calendar, choose yours and Can view all details, then Publish",
                        "Copy the ICS link and paste it here",
                        "Tap Add calendar, then Find, then the tick",
                    ])
                    TextField("Paste the ICS link", text: $link)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                        .submitLabel(.done)
                        .onSubmit(addLink)
                        .padding(.horizontal, 16)
                        .frame(minHeight: 52)
                        .background(Color.choice, in: .rect(cornerRadius: 16))
                    if let problem { note(problem) }
                    Button("Add calendar", action: addLink)
                        .buttonStyle(.plain)
                        .padding(.horizontal, 24)
                        .frame(minHeight: 48)
                        .background(Color.chosen, in: .capsule)
                        .disabled(link.isEmpty)
                        .opacity(link.isEmpty ? 0.5 : 1)
                    note("Anyone with this link can see that calendar, so keep it to yourself. Changes can take a few hours to arrive.")
                }
            }
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color.night)
        .navigationTitle("Add a calendar")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func addLink() {
        guard let url = CalendarLink.read(link) else {
            problem = "That isn't a calendar link. It starts with https and usually ends in .ics."
            return
        }
        problem = nil
        // iOS asks before it adds anything.
        openURL(url) { isOpen in
            if isOpen { link = "" } else { problem = "The iPhone couldn't open that link." }
        }
    }

    private func steps(_ title: String, _ steps: [String]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(Color.quietText)
                .accessibilityAddTraits(.isHeader)
            ForEach(steps.indices, id: \.self) { i in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("\(i + 1)").foregroundStyle(Color.quietText)
                    Text(steps[i])
                }
            }
        }
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(.system(.footnote, design: .rounded))
            .foregroundStyle(Color.quietText)
    }
}

#Preview {
    NavigationStack { AddCalendarView() }
}
