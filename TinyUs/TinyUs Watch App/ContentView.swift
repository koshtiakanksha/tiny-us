//
//  ContentView.swift
//  TinyUs Watch App
//
//  The whole app: her, and one small word. Tap for a mood. She follows your day
//  by herself. Turn the crown, or swipe, one step up to study together and one
//  step down to breathe together. Around bedtime there is a button for the night.
//  Touch and hold her to switch between the stickers and the avatar.
//

import SwiftUI
import WatchKit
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
    /// The question on screen before breathing starts, if any.
    @State private var question: Question?
    /// 5-4-3-2-1, while it is open.
    @State private var grounding: Grounding?
    @State private var wristWentDown: Date?
    @State private var study = StudyTimer.shared
    @State private var isSleeping = false
    @State private var thoughts = NightThoughts()
    /// A thought from the night that she is showing now.
    @State private var remembered: NightThought?
    @State private var motion = MotionSense()
    private let phone = PhoneLink.shared
    @State private var wearsHeadphones = false
    /// The look she has now, as far as the iPhone told us.
    @State private var look: AvatarLook?
    @State private var drink: Drink?
    @State private var isNearBed = false
    @AppStorage(ActivityStore.stickersKey, store: ActivityStore.shared) private var usesStickers = false

    private enum Question {
        case which
        case howLong(Breath.Pattern)
        case studyLength
    }

    private static let hintKey = "hasSeenCrownHint"

    init() {
        let store = ActivityStore {
            // She picked something, so the watch face needs a new plan.
            WidgetCenter.shared.reloadTimelines(ofKind: FaceView.kind)
        }
        // This choice used to be saved where the watch face can't read it.
        if let old = UserDefaults.standard.object(forKey: ActivityStore.stickersKey) as? Bool {
            ActivityStore.shared.set(old, forKey: ActivityStore.stickersKey)
            UserDefaults.standard.removeObject(forKey: ActivityStore.stickersKey)
        }
        let player = Player(character: chosenCharacter(usesStickers: store.usesStickers), store: store)
        _player = State(initialValue: player)
        _crown = State(initialValue: player.activity.crown)
        _showsHint = State(initialValue: !UserDefaults.standard.bool(forKey: Self.hintKey))
    }

    /// Wrist up and looking at the app. When the wrist drops, the app becomes
    /// inactive and the screen dims. Either sign is enough to hide her.
    private var isAwake: Bool { scenePhase == .active && !isDimmed }

    var body: some View {
        ZStack {
            Color.night
                .ignoresSafeArea()
            if breathing.phase != .idle {
                BreathingView(breathing: breathing, page: player.stillPage, isAwake: isAwake)
            } else if study.phase != .idle {
                StudyView(timer: study, player: player, isAwake: isAwake)
            } else if let open = grounding {
                GroundingView(
                    grounding: Binding { grounding ?? open } set: { grounding = $0 },
                    page: chosenCharacter(usesStickers: usesStickers).book(for: .walking).still,
                    isAwake: isAwake
                ) {
                    withAnimation(.easeInOut(duration: 0.5)) { grounding = nil }
                }
            } else if isSleeping {
                SleepView(page: chosenCharacter(usesStickers: usesStickers).book(for: .resting).still, thoughts: thoughts, isAwake: isAwake) {
                    withAnimation(.easeInOut(duration: 0.5)) { isSleeping = false }
                }
            } else if let remembered, isAwake {
                MorningView(thought: remembered) {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        thoughts.letGo(of: remembered)
                        self.remembered = morningThought
                    }
                }
            } else if let question, isAwake {
                choices(for: question)
            } else {
                home
            }
        }
        .onChange(of: reduceMotion, initial: true) {
            player.reduceMotion = reduceMotion
        }
        .onChange(of: isAwake, initial: true) {
            // Wrist down while choosing: start fresh next time.
            if !isAwake { question = nil }
            // 5-4-3-2-1 waits where you were, but not for ever.
            if isAwake {
                let away = wristWentDown.map { Date.now.timeIntervalSince($0) } ?? 0
                if away > 180 { grounding = nil }
                // It stays dark all through the night.
                if away > 3 * 3600 || morningThought != nil { isSleeping = false }
                remembered = morningThought
                wristWentDown = nil
            } else if wristWentDown == nil {
                wristWentDown = .now
            }
            if isAwake, breathing.phase == .idle, grounding == nil, !isSleeping { player.playActivity() } else { player.stop() }
        }
        .onChange(of: scenePhase) {
            switch scenePhase {
            case .background: breathing.left()
            case .active:
                breathing.cameBack()
                study.catchUp()
            default: break
            }
        }
        .task(id: isAwake) { await followTheDay() }
        .task(id: isAwake) { await playMoments() }
        .onChange(of: motion.movement) { follow() }
        .onChange(of: phone.news, initial: true) {
            follow()
            dress(headphones: phone.news?.hasHeadphones ?? false, look: phone.news?.look, drink: phone.news?.day?.drink)
        }
        // Something may have changed while a mood was playing.
        .onChange(of: player.mood) { if player.mood == nil { follow() } }
        .environment(\.wearsHeadphones, wearsHeadphones)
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
            through: Double(Activity.choices.count - 1),
            by: 1,
            sensitivity: .low,
            isContinuous: false,
            isHapticFeedbackEnabled: true
        )
        .digitalCrownAccessory(.hidden)
        .onChange(of: crown) {
            let position = Int(crown.rounded())
            guard position != Int(player.activity.crown) else { return }
            player.turn(to: Activity.choices[position])
            hideHint()
        }
    }

    private var bubble: some View {
        BubbleView(page: player.page, still: player.stillPage, isPlaying: player.isPlaying)
            // The stickers of the moods have no headphones, only the avatar does.
            .environment(\.wearsHeadphones, wearsHeadphones && !(usesStickers && player.mood != nil))
            .onTapGesture { player.playNextMood() }
            .onLongPressGesture(minimumDuration: 0.6) { switchCharacter() }
            .gesture(
                DragGesture(minimumDistance: 15).onEnded { swipe in
                    let move = swipe.translation
                    // Only clear up or down swipes count.
                    guard abs(move.height) > abs(move.width) else { return }
                    step(by: move.height < 0 ? 1 : -1)
                }
            )
            .accessibilityAddTraits(.isButton)
            .accessibilityValue((player.mood?.rawValue ?? player.activity.rawValue) + (wearsHeadphones ? ", with headphones" : ""))
            .accessibilityHint("Shows a mood.")
            .accessibilityAction(named: "Switch stickers and avatar") { switchCharacter() }
            .accessibilityAction(named: "Next activity") { step(by: 1) }
            .accessibilityAction(named: "Previous activity") { step(by: -1) }
    }

    @ViewBuilder private var word: some View {
        if player.activity == .breathing, !showsHint {
            togetherButton("breathe") { ask(.which) }
        } else if player.activity == .studying, !showsHint {
            togetherButton("study") { ask(.studyLength) }
        } else if player.activity == .resting || isNearBed, !showsHint {
            togetherButton("sleep") {
                withAnimation(.easeInOut(duration: 0.8)) { isSleeping = true }
            }
        } else {
            Text(showsHint ? "Turn the crown" : player.activity.word)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(Color.softText)
                .padding(.horizontal, 10)
                .padding(.vertical, 3)
                .background(Color.night, in: Capsule())
                // A mood needs the room for her arms.
                .opacity(player.mood == nil || showsHint ? 1 : 0)
                .animation(.easeInOut(duration: 0.3), value: player.mood)
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder private func choices(for question: Question) -> some View {
        switch question {
        case .which:
            ChoiceView(choices: Breath.Pattern.allCases.map { pattern in
                Choice(title: pattern.name, hint: pattern.hint) { ask(.howLong(pattern)) }
            } + [
                Choice(title: "5-4-3-2-1", hint: "notice what's around you") {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        self.question = nil
                        grounding = Grounding()
                    }
                },
            ]) { ask(nil) }
        case .howLong(let pattern):
            ChoiceView(choices: [1, 3, 5].map { minutes in
                Choice(title: minutes == 1 ? "1 minute" : "\(minutes) minutes") {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        self.question = nil
                        breathing.start(Breath(pattern, minutes: minutes))
                    }
                }
            }) { ask(.which) }
        case .studyLength:
            ChoiceView(choices: [15, 25, 50].map { minutes in
                Choice(title: "\(minutes) minutes") {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        self.question = nil
                        study.start(minutes: minutes, minute: Self.minute)
                    }
                }
            }) { ask(nil) }
        }
    }

    private var morningThought: NightThought? {
        #if DEBUG
        // The button tests can't wait until morning.
        if UserDefaults.standard.bool(forKey: "testMorning") { return thoughts.ready(at: .now + 86_400) }
        #endif
        return thoughts.ready()
    }

    /// 60 seconds, except in the button tests, which can't wait that long.
    private static var minute: TimeInterval {
        #if DEBUG
        let short = UserDefaults.standard.double(forKey: "testMinute")
        if short > 0 { return short }
        #endif
        return 60
    }

    /// Looks at the clock and the motion sensor while you are looking at her.
    private func followTheDay() async {
        guard isAwake else { return motion.stop() }
        motion.start()
        while !Task.isCancelled {
            motion.update()
            follow()
            guard (try? await Task.sleep(for: .seconds(15))) != nil else { return }
        }
    }

    /// Each time you look she is doing something else, and now and then she
    /// just hangs out.
    private func playMoments() async {
        while isAwake, !Task.isCancelled {
            withAnimation(.easeInOut(duration: 0.5)) { player.startMoment() }
            guard (try? await Task.sleep(for: .seconds(9))) != nil else { return }
            // With Reduce Motion she stays as she is.
            if reduceMotion { return }
            withAnimation(.easeInOut(duration: 0.5)) { player.endMoment() }
            guard (try? await Task.sleep(for: .seconds(4))) != nil else { return }
        }
    }

    private func follow() {
        #if DEBUG
        // The button tests begin with a fixed activity, and it must not come back
        // after they turn the crown.
        if UserDefaults.standard.bool(forKey: "keepsActivity"), phone.news?.scrollingSince == nil { return }
        #endif
        // Not in the middle of something you do together.
        guard isAwake, breathing.phase == .idle, study.phase == .idle, grounding == nil, question == nil, !isSleeping else { return }
        withAnimation(.easeInOut(duration: 0.5)) {
            player.follow(moving: motion.movement, phone: phone.news)
        }
        isNearBed = MyDay.load().isNearBed(at: .now)
        // The crown has to know where she is now.
        crown = player.activity.crown
    }

    /// Headphones, a new look or another cup, on top of whatever she is doing.
    private func dress(headphones: Bool, look: AvatarLook?, drink: Drink?) {
        guard headphones != wearsHeadphones || look != self.look || drink != self.drink else { return }
        withAnimation(.easeInOut(duration: 0.4)) {
            wearsHeadphones = headphones
            self.look = look
            self.drink = drink
            player.become(chosenCharacter(usesStickers: usesStickers, hasHeadphones: headphones))
        }
    }

    private func switchCharacter() {
        usesStickers.toggle()
        WKInterfaceDevice.current().play(.click)
        withAnimation(.easeInOut(duration: 0.4)) {
            player.become(chosenCharacter(usesStickers: usesStickers, hasHeadphones: wearsHeadphones))
        }
        WidgetCenter.shared.reloadTimelines(ofKind: FaceView.kind)
    }

    private func ask(_ next: Question?) {
        withAnimation(.easeInOut(duration: 0.3)) { question = next }
    }

    /// For the activities you can do together.
    private func togetherButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button {
            player.stop()
            action()
        } label: {
            Text(title)
                .font(.system(size: 17, weight: .medium, design: .rounded))
                .foregroundStyle(Color.softText)
                .frame(width: 116, height: 38)
                .background(Color.night, in: Capsule())
                // Easier to hit than it looks.
                .frame(width: 140, height: 50)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title == "sleep" ? "Sleep" : "\(title.capitalized) with her")
    }

    /// A swipe moves the crown's own value, so the two always agree.
    private func step(by amount: Double) {
        crown = min(max(crown.rounded() + amount, 0), Double(Activity.choices.count - 1))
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
