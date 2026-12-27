//
//  FaceTests.swift
//  TinyUs Watch AppTests
//
//  Draws the watch face picture at the sizes the 42mm watch uses.
//

import SwiftUI
import Testing
@testable import TinyUs_Watch_App

struct FaceTests {
    private func draw(_ activity: Activity, _ width: Double, _ height: Double, dimmed: Bool = false) throws -> Data {
        let view = FaceView(scene: FaceScene(activity: activity), isWide: width > height)
            .environment(\.isLuminanceReduced, dimmed)
            .frame(width: width, height: height)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        let data = try #require(renderer.uiImage?.pngData())
        // Saved so a person can look at them too.
        let name = "face-\(activity)-\(Int(width))\(dimmed ? "-dimmed" : "").png"
        try data.write(to: URL.documentsDirectory.appending(path: name))
        return data
    }

    @Test(arguments: [(120.0, 120.0), (47.0, 47.0), (162.0, 69.0)])
    func everyActivityLooksRight(size: (Double, Double)) throws {
        var pictures = Set<Data>()
        for activity in Activity.allCases { pictures.insert(try draw(activity, size.0, size.1)) }
        #expect(pictures.count == Activity.allCases.count)
    }

    @Test func wristDownGivesNothingAway() throws {
        var pictures = Set<Data>()
        for activity in Activity.allCases { pictures.insert(try draw(activity, 120, 120, dimmed: true)) }
        #expect(pictures.count == 1, "the picture must be the same whatever she is doing")
    }

    /// One picture over the watch's limit and the face shows a blank circle. The
    /// limit is 112.8 pixels a side on a 42mm screen, and less on a 40mm one.
    @Test(arguments: [1, 3])
    func everyTileIsSmallEnoughForTheWatchFace(across: Int) {
        for activity in Activity.allCases {
            let tiles = TiledPicture.cut(FaceScene(activity: activity, hasHeadphones: true), across: across)
            #expect(tiles.count == across)
            for row in tiles {
                #expect(row.count == across, "a tile is missing")
                for tile in row { #expect(tile.width <= 90 && tile.height <= 90) }
            }
        }
    }

    /// The watch face has its own small set of stickers. One that is missing
    /// there shows an empty bubble, and only on a real watch face.
    @Test func theWatchFaceHasEveryStickerItNeeds() {
        let project = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for activity in Activity.allCases {
            let name: String
            switch StickerCharacter().book(for: activity).still {
            case .sticker(let picture), .stickerAtDesk(let picture, _): name = picture
            case .avatar, .avatarAtDesk: continue
            }
            let file = project.appending(path: "TinyUs Widget/Assets.xcassets/\(name).imageset")
            #expect(FileManager.default.fileExists(atPath: file.path), "\(activity) has no picture on the watch face")
        }
    }

    private func plan(_ hour: Int, _ minute: Int = 0, pick: Activity? = nil, phone: PhoneNews? = nil) -> (now: Date, plan: FacePlan) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        // A Monday.
        let now = calendar.date(from: DateComponents(year: 2026, month: 3, day: 2, hour: hour, minute: minute))!
        var phone = phone
        if phone?.scrollingSince != nil { phone?.scrollingSince = now }
        return (now, FacePlan(from: now, day: MyDay(), pick: pick.map { .init(activity: $0, time: now) }, phone: phone, calendar: calendar))
    }

    @Test func theFaceFollowsTheDay() {
        let (now, plan) = plan(5, 0)
        let start = plan.steps.prefix(3)
        #expect(start.map(\.scene.activity) == [.resting, .drinking, .hangingOut])
        #expect(start.map { $0.start.timeIntervalSince(now) / 3600 } == [0, 2, 3])
        #expect(plan.steps.last?.scene.activity == .working)
    }

    @Test func scrollingAndPicksEndOnTheFaceToo() {
        let (now, plan) = plan(10, pick: nil, phone: PhoneNews(scrollingSince: .now, hasHeadphones: true))
        #expect(plan.steps.map(\.scene.activity) == [.scrolling, .working])
        #expect(plan.steps[1].start == now + 1800)
        #expect(plan.steps.filter(\.scene.hasHeadphones).count == 2)
        let picked = self.plan(10, pick: .eating)
        #expect(picked.plan.steps.map(\.scene.activity) == [.eating, .working])
        #expect(picked.plan.steps[1].start == picked.now + 3600)
    }

    @Test func hangingOutOnTheFaceIsNeverTheSameTwiceInARow() {
        let steps = plan(17).plan.steps
        #expect(steps.count == FacePlan.mostSteps)
        for (one, next) in zip(steps, steps.dropFirst()) { #expect(one.scene != next.scene) }
        #expect(Set(steps.map(\.scene.moment)).count == steps.count)
    }

    @Test func theDiaryKeepsTheLast40Lines() {
        let defaults = UserDefaults(suiteName: "test-\(UUID().uuidString)")!
        for i in 0..<50 { Diary.note("line \(i)", as: "test", in: defaults) }
        let lines = defaults.stringArray(forKey: "diary-test") ?? []
        #expect(lines.count == 40)
        #expect(lines.last?.hasSuffix("line 49") == true)
    }
}
