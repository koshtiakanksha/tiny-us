//
//  Maker.swift
//  TinyUs (iPhone)
//
//  Remembers your avatar, and hands every change to the watch.
//

import Observation
import SwiftUI

@Observable
final class Maker {
    private(set) var looks: MyLooks
    /// A mood she shows when you tap her, or nil.
    private(set) var mood: Mood?

    @ObservationIgnored private var bag = Bag(Mood.allCases)
    @ObservationIgnored private var playing: Task<Void, Never>?
    private let defaults: UserDefaults
    private let link: WatchLink
    private static let key = "myLooks"

    var look: AvatarLook { looks.current }

    init(defaults: UserDefaults = .standard, link: WatchLink = .shared) {
        self.defaults = defaults
        self.link = link
        looks = defaults.data(forKey: Self.key).flatMap { try? JSONDecoder().decode(MyLooks.self, from: $0) } ?? MyLooks()
    }

    func choose(_ body: AvatarLook.Body) { change { $0.body = body } }
    func choose(_ look: AvatarLook) { change { $0.current = look } }
    func surprise() { choose(.surprise(looks.body)) }

    /// Every tap is saved at once. There is no save button to forget.
    private func change(_ edit: (inout MyLooks) -> Void) {
        let old = looks
        edit(&looks)
        guard looks != old else { return }
        // Otherwise the mood would start again with every choice.
        playing?.cancel()
        mood = nil
        defaults.set(try? JSONEncoder().encode(looks), forKey: Self.key)
        link.show(look)
    }

    func playMood() {
        playing?.cancel()
        mood = bag.next()
        playing = Task {
            guard (try? await Task.sleep(for: .seconds(Mood.length))) != nil else { return }
            mood = nil
        }
    }
}
