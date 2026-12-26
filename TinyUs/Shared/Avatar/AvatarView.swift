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
    static let shared = AvatarStage()

    /// Pictures a second. Enough for a slow sway, and kind to the battery: one
    /// picture takes a Series 11 about 30 ms.
    nonisolated static let pace = 10.0
    nonisolated static let pixels = 360

    private(set) var picture: CGImage?
    private(set) var look: AvatarLook?
    /// How many views show her now. She only moves while there is at least one.
    @ObservationIgnored private var viewers = 0
    @ObservationIgnored private var moving: Task<Void, Never>?
    @ObservationIgnored private var time = AvatarPainter.stillTime

    func arrive(_ look: AvatarLook, isStill: Bool) {
        viewers += 1
        show(look, isStill: isStill)
    }

    func leave() {
        viewers = max(0, viewers - 1)
        guard viewers == 0 else { return }
        moving?.cancel()
        moving = nil
    }

    func show(_ look: AvatarLook, isStill: Bool) {
        if look != self.look || picture == nil {
            self.look = look
            picture = AvatarPainter.picture(of: look, at: time, pixels: Self.pixels)
        }
        moving?.cancel()
        moving = isStill ? nil : Task { await move(look) }
    }

    private func move(_ look: AvatarLook) async {
        let clock = ContinuousClock()
        // Starts where she stopped, so she never jumps.
        let began = clock.now, from = time
        var next = began
        while !Task.isCancelled {
            next += .seconds(1 / Self.pace)
            // After a slow picture, skip ahead instead of hurrying to catch up.
            if next < clock.now { next = clock.now }
            guard (try? await clock.sleep(until: next)) != nil else { return }
            let passed = began.duration(to: next)
            let now = from + Double(passed.components.seconds) + Double(passed.components.attoseconds) / 1e18
            let new = await Self.paint(look, at: now)
            guard !Task.isCancelled else { return }
            time = now
            picture = new
        }
    }

    @concurrent nonisolated private static func paint(_ look: AvatarLook, at time: Double) async -> CGImage? {
        AvatarPainter.picture(of: look, at: time, pixels: pixels)
    }
}

struct AvatarView: View {
    let look: AvatarLook

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let stage = AvatarStage.shared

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
        .onAppear { stage.arrive(look, isStill: reduceMotion) }
        .onDisappear { stage.leave() }
        .onChange(of: look) { stage.show(look, isStill: reduceMotion) }
        .onChange(of: reduceMotion) { stage.show(look, isStill: reduceMotion) }
    }
}
