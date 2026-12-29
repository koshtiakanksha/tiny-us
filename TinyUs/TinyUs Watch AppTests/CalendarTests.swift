//
//  CalendarTests.swift
//  TinyUs Watch AppTests
//

import Foundation
import Testing
@testable import TinyUs_Watch_App

struct CalendarTests {
    @Test(arguments: [
        ("CSE 142", EventKind.lesson), ("MATH-201A Lecture", .lesson), ("Machine Learning class", .lesson), ("Study group", .lesson),
        ("Lunch with Sam", .meal), ("Team dinner", .meal), ("Morning run", .walk), ("Weekly sync", .meeting), ("Maya 1:1", .meeting),
        ("Office hours", .meeting), ("Dentist", .nothing), ("Mum's birthday dinner", .nothing), ("Flight UA 2041", .nothing),
        ("Class cancelled", .nothing), ("Runtime notes", .nothing), ("", .nothing),
    ])
    func theGuess(title: String, kind: EventKind) {
        #expect(EventKind.guess(title: title, hasGuests: false) == kind)
    }

    @Test func otherPeopleMakeItAMeeting() {
        #expect(EventKind.guess(title: "Project X", hasGuests: true) == .meeting)
        #expect(EventKind.guess(title: "Lunch", hasGuests: true) == .meal)
    }

    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()
    /// Monday 2 March 2026.
    private func at(_ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 3, day: 2, hour: hour, minute: minute))!
    }
    private func activity(_ events: [DayEvent], _ date: Date, moving: Movement = .none) -> Activity {
        var day = MyDay()
        day.events = events
        return day.activity(at: date, moving: moving, calendar: calendar)
    }

    @Test func theBagIsPackedTenMinutesBeforeClass() {
        let events = [DayEvent(start: at(18), end: at(19), kind: .lesson)]
        #expect(activity(events, at(17, 49)) == .hangingOut)
        #expect(activity(events, at(17, 50)) == .packing)
        #expect(activity(events, at(17, 59)) == .packing)
        #expect(activity(events, at(18)) == .inClass)
        #expect(activity(events, at(19)) == .hangingOut)
        // Really walking is truer than any plan.
        #expect(activity(events, at(17, 55), moving: .walking) == .walking)
    }

    @Test func classesRightAfterEachOther() {
        let events = [DayEvent(start: at(10), end: at(11), kind: .lesson), DayEvent(start: at(11, 5), end: at(12), kind: .lesson)]
        #expect(activity(events, at(10, 57)) == .inClass, "still sitting in the first one")
        #expect(activity(events, at(11, 2)) == .packing)
        #expect(activity(events, at(11, 5)) == .inClass)
    }

    @Test func theCalendarWinsOverTheUsualDayButIgnoredEventsDoNothing() {
        #expect(activity([DayEvent(start: at(10), end: at(11), kind: .meeting)], at(10, 30)) == .meeting)
        #expect(activity([DayEvent(start: at(10), end: at(11), kind: .nothing)], at(10, 30)) == .working)
        let overlap = [DayEvent(start: at(9), end: at(17), kind: .meeting), DayEvent(start: at(12), end: at(13), kind: .meal)]
        #expect(activity(overlap, at(12, 30)) == .eating)
        #expect(activity(overlap, at(14)) == .meeting)
    }

    @Test func theDayTravelsWithTheNewsAndIsKept() throws {
        var day = MyDay()
        day.sleep = 60
        day.drink = .chai
        day.events = [DayEvent(start: at(10), end: at(11), kind: .lesson)]
        let arrived = try #require(PhoneNews(PhoneNews(day: day, sent: .now).message))
        #expect(arrived.day == day)
        let store = UserDefaults(suiteName: "test-\(UUID().uuidString)")!
        day.save(to: store)
        #expect(MyDay.load(from: store) == day)
        // A day saved by an older version keeps what it had.
        let old = try JSONDecoder().decode(MyDay.self, from: Data(#"{"sleep":60,"drink":"tea"}"#.utf8))
        #expect(old.sleep == 60 && old.drink == .tea && old.wake == MyDay().wake && old.events.isEmpty)
    }

    @Test func theWatchFacePlansTheBagAndTheClass() {
        var day = MyDay()
        day.works = false
        day.events = [DayEvent(start: at(18), end: at(19), kind: .lesson)]
        let plan = FacePlan(from: at(17, 45), day: day, pick: nil, phone: nil, calendar: calendar)
        let packing = plan.steps.first { $0.scene.activity == .packing }, lesson = plan.steps.first { $0.scene.activity == .inClass }
        #expect(packing?.start == at(17, 50))
        #expect(lesson?.start == at(18))
    }

    /// A busy week has to fit in one message.
    @Test func aBusyWeekIsStillASmallMessage() throws {
        var day = MyDay()
        day.events = (0..<MyDay.mostEvents).map { DayEvent(start: at(8) + Double($0) * 3600, end: at(9) + Double($0) * 3600, kind: .meeting) }
        let data = try JSONEncoder().encode(day)
        #expect(data.count < 20_000)
    }

    @Test func onlyRealCalendarLinksAreAccepted() {
        let outlook = "https://outlook.office365.com/owa/calendar/abc%40school/def/calendar.ics"
        #expect(CalendarLink.read("  \(outlook)\n")?.absoluteString == outlook.replacingOccurrences(of: "https", with: "webcal"))
        #expect(CalendarLink.read("webcal://example.com/a.ics")?.scheme == "webcal")
        for wrong in ["", "hello", "https://example.com", "https://outlook.office365.com/owa/calendar/abc/calendar.html", "javascript:alert(1)", "tel:123"] {
            #expect(CalendarLink.read(wrong) == nil, "\(wrong)")
        }
    }
}
