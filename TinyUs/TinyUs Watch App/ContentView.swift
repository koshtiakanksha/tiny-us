//
//  ContentView.swift
//  TinyUs Watch App
//
//  The whole app: her, and one small word. Tap for a mood. Turn the crown, or
//  swipe up and down, for an activity. "Breathing" can also start a session.
//

import SwiftUI
import WidgetKit

struct ContentView: View {
    /// True when the wrist is down and the always-on screen is dimmed.
    @Environment(\.isLuminanceReduced) private var isDimmed
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    @State private var player: Player
    @State private var crown: Double
    @State private var showsHint: Bool
    @State private var breathing = Breathing()

    private static let hintKey = "hasSeenCrownHint"

    init() {
        let store = ActivityStore {
            // She picked something new, so the watch face needs a new picture.
            WidgetCenter.shared.reloadTimelines(ofKind: FaceView.kind)
        }
        let player = Player(store: store)
        _player = State(initialValue: player)
        _crown = State(initialValue: Double(Activity.allCases.firstIndex(of: player.activity)!))
        _showsHint = State(initialValue: !UserDefaults.standard.bool(forKey: Self.hintKey))
    }

    /// Wrist up and looking at the app. When the wrist drops, the app becomes
    /// inactive and the screen dims. Either sign is enough to hide her.
    private var isAwake: Bool { scenePhase == .active && !isDimmed }

    var body: some View {
        ZStack {
            Color.night
                .ignoresSafeArea()
            if breathing.phase == .idle {
                home
            } else {
                BreathingView(breathing: breathing, page: player.stillPage, isAwake: isAwake)
            }
        }
        .onChange(of: reduceMotion, initial: true) {
            player.reduceMotion = reduceMotion
        }
        .onChange(of: isAwake, initial: true) {
            if isAwake, breathing.phase == .idle { player.playActivity() } else { player.stop() }
        }
        .onChange(of: scenePhase) {
            switch scenePhase {
            case .background: breathing.left()
            case .active: breathing.cameBack()
            default: break
            }
        }
        .task(id: isAwake) {
            // The hint leaves by itself, once it has really been on screen.
            guard isAwake, showsHint else { return }
            guard (try? await Task.sleep(for: .seconds(6))) != nil else { return }
            hideHint()
        }
    }

    private var home: some View {
        ZStack {
            // Fills the whole screen, so she can use all of it too.
            Color.night
                .ignoresSafeArea()
            // Wrist down: nobody else should see her, or what she is doing.
            if isAwake {
                bubble
                    .overlay(alignment: .bottom) { word }
                    .padding(4)
                    .ignoresSafeArea(edges: .bottom)
            }
        }
        .focusable()
        .digitalCrownRotation(
            $crown,
            from: 0,
            through: Double(Activity.allCases.count - 1),
            by: 1,
            sensitivity: .low,
            isContinuous: false,
            isHapticFeedbackEnabled: true
        )
        .digitalCrownAccessory(.hidden)
        .onChange(of: crown) {
            let new = Activity.allCases[Int(crown.rounded())]
            guard new != player.activity else { return }
            player.turn(to: new)
            hideHint()
        }
    }

    private var bubble: some View {
        BubbleView(page: player.page, still: player.stillPage, isPlaying: player.isPlaying)
            .onTapGesture { player.playNextMood() }
            .gesture(
                DragGesture(minimumDistance: 15).onEnded { swipe in
                    let move = swipe.translation
                    // Only clear up or down swipes count.
                    guard abs(move.height) > abs(move.width) else { return }
                    step(by: move.height < 0 ? 1 : -1)
                }
            )
            .accessibilityAddTraits(.isButton)
            .accessibilityValue(player.mood?.rawValue ?? player.activity.rawValue)
            .accessibilityHint("Shows a mood.")
            .accessibilityAction(named: "Next activity") { step(by: 1) }
            .accessibilityAction(named: "Previous activity") { step(by: -1) }
    }

    @ViewBuilder private var word: some View {
        if player.activity == .breathing, !showsHint {
            minutes
        } else {
            Text(showsHint ? "Turn the crown" : player.activity.rawValue)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(Color.softText)
                .padding(.horizontal, 10)
                .padding(.vertical, 3)
                .background(Color.night, in: Capsule())
                .allowsHitTesting(false)
        }
    }

    /// "breathe 1m 3m 5m". One tap on a number starts breathing together.
    private var minutes: some View {
        HStack(spacing: 0) {
            Text("breathe")
                .padding(.trailing, 3)
            ForEach([1, 3, 5], id: \.self) { count in
                Button {
                    player.stop()
                    withAnimation(.easeInOut(duration: 0.5)) { breathing.start(BoxBreath(minutes: count)) }
                } label: {
                    Text("\(count)m")
                        .frame(width: 26, height: 26)
                        .background(Color.bubble, in: Circle())
                        // Easier to hit than it looks.
                        .frame(width: 30, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(count == 1 ? "Breathe for 1 minute" : "Breathe for \(count) minutes")
            }
        }
        .font(.system(size: 13, weight: .medium, design: .rounded))
        .foregroundStyle(Color.softText)
        .fixedSize()
        .padding(.leading, 10)
        .padding(.trailing, 2)
        .background { Capsule().fill(Color.night).frame(height: 30) }
        .padding(.bottom, 2)
    }

    /// A swipe moves the crown's own value, so the two always agree.
    private func step(by amount: Double) {
        crown = min(max(crown.rounded() + amount, 0), Double(Activity.allCases.count - 1))
    }

    private func hideHint() {
        guard showsHint else { return }
        withAnimation(.easeInOut(duration: 0.4)) { showsHint = false }
        UserDefaults.standard.set(true, forKey: Self.hintKey)
    }
}

#Preview("Wrist up") {
    ContentView()
}

#Preview("Wrist down") {
    ContentView()
        .environment(\.isLuminanceReduced, true)
        .environment(\.scenePhase, .inactive)
}
