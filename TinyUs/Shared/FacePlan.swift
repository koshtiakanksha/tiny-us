//
//  FacePlan.swift
//  Shared by the watch app and the watch face widget
//
//  The watch face can't run all day. Instead we hand it a plan: which picture to
//  show from which moment on. A new plan is made when something changes.
//

import Foundation

/// Everything one picture on the watch face depends on.
struct FaceScene: Hashable {
    var activity: Activity
    var moment: Moment?
    var usesStickers = false
    var hasHeadphones = false
}

struct FacePlan {
    struct Step: Equatable {
        var start: Date
        var scene: FaceScene
    }

    /// Few pictures at a time: the watch draws all of them before it shows the
    /// first, and gives a widget little memory.
    static let mostSteps = 6
    static let length: TimeInterval = 6 * 3600
    /// While she hangs out, she does something else this often.
    static let momentTime: TimeInterval = 20 * 60

    private(set) var steps: [Step] = []
    /// When the watch should ask for the next plan.
    private(set) var end: Date

    init(
        from now: Date, day: MyDay, pick: ActivityStore.Pick?, phone: PhoneNews?,
        usesStickers: Bool = false, calendar: Calendar = .current
    ) {
        end = now + Self.length
        var time = now
        while time < end {
            let activity = day.activity(at: time, phone: phone, pick: pick?.isOver(at: time) == false ? pick : nil, calendar: calendar)
            let scene = FaceScene(
                activity: activity, moment: activity == .hangingOut ? Self.moment(at: time) : nil,
                usesStickers: usesStickers, hasHeadphones: phone?.hasHeadphones ?? false
            )
            if scene != steps.last?.scene {
                guard steps.count < Self.mostSteps else {
                    end = time
                    break
                }
                steps.append(Step(start: time, scene: scene))
            }
            // On to the next whole minute.
            time = Date(timeIntervalSinceReferenceDate: (time.timeIntervalSinceReferenceDate / 60).rounded(.down) * 60 + 60)
        }
    }

    /// What is saved right now. The app and the watch face read the same.
    static func current(at now: Date = .now) -> FacePlan {
        let store = ActivityStore()
        return FacePlan(from: now, day: .load(), pick: store.pick(at: now), phone: .load(from: store.defaults), usesStickers: store.usesStickers)
    }

    /// Depends only on the time, so a new plan doesn't change her for no reason.
    /// Never the same twice in a row. Nil is simply hanging out.
    static func moment(at time: Date) -> Moment? {
        let all: [Moment?] = [nil] + Moment.allCases
        let turn = Int(time.timeIntervalSinceReferenceDate / momentTime)
        return all[turn * 3 % all.count]
    }
}
