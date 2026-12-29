//
//  AvatarView.swift
//  Shared by the watch app and the watch face widget
//
//  Shows the avatar and keeps her moving while someone is looking.
//

import Observation
import SwiftUI

/// Draws the pictures one after another, away from the main thread, so taps and
/// the crown never have to wait for a drawing.
@Observable
final class AvatarStage {
    struct Scene: Hashable {
        var look: AvatarLook
        var pose: AvatarPose
        var hasHeadphones = false
    }

    /// Pictures a second. Enough for a slow sway, and kind to the battery: one
    /// picture takes a Series 11 about 30 ms.
    /// Walking and moods are quicker, so they need more to look smooth.
    private var pace: Double {
        switch scene.pose {
        case .walking, .mood: 15
        default: 10
        }
    }
    #if os(iOS)
    /// She is bigger there, on a sharper screen.
    nonisolated static let pixels = 720
    #else
    nonisolated static let pixels = 360
    #endif

    /// Views that show the same thing share one stage, so it is only drawn once.
    private static var open: [Scene: AvatarStage] = [:]

    static func shared(for scene: Scene) -> AvatarStage {
        // Forget the ones nobody is looking at. A mood has to start again then.
        if case .mood = scene.pose { open = open.filter { $0.value.viewers > 0 } }
        if let stage = open[scene] { return stage }
        open = open.filter { $0.value.viewers > 0 }
        let stage = AvatarStage(scene)
        open[scene] = stage
        return stage
    }

    private(set) var picture: CGImage?
    private let scene: Scene
    /// How many views show her now. She only moves while there is at least one.
    @ObservationIgnored private var viewers = 0
    @ObservationIgnored private var moving: Task<Void, Never>?
    @ObservationIgnored private var time: Double

    init(_ scene: Scene) {
        self.scene = scene
        time = scene.pose.startTime
        picture = AvatarPainter.picture(of: scene.look, doing: scene.pose, headphones: scene.hasHeadphones, at: time, pixels: Self.pixels)
    }

    func arrive(isStill: Bool) {
        viewers += 1
        if isStill, time != scene.pose.stillTime, moving == nil {
            time = scene.pose.stillTime
            picture = AvatarPainter.picture(of: scene.look, doing: scene.pose, headphones: scene.hasHeadphones, at: time, pixels: Self.pixels)
        }
        setStill(isStill)
    }

    func leave() {
        viewers = max(0, viewers - 1)
        if viewers == 0 { setStill(true) }
    }

    func setStill(_ isStill: Bool) {
        if isStill {
            moving?.cancel()
            moving = nil
        } else if moving == nil {
            moving = Task { await move() }
        }
    }

    private func move() async {
        let clock = ContinuousClock()
        // Starts where she stopped, so she never jumps.
        let began = clock.now, from = time
        var next = began
        while !Task.isCancelled {
            next += .seconds(1 / pace)
            // After a slow picture, skip ahead instead of hurrying to catch up.
            if next < clock.now { next = clock.now }
            guard (try? await clock.sleep(until: next)) != nil else { return }
            let passed = began.duration(to: next)
            let now = from + Double(passed.components.seconds) + Double(passed.components.attoseconds) / 1e18
            let new = await Self.paint(scene, at: now)
            guard !Task.isCancelled else { return }
            time = now
            picture = new
        }
    }

    @concurrent nonisolated private static func paint(_ scene: Scene, at time: Double) async -> CGImage? {
        AvatarPainter.picture(of: scene.look, doing: scene.pose, headphones: scene.hasHeadphones, at: time, pixels: pixels)
    }
}

extension EnvironmentValues {
    /// The watch face takes one picture and never moves.
    @Entry var staysStill = false
}

struct AvatarView: View {
    let look: AvatarLook
    let pose: AvatarPose
    @Environment(\.wearsHeadphones) private var wearsHeadphones

    var body: some View {
        let scene = AvatarStage.Scene(look: look, pose: pose, hasHeadphones: wearsHeadphones)
        // A new id for every scene, so each stage hears exactly one hello and one goodbye.
        StageView(stage: .shared(for: scene)).id(scene)
    }
}

private struct StageView: View {
    @State var stage: AvatarStage
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.staysStill) private var staysStill

    var body: some View {
        ZStack {
            Color.clear
            if let picture = stage.picture {
                Image(decorative: picture, scale: 1)
                    .resizable()
                    .scaledToFit()
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .onAppear { stage.arrive(isStill: reduceMotion || staysStill) }
        .onDisappear { stage.leave() }
        .onChange(of: reduceMotion) { stage.setStill(reduceMotion || staysStill) }
    }
}
