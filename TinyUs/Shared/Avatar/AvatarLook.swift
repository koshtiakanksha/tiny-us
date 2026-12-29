//
//  AvatarLook.swift
//  Shared by the iPhone app, the watch app and the widget
//
//  An avatar is only a small list of choices, never a picture. The names are
//  the same as in prototype/avatar.js.
//

nonisolated struct AvatarLook: Codable, Equatable, Hashable, Sendable {
    enum Body: String, Codable, CaseIterable { case female, male }
    enum Hair: String, Codable, CaseIterable {
        case wavy, straight, bangs, bob, bun, ponytail, curly, short, quiff, crop, buzz, bald
    }
    enum Hat: String, Codable, CaseIterable { case none, beanie, cap, headscarf, turban }
    enum Brows: String, Codable, CaseIterable { case thin, natural, thick }
    enum Lashes: String, Codable, CaseIterable { case soft, long }
    enum Lips: String, Codable, CaseIterable { case natural, rose, berry }
    enum Beard: String, Codable, CaseIterable { case none, stubble, moustache, full }
    enum Glasses: String, Codable, CaseIterable { case none, round, square }
    enum Earrings: String, Codable, CaseIterable { case none, stud, hoop }
    enum Top: String, Codable, CaseIterable { case sweater, hoodie, shirt, kurta }

    var body = Body.female
    var skin = 1
    var hair = Hair.wavy
    var hairColour = 1
    var eyeColour = 0
    var brows = Brows.natural
    var lashes = Lashes.long
    var lips = Lips.natural
    var beard = Beard.none
    var hat = Hat.none
    var glasses = Glasses.none
    var earrings = Earrings.none
    var top = Top.sweater
    var clothColour = 0

    /// Where everyone starts: the one that looks like the stickers.
    static let female = AvatarLook()
    static let male = AvatarLook(
        body: .male, hair: .quiff, brows: .thick, lashes: .soft, beard: .stubble, top: .hoodie, clothColour: 3
    )
}

nonisolated extension AvatarLook {
    /// Reads a saved look. Anything missing or unknown becomes the usual choice,
    /// so an update with new parts never loses someone's avatar.
    init(from decoder: any Decoder) throws {
        let saved = try decoder.container(keyedBy: CodingKeys.self)
        func read<T: Decodable>(_ key: CodingKeys, _ usual: T) -> T { (try? saved.decode(T.self, forKey: key)) ?? usual }
        let usual = read(.body, Body.female) == .male ? AvatarLook.male : .female
        self.init(
            body: usual.body,
            skin: read(.skin, usual.skin),
            hair: read(.hair, usual.hair),
            hairColour: read(.hairColour, usual.hairColour),
            eyeColour: read(.eyeColour, usual.eyeColour),
            brows: read(.brows, usual.brows),
            lashes: read(.lashes, usual.lashes),
            lips: read(.lips, usual.lips),
            beard: read(.beard, usual.beard),
            hat: read(.hat, usual.hat),
            glasses: read(.glasses, usual.glasses),
            earrings: read(.earrings, usual.earrings),
            top: read(.top, usual.top),
            clothColour: read(.clothColour, usual.clothColour)
        )
    }
}

nonisolated enum AvatarColours {
    static let skin: [Ink] = [0xf0c9ae, 0xdba583, 0xc68b66, 0xa06a49, 0x82523a, 0x654131]
    static let eyes: [Ink] = [0x7a5140, 0xa87a45, 0x7d9468, 0x7496b0, 0x8f979c]
    static let hair: [Ink] = [0x383134, 0x463633, 0x6b4a3b, 0x94674a, 0xc09c69, 0x8a5149, 0x9d9692, 0x7b7096]
    static let cloth: [Ink] = [0xdcb672, 0x8f98b8, 0xc0918f, 0x8fa58b, 0xa898b8, 0xd8cbbb, 0x6d7d92, 0x574e52]

    /// A saved number that no longer exists must not crash the app.
    static func pick(_ index: Int, from list: [Ink]) -> Ink {
        list.indices.contains(index) ? list[index] : list[0]
    }
}
