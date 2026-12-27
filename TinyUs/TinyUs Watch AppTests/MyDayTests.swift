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
        check(day, on(2, 13), .eating)
        check(day, on(2, 13, 30), .working)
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

    @Test func scrollingWinsOverEverythingOlder() throws {
        let day = MyDay(), now = on(2, 10)
        let news = try #require(PhoneNews(PhoneNews(scrollingSince: now, sent: now).message))
        let before = ActivityStore.Pick(activity: .eating, time: now - 600)
        #expect(day.activity(at: now + 60, moving: .walking, phone: news, pick: before, calendar: calendar) == .scrolling)
        // The crown was turned after the scrolling began.
        let after = ActivityStore.Pick(activity: .eating, time: now + 30)
        #expect(day.activity(at: now + 60, phone: news, pick: after, calendar: calendar) == .eating)
        // Without "stop" it ends after half an hour.
        #expect(day.activity(at: now + 29 * 60, phone: news, pick: before, calendar: calendar) == .scrolling)
        #expect(day.activity(at: now + 31 * 60, phone: news, pick: before, calendar: calendar) == .eating)
        #expect(day.activity(at: now + 31 * 60, phone: news, calendar: calendar) == .working)
    }

    @Test func headphonesChangeNoActivity() throws {
        let news = try #require(PhoneNews(PhoneNews(hasHeadphones: true, sent: on(2, 10)).message))
        #expect(news.hasHeadphones && news.scrollingSince == nil)
        #expect(MyDay().activity(at: on(2, 10), phone: news, calendar: calendar) == .working)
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
        #expect(store.pick() == nil)
        let now = Date.now
        store.save(.eating, at: now)
        #expect(store.pick(at: now + 3500)?.activity == .eating)
        #expect(store.pick(at: now + 3700) == nil)
    }

    @Test func afterScrollingSheGoesBackToWhatYouPickedForTheRestOfItsHour() {
        let store = ActivityStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!)
        let player = Player(character: AvatarCharacter(look: .female), store: store)
        player.turn(to: .eating)
        player.stop()
        let picked = Date.now
        player.follow(phone: PhoneNews(scrollingSince: picked + 1200), at: picked + 1210)
        #expect(player.page == .avatar(.female, .scrolling))
        #expect(store.load() == .eating, "scrolling must not replace the choice")
        player.follow(phone: PhoneNews(), at: picked + 1800)
        #expect(player.activity == .eating)
        // Its hour kept running while she scrolled.
        player.follow(moving: .walking, phone: PhoneNews(), at: picked + 3700)
        #expect(player.activity == .walking)
    }

    @Test func momentsOnlyHappenWhileHangingOut() {
        let store = ActivityStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!)
        store.save(.working)
        let player = Player(character: AvatarCharacter(look: .female), store: store)
        player.startMoment()
        #expect(player.moment == nil)
        player.turn(to: .hangingOut)
        player.stop()

        // Each one comes once before any repeats.
        var seen: [Moment] = []
        for _ in Moment.allCases {
            player.startMoment()
            if let moment = player.moment {
                seen.append(moment)
                #expect(player.page == .avatar(.female, .moment(moment)))
            }
            player.endMoment()
            #expect(player.page == .avatar(.female, .hanging))
        }
        #expect(Set(seen).count == Moment.allCases.count)

        // Scrolling ends it at once.
        player.startMoment()
        player.follow(phone: PhoneNews(scrollingSince: .now + 1))
        #expect(player.moment == nil)
        #expect(player.page == .avatar(.female, .scrolling))
    }

    @Test func stickersHaveMomentsToo() {
        for moment in Moment.allCases {
            let book = StickerCharacter().book(for: moment)
            #expect(!book.pages.isEmpty)
            #expect(book.still == StickerCharacter().book(for: Activity.hangingOut).still)
        }
    }

    @Test func tappingRightAfterTheCrownKeepsTheChoice() {
        let store = ActivityStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!)
        let player = Player(store: store)
        player.turn(to: .eating)
        player.playNextMood()
        #expect(store.pick()?.activity == .eating)
    }

    @Test func theSleepButtonComesAnHourBeforeBed() {
        let day = MyDay()
        #expect(!day.isNearBed(at: on(2, 21, 59), calendar: calendar))
        #expect(day.isNearBed(at: on(2, 22), calendar: calendar))
        #expect(day.isNearBed(at: on(2, 3), calendar: calendar))
        #expect(!day.isNearBed(at: on(2, 7), calendar: calendar))
    }

    @Test func theCrownOnlyHasWhatYouDoTogetherAndHerDay() {
        #expect(Activity.choices == [.breathing, nil, .studying])
        for activity in Activity.allCases where ![.breathing, .studying].contains(activity) {
            #expect(activity.crown == 1, "\(activity) belongs to her own day")
        }
        let store = ActivityStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!)
        let player = Player(character: AvatarCharacter(look: .female), store: store)
        player.turn(to: .studying)
        player.stop()
        #expect(store.pick()?.activity == .studying)

        // Back to the middle: her day goes on at once, even while scrolling.
        player.turn(to: nil)
        #expect(player.activity.crown == 1)
        player.stop()
        #expect(store.pick() == nil)
        player.follow(phone: PhoneNews(scrollingSince: .now))
        player.turn(to: .breathing)
        player.stop()
        player.turn(to: nil)
        #expect(player.activity == .scrolling)
    }
}
