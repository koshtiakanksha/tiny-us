//
//  AvatarTests.swift
//  TinyUs Watch AppTests
//

import CoreGraphics
import Foundation
import Testing
import UIKit
@testable import TinyUs_Watch_App

struct AvatarTests {
    /// How many of the pixels are not see-through.
    private func covered(_ picture: CGImage) -> Double {
        let size = picture.width
        var bytes = [UInt8](repeating: 0, count: size * size * 4)
        let page = CGContext(data: &bytes, width: size, height: size, bitsPerComponent: 8, bytesPerRow: size * 4,
                             space: Ink.space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        page.draw(picture, in: CGRect(x: 0, y: 0, width: size, height: size))
        return Double(stride(from: 3, to: bytes.count, by: 4).filter { bytes[$0] > 0 }.count) / Double(size * size)
    }

    @Test func everyPartDraws() throws {
        var looks: [AvatarLook] = []
        for start in [AvatarLook.female, .male] {
            func add(_ change: (inout AvatarLook) -> Void) { var look = start; change(&look); looks.append(look) }
            for x in AvatarLook.Hair.allCases { add { $0.hair = x } }
            for x in AvatarLook.Hat.allCases { add { $0.hat = x } }
            for x in AvatarLook.Top.allCases { add { $0.top = x } }
            for x in AvatarLook.Beard.allCases { add { $0.beard = x } }
            for x in AvatarLook.Glasses.allCases { add { $0.glasses = x } }
            for x in AvatarLook.Earrings.allCases { add { $0.earrings = x } }
        }
        for look in looks {
            let picture = try #require(AvatarPainter.picture(of: look, at: 1.5, pixels: 64))
            #expect((0.25...0.9).contains(covered(picture)), "\(look)")
        }
    }

    @Test func everyPoseDrawsForEveryone() throws {
        for look in [AvatarLook.female, .male] {
            for pose in AvatarPose.all {
                for time in [0.0, 1.5, 3.9] {
                    let picture = try #require(AvatarPainter.picture(of: look, doing: pose, headphones: time > 1, at: time, pixels: 64))
                    #expect((0.25...1).contains(covered(picture)), "\(pose)")
                }
            }
        }
    }

    @Test func everyStickerSheRestsOnHasHeadphonesThatFit() {
        for activity in Activity.allCases {
            let book = StickerCharacter(hasHeadphones: true).book(for: activity)
            switch book.still {
            case .sticker(let name):
                #expect(Headphones.picture(for: name) != nil, "\(activity)")
                #expect(book.pages.isEmpty)
            case .stickerAtDesk(let name, _): #expect(Headphones.picture(for: name) != nil, "\(activity)")
            default: Issue.record("not a sticker")
            }
        }
    }

    @Test func aLookSurvivesSaving() throws {
        let saved = try JSONEncoder().encode(AvatarLook.male)
        #expect(try JSONDecoder().decode(AvatarLook.self, from: saved) == .male)
    }

    @Test func aStrangeColourNumberIsSafe() {
        var look = AvatarLook.female
        look.skin = 99
        look.eyeColour = -1
        #expect(AvatarPainter.picture(of: look, at: 0, pixels: 32) != nil)
    }

    @Test func sheBlinksNowAndThenButIsStillWithOpenEyes() {
        #expect(AvatarPainter.blink(at: 4.4) > 0.9)
        #expect(AvatarPainter.blink(at: AvatarPainter.stillTime) == 0)
    }

    @Test func sheOnlyMovesWhileSomeoneIsLooking() async throws {
        let stage = AvatarStage(.init(look: .female, pose: .hanging))
        stage.arrive(isStill: false)
        let first = try #require(stage.picture)
        for _ in 0..<200 where stage.picture === first { try await Task.sleep(for: .milliseconds(20)) }
        #expect(stage.picture !== first)
        stage.leave()
        try await Task.sleep(for: .milliseconds(300))
        let last = stage.picture
        try await Task.sleep(for: .milliseconds(400))
        #expect(stage.picture === last)
    }

    @Test func reduceMotionKeepsHerStill() async throws {
        let stage = AvatarStage(.init(look: .female, pose: .hanging))
        stage.arrive(isStill: true)
        let first = stage.picture
        try await Task.sleep(for: .milliseconds(400))
        #expect(stage.picture === first)
        stage.leave()
    }

    @Test func switchingKeepsTheActivity() {
        let store = ActivityStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!)
        store.save(.walking)
        let player = Player(character: AvatarCharacter(look: .female), store: store)
        #expect(player.stillPage == .avatar(.female, .walking))
        player.become(StickerCharacter())
        #expect(player.activity == .walking)
        #expect(player.page == StickerCharacter().book(for: .walking).still)
    }

    @Test func aMoodStartsFreshEachTimeAndComesToItsEnd() async throws {
        let scene = AvatarStage.Scene(look: .female, pose: .mood(.funny))
        let stage = AvatarStage.shared(for: scene)
        stage.arrive(isStill: false)
        #expect(AvatarStage.shared(for: scene) === stage)
        stage.leave()
        #expect(AvatarStage.shared(for: scene) !== stage, "the second time it would start in the middle")

        // The pages stay on screen for about as long as the mood takes.
        let book = AvatarCharacter(look: .female).book(for: Mood.funny)
        let shown = Double(book.pages.count * book.times) * 0.12 + 0.6
        #expect(abs(shown - Mood.length) < 0.3)
    }

    @Test func everyMoodLooksDifferentAndKeepsStillAtItsBest() throws {
        var pictures = Set<Data>()
        for mood in Mood.allCases {
            let stage = AvatarStage(.init(look: .female, pose: .mood(mood)))
            stage.arrive(isStill: true)
            let picture = try #require(stage.picture)
            let data = try #require(UIImage(cgImage: picture).pngData())
            // Saved so a person can look at them too.
            try data.write(to: URL.documentsDirectory.appending(path: "mood-\(mood).png"))
            pictures.insert(data)
        }
        #expect(pictures.count == 8)
        let lunch = try #require(AvatarPainter.picture(of: .male, doing: .eating, at: 1.5, pixels: 360))
        try UIImage(cgImage: lunch).pngData()?.write(to: URL.documentsDirectory.appending(path: "mood-lunch.png"))
    }
}
