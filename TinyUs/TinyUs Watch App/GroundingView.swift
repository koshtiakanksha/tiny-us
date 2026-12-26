//
//  GroundingView.swift
//  TinyUs Watch App
//
//  Tap anywhere when you are ready for the next one.
//

import SwiftUI
import WatchKit

struct GroundingView: View {
    @Binding var grounding: Grounding
    let page: Page
    /// False when the wrist is down.
    let isAwake: Bool
    let leave: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            // Wrist down: nobody else should see any of this.
            if isAwake {
                ZStack {
                    Color.night
                    EdgeFill(share: 1)
                        .stroke(Color.softText.opacity(0.12), lineWidth: 5)
                    EdgeFill(share: grounding.progress)
                        .stroke(Color.softText.opacity(0.7), style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .opacity(grounding.done == 0 || grounding.isFinished ? 0 : 1)
                }
                .ignoresSafeArea()
                BubbleView(page: page, still: page, isPlaying: false)
                    .padding(.horizontal, 14)
                    // Two lines of words sit below, so her face stays clear.
                    .padding(.bottom, 46)
                    .ignoresSafeArea(edges: .bottom)
                words
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: next)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(grounding.words.replacingOccurrences(of: "\n", with: " "))
        .accessibilityHint(grounding.isFinished ? "Goes back." : "Tap when you're ready.")
        .overlay(alignment: .topLeading) {
            if isAwake, !grounding.isFinished { BackButton(action: leave) }
        }
        .task(id: isAwake && grounding.isFinished) {
            // The last line stays until it has been seen, then leaves by itself.
            guard isAwake, grounding.isFinished else { return }
            guard (try? await Task.sleep(for: .seconds(8))) != nil else { return }
            leave()
        }
    }

    private var words: some View {
        VStack(spacing: 1) {
            Text(grounding.words)
                .font(.system(size: 16, weight: .medium, design: .rounded))
            if grounding.done == 0 {
                Text("tap when you're ready")
                    .font(.system(size: 12, design: .rounded))
                    .opacity(0.75)
            }
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(Color.softText)
        .padding(.horizontal, 14)
        .padding(.vertical, 3)
        .background(Color.night.opacity(0.9), in: RoundedRectangle(cornerRadius: 16))
        .id(grounding.done)
        .transition(.opacity)
        .frame(maxHeight: .infinity, alignment: .bottom)
        .padding(.bottom, 12)
        .ignoresSafeArea(edges: .bottom)
    }

    private func next() {
        guard !grounding.isFinished else { return leave() }
        WKInterfaceDevice.current().play(.click)
        withAnimation(.easeInOut(duration: reduceMotion ? 0.3 : 0.8)) { grounding.next() }
    }
}

/// Part of the way around the screen, starting like the breathing line does.
/// "animatableData" lets SwiftUI draw every step in between.
struct EdgeFill: Shape {
    var share: Double
    var animatableData: Double {
        get { share }
        set { share = newValue }
    }

    func path(in rect: CGRect) -> Path {
        EdgePath(size: rect.size, inset: 5).lap.trimmedPath(from: 0, to: min(max(share, 0), 1))
    }
}
