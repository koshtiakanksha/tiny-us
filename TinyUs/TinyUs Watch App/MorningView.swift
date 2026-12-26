//
//  MorningView.swift
//  TinyUs Watch App
//
//  "You wanted to remember": one thought from the night at a time.
//

import SwiftUI

struct MorningView: View {
    let thought: NightThought
    let gotIt: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            // Long thoughts scroll with the crown.
            ScrollView {
                VStack(spacing: 4) {
                    Text("You wanted to remember")
                        .font(.system(size: 13, design: .rounded))
                        .opacity(0.75)
                    Text(thought.text)
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 14)
                .padding(.top, 8)
            }
            Button(action: gotIt) {
                Text("Got it")
                    .font(.system(size: 17, weight: .medium, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .background(Color.bubble, in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
        .foregroundStyle(Color.softText)
        .ignoresSafeArea(edges: .bottom)
    }
}

#Preview {
    MorningView(thought: NightThought(text: "Call the dentist", readyAt: .now)) {}
        .background(Color.night)
}
