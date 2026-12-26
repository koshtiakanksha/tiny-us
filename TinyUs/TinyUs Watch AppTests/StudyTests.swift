//
//  StudyTests.swift
//  TinyUs Watch AppTests
//

import SwiftUI
import Testing
@testable import TinyUs_Watch_App

private final class PretendNotice: EndNotice {
    var whenItArrivesInTheApp: () -> Void = {}
    var scheduled: [StudySession] = []
    var cancels = 0
    func schedule(for session: StudySession) { scheduled.append(session) }
    func cancel() { cancels += 1 }
}

private final class Count { var taps = 0; var isInFront = true }

struct StudyTests {
    private func notebook() -> UserDefaults { UserDefaults(suiteName: "test-\(UUID().uuidString)")! }

    private func timer(_ defaults: UserDefaults, _ notice: PretendNotice, _ count: Count) -> StudyTimer {
        StudyTimer(defaults: defaults, notice: notice, isInFront: { count.isInFront }, tap: { count.taps += 1 })
    }

    private func save(_ minutes: Int, endedAgo: TimeInterval, in defaults: UserDefaults) {
        let end = Date.now - endedAgo
        let session = StudySession(minutes: minutes, start: end - Double(minutes) * 60, end: end)
        defaults.set(try! JSONEncoder().encode(session), forKey: "studySession")
    }

    @Test(arguments: [15, 25, 50])
    func theTimeLeftIsRight(minutes: Int) {
        let start = Date.now
        let session = StudySession(minutes: minutes, start: start, end: start + Double(minutes) * 60)
        #expect(session.minutesLeft(at: start) == minutes)
        #expect(session.minutesLeft(at: start + 61) == minutes - 1)
        #expect(session.minutesLeft(at: session.end - 30) == 1)
        #expect(session.progress(at: start + Double(minutes) * 30) == 0.5)
    }

    @Test func oneSoftTapAtTheEndWhenTheAppIsOpen() async throws {
        let notice = PretendNotice(), count = Count()
        let study = timer(notebook(), notice, count)
        study.start(minutes: 15, minute: 0.02)
        #expect(notice.scheduled.count == 1)
        for _ in 0..<300 where count.taps == 0 { try await Task.sleep(for: .milliseconds(10)) }
        #expect(study.phase == .finished(kindLine: "15 minutes.\nStretch if you like."))
        // The notification may arrive at the same time. Still only one tap.
        notice.whenItArrivesInTheApp()
        #expect(count.taps == 1 && notice.cancels == 1)
    }

    @Test func theNotificationDoesItWhenTheAppIsAway() async throws {
        let notice = PretendNotice(), count = Count()
        count.isInFront = false
        let study = timer(notebook(), notice, count)
        study.start(minutes: 15, minute: 0.01)
        try await Task.sleep(for: .milliseconds(500))
        #expect(count.taps == 0 && notice.cancels == 0, "the notification must be left alone")
        study.catchUp()
        #expect(study.phase == .finished(kindLine: "15 minutes.\nStretch if you like."))
        #expect(count.taps == 0, "no second tap when coming back")
    }

    @Test func closingTheAppDoesNotLoseIt() {
        let defaults = notebook()
        timer(defaults, PretendNotice(), Count()).start(minutes: 25)
        guard case .running(let session) = timer(defaults, PretendNotice(), Count()).phase else {
            Issue.record("it forgot")
            return
        }
        #expect(session.minutes == 25 && session.minutesLeft(at: .now) == 25)
    }

    @Test func oldNewsIsNotShown() {
        let defaults = notebook()
        save(25, endedAgo: 600, in: defaults)
        #expect(timer(defaults, PretendNotice(), Count()).phase == .finished(kindLine: "25 minutes.\nStretch if you like."))
        save(25, endedAgo: 7200, in: defaults)
        #expect(timer(defaults, PretendNotice(), Count()).phase == .idle)
    }

    @Test func stoppingEarlyIsKindAndFinal() async throws {
        let defaults = notebook(), notice = PretendNotice(), count = Count()
        let study = timer(defaults, notice, count)
        study.start(minutes: 15, minute: 0.02)
        study.stopEarly()
        guard case .finished(let line) = study.phase else { Issue.record("still running"); return }
        #expect(StudyTimer.stoppedLines.contains(line) && !line.contains(where: \.isNumber))
        #expect(notice.cancels == 1)
        try await Task.sleep(for: .milliseconds(500))
        #expect(count.taps == 0)
        #expect(timer(defaults, PretendNotice(), Count()).phase == .idle)
    }

    @Test func neverMoreThanTheDailyLimit() {
        let budget = NoticeBudget(defaults: notebook())
        let noon = Calendar.current.startOfDay(for: .now) + 43_200
        for number in 0..<NoticeBudget.mostPerDay {
            #expect(budget.take(for: noon + Double(number) * 60))
        }
        #expect(!budget.take(for: noon + 3000))
        // A cancelled one doesn't count, and tomorrow is a new day.
        budget.giveBack(noon + 60)
        #expect(budget.take(for: noon + 3000) && !budget.take(for: noon + 3060))
        #expect(budget.take(for: noon + 86_400))
        #expect(!budget.take(for: noon + 3120), "tomorrow's must not make room today")
    }

    @Test func wristDownShowsNothing() throws {
        let study = timer(notebook(), PretendNotice(), Count())
        study.start(minutes: 25)
        func picture(isAwake: Bool) throws -> Data {
            let view = ZStack {
                Color.night
                StudyView(timer: study, player: Player(store: ActivityStore(defaults: notebook())), isAwake: isAwake)
            }
            .frame(width: 187, height: 223)
            return try #require(ImageRenderer(content: view).uiImage?.pngData())
        }
        let empty = try #require(ImageRenderer(content: Color.night.frame(width: 187, height: 223)).uiImage?.pngData())
        #expect(try picture(isAwake: true) != empty)
        #expect(try picture(isAwake: false) == empty)
    }
}
