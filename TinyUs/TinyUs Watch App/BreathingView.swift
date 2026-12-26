//
//  BreathingView.swift
//  TinyUs Watch App
//
//  She breathes with you. Tap anywhere to stop.
//

import SwiftUI

struct BreathingView: View {
    let breathing: Breathing
    let page: Page
    /// False when the wrist is down.
    let isAwake: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isLuminanceReduced) private var isDimmed

    /// Her size with empty lungs. Full lungs are 1.
    private let smallest = 0.7

    var body: some View {
        ZStack {
            TimelineView(.animation) { time in
                EdgeLine(moment: moment(at: time.date), isDimmed: isDimmed || !isAwake, isStill: reduceMotion)
            }
            .opacity(isRunning ? 1 : 0)
            .ignoresSafeArea()

            // Wrist down: only the dim line stays. No her, and no words.
            if isAwake {
                TimelineView(.animation(paused: !isRunning || reduceMotion)) { time in
                    BubbleView(page: page, still: page, isPlaying: false)
                        .scaleEffect(size(at: time.date))
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 14)
                .ignoresSafeArea(edges: .bottom)
                words
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { withAnimation(.easeInOut(duration: 0.5)) { breathing.stop() } }
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(text)
        .accessibilityHint(isRunning ? "Stops breathing." : "Goes back.")
        .animation(.easeInOut(duration: 0.8), value: isRunning)
        .task(id: isAwake) {
            // The kind line waits until it has been seen, then leaves by itself.
            guard isAwake, !isRunning else { return }
            await leaveLater()
        }
        .task(id: isRunning) {
            guard isAwake, !isRunning else { return }
            await leaveLater()
        }
    }

    private var words: some View {
        Text(text)
            .font(.system(size: isRunning ? 14 : 15, weight: .medium, design: .rounded))
            .multilineTextAlignment(.center)
            .foregroundStyle(Color.softText)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .background(Color.night.opacity(0.9), in: RoundedRectangle(cornerRadius: 14))
            .id(text)
            .transition(.opacity)
            .animation(.easeInOut(duration: 0.4), value: text)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, 15)
            .ignoresSafeArea(edges: .bottom)
    }

    private var isRunning: Bool {
        if case .running = breathing.phase { true } else { false }
    }

    private var text: String {
        switch breathing.phase {
        case .idle: ""
        case .running: breathing.side?.words ?? "Dizzy? Stop and\nbreathe normally."
        case .finished(let kindLine): kindLine
        }
    }

    private func moment(at date: Date) -> Breath.Moment? {
        guard case .running(let breath, let began) = breathing.phase else { return nil }
        return breath.moment(at: date.timeIntervalSince(began))
    }

    private func size(at date: Date) -> Double {
        guard !reduceMotion, case .running(let breath, let began) = breathing.phase else { return 1 }
        let seconds = date.timeIntervalSince(began)
        if let moment = breath.moment(at: seconds) {
            return smallest + (1 - smallest) * moment.fullness
        }
        // Getting ready: she lets her breath out first.
        let ready = breath.readyTime * breath.pace
        guard seconds < ready else { return smallest }
        let settling = Breath.Moment(pattern: breath.pattern, side: .breatheOut, progress: max(seconds, 0) / ready)
        return smallest + (1 - smallest) * settling.fullness
    }

    private func leaveLater() async {
        guard (try? await Task.sleep(for: .seconds(8))) != nil else { return }
        guard case .finished = breathing.phase else { return }
        withAnimation(.easeInOut(duration: 0.5)) { breathing.stop() }
    }
}
