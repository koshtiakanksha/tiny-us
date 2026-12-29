//
//  ContentView.swift
//  TinyUs (iPhone)
//
//  The avatar maker. She stays on top, the choices are below. Every choice is
//  a small picture of you wearing it.
//

import SwiftUI

extension Color {
    /// Sentences and names.
    static let words = Color(hex: 0xdccfc6)
    /// Small titles.
    static let quietText = Color(hex: 0x9a8f8c)
    /// Behind something you can pick, and behind what you picked.
    static let choice = Color(hex: 0x282326)
    static let chosen = Color(hex: 0x483f44)
}

extension View {
    /// Round, and a little lower, so the edge of the clothes stays out of sight.
    func inBubble() -> some View {
        visualEffect { her, space in her.offset(y: space.size.height * 0.05) }
            .background(Color.bubble)
            .clipShape(.circle)
    }
}

struct ContentView: View {
    enum Tab: String, CaseIterable { case face = "Face", hair = "Hair", extras = "Extras", clothes = "Clothes" }

    @State private var maker = Maker()
    @State private var tab = Tab.face
    @State private var showsSetup = false
    @Environment(\.scenePhase) private var scenePhase
    private let link = WatchLink.shared

    private var look: AvatarLook { maker.look }

    var body: some View {
        VStack(spacing: 14) {
            top
            me
            row(AvatarLook.Body.allCases, chosen: look.body, name: \.name) { maker.choose($0) }
            row(Tab.allCases, chosen: tab, name: \.rawValue) { tab = $0 }
            ScrollView {
                VStack(alignment: .leading, spacing: 22) { choices }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 28)
            }
            // Each tab starts at its top.
            .id(tab)
        }
        .font(.system(.body, design: .rounded))
        .foregroundStyle(Color.words)
        .background(Color.night)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showsSetup) { SetupView(look: look) }
        .onChange(of: scenePhase) {
            if scenePhase != .active { link.finishLook() }
        }
    }

    private var top: some View {
        HStack {
            Button { maker.surprise() } label: { Image(systemName: "dice").frame(width: 44, height: 44) }
                .accessibilityLabel("Surprise me")
            Spacer()
            if link.state == .noWatchApp {
                Text("TinyUs isn't on your watch yet")
                    .font(.system(.footnote, design: .rounded))
                    .foregroundStyle(Color.quietText)
            }
            Spacer()
            Button { showsSetup = true } label: { Image(systemName: "headphones").frame(width: 44, height: 44) }
                .accessibilityLabel("Scrolling and headphones")
        }
        .font(.system(size: 19))
        .foregroundStyle(Color.softText)
        .buttonStyle(.plain)
        .padding(.horizontal, 12)
        .frame(height: 44)
    }

    private var me: some View {
        AvatarView(look: look, pose: maker.mood.map { .mood($0) } ?? .hanging)
            .containerRelativeFrame(.vertical) { height, _ in min(height * 0.29, 250) }
            .inBubble()
            .padding(.top, -34)
            .onTapGesture { maker.playMood() }
            .accessibilityElement()
            .accessibilityLabel("Your avatar")
            .accessibilityValue(maker.mood?.rawValue ?? "")
            .accessibilityHint("Shows a mood.")
            .accessibilityAddTraits(.isButton)
    }

    /// Words next to each other, one of them chosen.
    private func row<Item: Hashable>(_ items: [Item], chosen: Item, name: KeyPath<Item, String>, pick: @escaping (Item) -> Void) -> some View {
        HStack(spacing: 8) {
            ForEach(items, id: \.self) { item in
                Button { pick(item) } label: {
                    Text(item[keyPath: name])
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 16)
                        .frame(minHeight: 44)
                        .background(item == chosen ? Color.chosen : .choice, in: .capsule)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(item == chosen ? .isSelected : [])
            }
        }
        .padding(.horizontal, 16)
    }

    // MARK: The choices

    @ViewBuilder private var choices: some View {
        let body = look.body
        switch tab {
        case .face:
            colours("Skin", \.skin, AvatarColours.skin)
            colours("Eye colour", \.eyeColour, AvatarColours.eyes)
            parts("Eyebrows", \.brows, AvatarLook.Brows.allCases, close: true)
            parts("Lashes", \.lashes, body.lashes, close: true)
            parts("Lips", \.lips, body.lips, close: true)
            parts("Facial hair", \.beard, body.beards, close: true)
        case .hair:
            parts("Hair", \.hair, body.hairs)
            colours("Hair colour", \.hairColour, AvatarColours.hair)
        case .extras:
            parts("Headwear", \.hat, body.hats)
            parts("Glasses", \.glasses, AvatarLook.Glasses.allCases, close: true)
            // A headscarf covers the ears.
            if look.hat != .headscarf { parts("Earrings", \.earrings, body.earrings, close: true) }
        case .clothes:
            parts("Clothes", \.top, AvatarLook.Top.allCases)
            colours("Clothes colour", \.clothColour, AvatarColours.cloth)
        }
    }

    @ViewBuilder private func parts<Part: AvatarPart>(
        _ title: String, _ part: WritableKeyPath<AvatarLook, Part>, _ options: [Part], close: Bool = false
    ) -> some View {
        // With only one option there is nothing to choose.
        if options.count > 1 {
            section(title) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                    ForEach(options, id: \.self) { option in
                        let isChosen = look[keyPath: part] == option
                        Button { maker.choose(look.with(part, option)) } label: {
                            VStack(spacing: 2) {
                                PartPicture(look: look.with(part, option), isClose: close)
                                Text(option.name)
                                    .font(.system(.footnote, design: .rounded))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                            }
                            .padding(.horizontal, 4)
                            .padding(.bottom, 8)
                            .background(isChosen ? Color.chosen : .choice, in: .rect(cornerRadius: 16))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(title), \(option.name)")
                        .accessibilityAddTraits(isChosen ? .isSelected : [])
                    }
                }
            }
        }
    }

    private func colours(_ title: String, _ part: WritableKeyPath<AvatarLook, Int>, _ options: [Ink]) -> some View {
        section(title) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 8)) {
                ForEach(options.indices, id: \.self) { i in
                    let isChosen = look[keyPath: part] == i
                    Button { maker.choose(look.with(part, i)) } label: {
                        Circle()
                            .fill(Color(cgColor: options[i].cg()))
                            .frame(maxWidth: 34)
                            .padding(4)
                            .overlay { Circle().stroke(isChosen ? Color.words : .clear, lineWidth: 2) }
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(title) \(i + 1)")
                    .accessibilityAddTraits(isChosen ? .isSelected : [])
                }
            }
        }
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(Color.quietText)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }
}

/// A small still picture of one choice, drawn away from the main thread.
private struct PartPicture: View {
    let look: AvatarLook
    /// Closer to the face, for the small things.
    var isClose = false
    @State private var picture: CGImage?

    var body: some View {
        ZStack {
            Color.clear
            if let picture {
                Image(decorative: picture, scale: 1).resizable().scaledToFit()
            }
        }
        .aspectRatio(1, contentMode: .fit)
        // Runs again when the look changes. The old picture stays until then.
        .task(id: look) {
            let new = await Self.paint(look, isClose: isClose)
            if !Task.isCancelled { picture = new }
        }
    }

    @concurrent nonisolated private static func paint(_ look: AvatarLook, isClose: Bool) async -> CGImage? {
        let side = isClose ? 480 : 260
        let whole = AvatarPainter.picture(of: look, at: AvatarPainter.stillTime, pixels: side)
        guard isClose else { return whole }
        // The face is in the middle of the drawing, a little up.
        let part = 0.56
        return whole?.cropping(to: CGRect(x: 0.565 - part / 2, y: 0.44 - part / 2, width: part, height: part)
            .applying(.init(scaleX: Double(side), y: Double(side))))
    }
}

#Preview {
    ContentView()
}
