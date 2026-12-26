//
//  MyDayTests.swift
//  TinyUs Watch AppTests
//

import Foundation
import Testing
@testable import TinyUs_Watch_App

struct MyDayTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    /// The first week of March 2026: the 1st is a Sunday.
    private func on(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 3, day: day, hour: hour, minute: minute))!
    }

    private func check(_ day: MyDay, _ date: Date, _ activity: Activity) {
        #expect(day.activity(at: date, calendar: calendar) == activity)
    }

    @Test func aNormalWorkDay() {
        let day = MyDay()
        check(day, on(2, 3), .resting)
        check(day, on(2, 7), .drinking)
        check(day, on(2, 8), .hangingOut)
        check(day, on(2, 9), .working)
        check(day, on(2, 17), .hangingOut)
        check(day, on(2, 23), .resting)
    }

    @Test func noWorkOnSundayOrWithoutAJob() {
        check(MyDay(), on(1, 10), .hangingOut)
        check(MyDay(works: false), on(2, 10), .hangingOut)
    }

    @Test func aFridayNightShiftEndsOnSaturdayMorning() {
        let day = MyDay(sleep: 9 * 60, wake: 17 * 60, workDays: [6], workStart: 22 * 60, workEnd: 6 * 60)
        check(day, on(6, 23), .working)
        check(day, on(7, 3), .working)
        check(day, on(6, 3), .hangingOut)
        check(day, on(7, 12), .resting)
    }

    @Test func movementWinsOverTheClock() {
        #expect(MyDay().activity(at: on(2, 10), moving: .walking, calendar: calendar) == .walking)
        #expect(MyDay().activity(at: on(2, 10), moving: .gotUp, calendar: calendar) == .stretching)
        #expect(MyDay().activity(at: on(2, 10), moving: .none, calendar: calendar) == .working)
    }

    @Test func thePhoneWinsOverTheClockButNotOverMovement() throws {
        let day = MyDay(), now = on(2, 10)
        let news = try #require(PhoneNews(PhoneNews(isScrolling: true, sent: now).message))
        #expect(day.activity(at: now + 60, moving: .none, phone: news, calendar: calendar) == .scrolling)
        #expect(day.activity(at: now + 60, moving: .walking, phone: news, calendar: calendar) == .walking)
        #expect(day.activity(at: now + 3700, moving: .none, phone: news, calendar: calendar) == .working)
        let down = PhoneNews(isScrolling: false, sent: now)
        #expect(day.activity(at: now, moving: .none, phone: down, calendar: calendar) == .working)
        #expect(PhoneNews(["something": 1]) == nil)
    }

    private func spans(_ list: [(Int, Bool)]) -> [Movement.Span] {
        list.map { Movement.Span(start: on(2, 10) + Double($0.0) * 60, isWalking: $0.1) }
    }
    private func after(_ minutes: Double) -> Date { on(2, 10) + minutes * 60 }

    @Test func gettingUpAfterAnHourIsAStretchAndThenAWalk() {
        let list = spans([(0, false), (60, true)])
        #expect(Movement.read(list, now: after(30)) == .none)
        #expect(Movement.read(list, now: after(61)) == .gotUp)
        #expect(Movement.read(list, now: after(66)) == .walking)
    }

    @Test func gettingUpAndStandingStillIsAlsoAStretch() {
        #expect(Movement.read(spans([(0, false), (60, true), (61, false)]), now: after(62)) == .gotUp)
        #expect(Movement.read(spans([(0, false), (60, true), (61, false)]), now: after(70)) == .none)
    }

    @Test func aShortSitIsJustAWalk() {
        #expect(Movement.read(spans([(0, false), (20, true)]), now: after(21)) == .walking)
        #expect(Movement.read([], now: after(0)) == .none)
    }

    @Test func aChoiceLastsAnHour() {
        let store = ActivityStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!)
        #expect(store.chosen() == nil)
        let now = Date.now
        store.save(.eating, at: now)
        #expect(store.chosen(at: now + 3500) == .eating)
        #expect(store.chosen(at: now + 3700) == nil)
    }

    @Test func sheFollowsYourDayUntilYouPickSomething() {
        let store = ActivityStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!)
        let player = Player(character: AvatarCharacter(look: .female), store: store)
        player.follow(.scrolling)
        #expect(player.activity == .scrolling)
        #expect(player.page == .avatar(.female, .scrolling))
        player.turn(to: .eating)
        player.stop()
        player.follow(.walking)
        #expect(player.activity == .eating)
        #expect(store.load() == .eating)
    }
}
