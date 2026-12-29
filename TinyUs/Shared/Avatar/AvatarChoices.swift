//
//  AvatarChoices.swift
//  Shared by the iPhone app, the watch app and the widget
//
//  What can be chosen in the maker, and the rules. The same as in
//  prototype/avatar.js.
//

import Foundation

/// One kind of part, such as hair. A protocol is a promise: everything that is
/// an AvatarPart has a name to show under its picture.
nonisolated protocol AvatarPart: RawRepresentable, CaseIterable, Hashable where RawValue == String {
    var name: String { get }
}

nonisolated extension AvatarPart {
    var name: String { rawValue.capitalized }
}

nonisolated extension AvatarLook.Body: AvatarPart {}
nonisolated extension AvatarLook.Hat: AvatarPart {}
nonisolated extension AvatarLook.Brows: AvatarPart {}
nonisolated extension AvatarLook.Lashes: AvatarPart {}
nonisolated extension AvatarLook.Lips: AvatarPart {}
nonisolated extension AvatarLook.Glasses: AvatarPart {}
nonisolated extension AvatarLook.Top: AvatarPart {}
nonisolated extension AvatarLook.Hair: AvatarPart {
    var name: String { self == .crop ? "Short curls" : rawValue.capitalized }
}
nonisolated extension AvatarLook.Beard: AvatarPart {
    var name: String { self == .full ? "Beard" : rawValue.capitalized }
}
nonisolated extension AvatarLook.Earrings: AvatarPart {
    var name: String { self == .none ? "None" : rawValue.capitalized + "s" }
}

/// Each body has its own choices.
nonisolated extension AvatarLook.Body {
    var hairs: [AvatarLook.Hair] {
        self == .female
            ? [.wavy, .straight, .bangs, .bob, .bun, .ponytail, .curly, .short]
            : [.short, .quiff, .crop, .buzz, .curly, .wavy, .bald]
    }
    var hats: [AvatarLook.Hat] { self == .female ? [.none, .beanie, .cap, .headscarf] : [.none, .beanie, .cap, .turban] }
    var earrings: [AvatarLook.Earrings] { self == .female ? [.none, .stud, .hoop] : [.none, .stud] }
    var lips: [AvatarLook.Lips] { self == .female ? [.natural, .rose, .berry] : [.natural] }
    var lashes: [AvatarLook.Lashes] { self == .female ? [.soft, .long] : [.soft] }
    var beards: [AvatarLook.Beard] { self == .female ? [.none] : [.none, .stubble, .moustache, .full] }
}

nonisolated extension AvatarLook {
    /// The same look with one thing changed. A key path, such as \.hair, is a
    /// way to point at a property without reading it yet.
    func with<Value>(_ part: WritableKeyPath<AvatarLook, Value>, _ value: Value) -> AvatarLook {
        var look = self
        look[keyPath: part] = value
        // Picking hair takes a scarf or turban off, or you wouldn't see it.
        if (part as AnyKeyPath) == \AvatarLook.hair, look.hat.hidesHair { look.hat = .none }
        return look
    }

    static func surprise(_ body: Body) -> AvatarLook {
        func any<T>(_ list: [T]) -> T { list.randomElement()! }
        return AvatarLook(
            body: body,
            skin: any(Array(AvatarColours.skin.indices)),
            hair: any(body.hairs),
            hairColour: any(Array(AvatarColours.hair.indices)),
            eyeColour: any(Array(AvatarColours.eyes.indices)),
            brows: any(Brows.allCases),
            lashes: any(body.lashes),
            lips: any(body.lips),
            beard: any(body.beards),
            // Mostly without, so you see the hair.
            hat: Bool.random() ? .none : any(body.hats),
            glasses: any(Glasses.allCases),
            earrings: any(body.earrings),
            top: any(Top.allCases),
            clothColour: any(Array(AvatarColours.cloth.indices))
        )
    }

    // MARK: Kept on the watch, so the watch face can read it too

    private static let key = "myLook"

    /// Nil until the iPhone has sent one.
    static func load(from defaults: UserDefaults) -> AvatarLook? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(AvatarLook.self, from: $0) }
    }

    func save(to defaults: UserDefaults) {
        defaults.set(try? JSONEncoder().encode(self), forKey: Self.key)
    }
}

/// Female and male each keep their own look, so switching back loses nothing.
nonisolated struct MyLooks: Codable, Equatable, Sendable {
    private var female = AvatarLook.female
    private var male = AvatarLook.male
    var body = AvatarLook.Body.female

    var current: AvatarLook {
        get { body == .female ? female : male }
        set { if body == .female { female = newValue } else { male = newValue } }
    }
}
