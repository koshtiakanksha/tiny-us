//
//  SleepView.swift
//  TinyUs Watch App
//
//  A very dark screen for the night. After a few seconds it fades to almost
//  black. A tap brings it back.
//

import SwiftUI

struct SleepView: View {
    let page: Page
    let thoughts: NightThoughts
    /// False when the wrist is down.
    let isAwake: Bool
    let leave: () -> Void

    @State private var isFaded = false
    @State private var hasKept = false
    /// Goes up with every touch, to start the fading again.
    @State private var touches = 0

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
                .onTapGesture(perform: wake)
            BubbleView(page: page, still: page, isPlaying: false)
                .padding(.horizontal, 14)
                .padding(.bottom, 50)
                .ignoresSafeArea(edges: .bottom)
                .opacity(isFaded ? 0.07 : 0.4)
                .allowsHitTesting(false)
            Group {
                if hasKept { kept } else { keepButton }
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, 8)
            .ignoresSafeArea(edges: .bottom)
            .opacity(isFaded ? 0.12 : 0.6)
        }
        .overlay {
            if isFaded {
                // In the dark, the first touch only brings the light back. So
                // nothing opens by accident while you sleep.
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture(perform: wake)
                    .ignoresSafeArea()
                    .accessibilityHidden(true)
            }
        }
        // Hidden with opacity, not removed: the page where you speak or type
        // belongs to the button, so the button has to stay.
        .opacity(isAwake ? 1 : 0)
        .background(Color.black.ignoresSafeArea())
        // Last, and outside the opacity above. Inside it, the arrow was drawn
        // but could not be touched, because it sits above the safe area.
        .overlay(alignment: .topLeading) {
            if isAwake, !isFaded {
                BackButton(action: leave)
                    .opacity(0.8)
            }
        }
        .task(id: "\(touches) \(isAwake)") {
            guard isAwake else { return }
            guard (try? await Task.sleep(for: .seconds(8))) != nil else { return }
            withAnimation(.easeInOut(duration: 2.5)) { isFaded = true }
        }
        .task(id: hasKept) {
            // Then the button comes back, in case there is another one.
            guard hasKept, (try? await Task.sleep(for: .seconds(3))) != nil else { return }
            withAnimation(.easeInOut(duration: 0.5)) { hasKept = false }
        }
        .onChange(of: isAwake) { if isAwake { wake() } }
    }

    /// Opens the watch's own page for speaking or typing.
    private var keepButton: some View {
        TextFieldLink(prompt: Text("What's on your mind?")) {
            Text("save a thought")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(Color.softText)
                .frame(width: 144, height: 38)
                .background(Color.bubble.opacity(0.8), in: Capsule())
                .frame(width: 160, height: 50)
                .contentShape(Rectangle())
        } onSubmit: { text in
            wake()
            guard thoughts.keep(text) else { return }
            withAnimation(.easeInOut(duration: 0.5)) { hasKept = true }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Save a thought")
    }

    private var kept: some View {
        Text("Got it. It's safe\ntill morning.")
            .font(.system(size: 16, weight: .medium, design: .rounded))
            .multilineTextAlignment(.center)
            .foregroundStyle(Color.softText)
            .padding(.bottom, 4)
    }

    private func wake() {
        touches += 1
        withAnimation(.easeInOut(duration: 0.4)) { isFaded = false }
    }
}
