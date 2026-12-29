//
//  MakerTests.swift
//  TinyUs Watch AppTests
//
//  The rules of the avatar maker, and the trip from the iPhone to the watch.
//

import Foundation
import Testing
@testable import TinyUs_Watch_App

struct MakerTests {
    @Test func pickingHairTakesAScarfOffButNotACap() {
        var look = AvatarLook.female
        look.hat = .headscarf
        #expect(look.with(\.hair, .bob).hat == .none)
        #expect(look.with(\.skin, 3).hat == .headscarf)
        look.hat = .cap
        #expect(look.with(\.hair, .bob).hat == .cap)
    }

    @Test func eachKeepsItsOwnLook() throws {
        var looks = MyLooks()
        looks.current.hair = .bun
        looks.body = .male
        #expect(looks.current == .male)
        looks.current.beard = .full
        looks.body = .female
        #expect(looks.current.hair == .bun)
        let saved = try JSONEncoder().encode(looks)
        #expect(try JSONDecoder().decode(MyLooks.self, from: saved) == looks)
    }

    @Test func aSurpriseOnlyUsesWhatThatBodyCanChoose() {
        for body in AvatarLook.Body.allCases {
            for _ in 0..<200 {
                let look = AvatarLook.surprise(body)
                #expect(look.body == body)
                #expect(body.hairs.contains(look.hair) && body.hats.contains(look.hat) && body.beards.contains(look.beard))
                #expect(body.lips.contains(look.lips) && body.lashes.contains(look.lashes) && body.earrings.contains(look.earrings))
            }
        }
    }

    @Test func aLookTravelsWithTheNewsAndIsKept() throws {
        let look = AvatarLook.surprise(.male)
        let news = PhoneNews(hasHeadphones: true, look: look, sent: .now)
        let arrived = try #require(PhoneNews(news.message))
        #expect(arrived.look == look && arrived.hasHeadphones)
        // News from before the maker has no look. That is fine too.
        #expect(try #require(PhoneNews(PhoneNews(sent: .now).message)).look == nil)
        #expect(try JSONDecoder().decode(PhoneNews.self, from: Data(#"{"hasHeadphones":true,"sent":0}"#.utf8)).look == nil)

        let store = UserDefaults(suiteName: "test-\(UUID().uuidString)")!
        #expect(AvatarLook.load(from: store) == nil)
        look.save(to: store)
        #expect(AvatarLook.load(from: store) == look)
    }

    @Test func aLookWithMissingOrUnknownPartsIsNotLost() throws {
        let saved = Data(#"{"body":"male","skin":4,"hair":"mohawk","top":"kurta"}"#.utf8)
        let look = try JSONDecoder().decode(AvatarLook.self, from: saved)
        #expect(look.skin == 4 && look.top == .kurta)
        #expect(look.hair == AvatarLook.male.hair && look.beard == AvatarLook.male.beard)
    }
}
