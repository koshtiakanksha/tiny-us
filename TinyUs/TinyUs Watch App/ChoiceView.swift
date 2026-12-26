//
//  ChoiceView.swift
//  TinyUs Watch App
//
//  One question, a few big buttons that share the whole screen.
//

import SwiftUI

struct Choice: Identifiable {
    let title: String
    var hint: String?
    let pick: () -> Void
    var id: String { title }
}

struct ChoiceView: View {
    let choices: [Choice]
    let goBack: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            ForEach(choices) { choice in
                Button(action: choice.pick) {
                    VStack(spacing: 1) {
                        Text(choice.title)
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                        if let hint = choice.hint {
                            Text(hint)
                                .font(.system(size: 12, design: .rounded))
                                .opacity(0.75)
                        }
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .foregroundStyle(Color.softText)
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.bubble, in: shape)
                    .contentShape(shape)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(choice.title)
                .accessibilityHint(choice.hint ?? "")
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 6)
        .padding(.bottom, 12)
        .ignoresSafeArea(edges: .bottom)
        .overlay(alignment: .topLeading) { BackButton(action: goBack) }
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: 26) }
}

/// Sits in the empty corner next to the clock.
struct BackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "chevron.left")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.softText)
                .frame(width: 56, height: 40)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Back")
        .offset(x: 6, y: -38)
    }
}

#Preview {
    ChoiceView(choices: Breath.Pattern.allCases.map { Choice(title: $0.name, hint: $0.hint) {} }) {}
        .background(Color.night)
}
