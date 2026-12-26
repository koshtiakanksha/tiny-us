//
//  HowLongView.swift
//  TinyUs Watch App
//
//  Asks how long to breathe. Three big buttons that share the whole screen.
//

import SwiftUI

struct HowLongView: View {
    /// Gives back the minutes, or nil for "never mind".
    let choose: (Int?) -> Void

    var body: some View {
        VStack(spacing: 6) {
            ForEach([1, 3, 5], id: \.self) { count in
                Button { choose(count) } label: {
                    Text(count == 1 ? "1 minute" : "\(count) minutes")
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.softText)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.bubble, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 6)
        .padding(.bottom, 12)
        .ignoresSafeArea(edges: .bottom)
        .overlay(alignment: .topLeading) { back }
    }

    /// In the empty corner next to the clock.
    private var back: some View {
        Button { choose(nil) } label: {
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
    HowLongView { _ in }
        .background(Color.night)
}
