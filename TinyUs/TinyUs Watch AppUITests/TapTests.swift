//
//  TapTests.swift
//  TinyUs Watch AppUITests
//
//  Opens the real app, taps her and turns the crown, like a hand would.
//

import XCTest

@MainActor
final class TapTests: XCTestCase {
    private func open(startingWith activity: String? = nil, hint: Bool = false) -> XCUIElement {
        let app = XCUIApplication()
        // "-activity walking" makes the app start as if walking was saved.
        if let activity { app.launchArguments = ["-activity", activity, "-keepsActivity", "YES"] }
        app.launchArguments += ["-hasSeenCrownHint", hint ? "NO" : "YES"]
        app.launch()
        let her = app.buttons["Your tiny character"]
        XCTAssertTrue(her.waitForExistence(timeout: 10))
        return her
    }

    private func value(_ her: XCUIElement) -> String { her.value as? String ?? "" }

    func testTappingShowsAll8MoodsThenGoesBack() {
        let her = open(startingWith: "walking")
        XCTAssertEqual(value(her), "walking")

        var seen: [String] = []
        for _ in 0..<8 {
            her.tap()
            seen.append(value(her))
        }
        XCTAssertEqual(Set(seen).count, 8, "saw \(seen)")
        XCTAssertFalse(seen.contains("walking"))
        let back = expectation(for: NSPredicate(format: "value == 'walking'"), evaluatedWith: her)
        wait(for: [back], timeout: 10)
    }

    func testTheCrownPicksAnActivityAndSheRemembers() {
        let her = open(startingWith: "breathing")
        XCTAssertEqual(value(her), "breathing")

        // One full turn is more than enough to reach the last one.
        XCUIDevice.shared.rotateDigitalCrown(delta: 1.5)
        XCTAssertEqual(value(her), "studying")

        // Wait for it to be saved, then open the app again.
        Thread.sleep(forTimeInterval: 2)
        XCUIApplication().terminate()
        XCTAssertEqual(value(open()), "studying")

        // Back to the middle: her own day, and that is remembered too.
        her.swipeDown()
        XCTAssertFalse(["breathing", "studying"].contains(value(her)), value(her))
        Thread.sleep(forTimeInterval: 2)
        XCUIApplication().terminate()
        XCTAssertFalse(["breathing", "studying"].contains(value(open())))
    }

    func testScrollingAndHeadphonesFromTheIPhone() {
        let app = XCUIApplication()
        app.launchArguments = ["-activity", "walking", "-keepsActivity", "YES", "-hasSeenCrownHint", "YES", "-testNews", "scrolling+headphones"]
        app.launch()
        let her = app.buttons["Your tiny character"]
        XCTAssertTrue(her.waitForExistence(timeout: 5))
        let both = NSPredicate(format: "value == %@", "scrolling, with headphones")
        wait(for: [expectation(for: both, evaluatedWith: her)], timeout: 5)
    }

    func testSwipingChangesTheActivityLikeTheCrown() {
        let her = open(startingWith: "walking")
        her.swipeUp()
        XCTAssertEqual(value(her), "studying")
        // Already at the last one, so nothing happens.
        her.swipeUp()
        XCTAssertEqual(value(her), "studying")
        her.swipeDown()
        XCTAssertFalse(["breathing", "studying"].contains(value(her)), value(her))
        her.swipeDown()
        XCTAssertEqual(value(her), "breathing")
        // The crown carries on from where the swipes ended.
        XCUIDevice.shared.rotateDigitalCrown(delta: 1.5)
        XCTAssertEqual(value(her), "studying")
    }

    func testTheHintLeavesOnceSheIsUsed() {
        let her = open(startingWith: "walking", hint: true)
        let hint = XCUIApplication().staticTexts["Turn the crown"]
        XCTAssertTrue(hint.exists)
        her.swipeUp()
        XCTAssertTrue(hint.waitForNonExistence(timeout: 3))

        // Seen once, so it stays away next time.
        XCUIApplication().terminate()
        let app = XCUIApplication()
        app.launchArguments = []
        app.launch()
        XCTAssertTrue(app.buttons["Your tiny character"].waitForExistence(timeout: 10))
        XCTAssertFalse(hint.exists)
    }

    func testBothWaysToBreatheStartAndStopEasily() {
        let her = open(startingWith: "breathing")
        let app = XCUIApplication()

        /// Every choice must be big enough to hit easily.
        func big(_ name: String) -> XCUIElement {
            let button = app.buttons[name]
            XCTAssertTrue(button.waitForExistence(timeout: 3), name)
            XCTAssertGreaterThanOrEqual(button.frame.height, 40)
            XCTAssertGreaterThan(button.frame.width, 130)
            return button
        }

        for (way, second) in [("Box breath", "hold"), ("Long breath out", "breathe out")] {
            app.buttons["Breathe with her"].tap()
            big(way).tap()
            _ = (big("3 minutes"), big("5 minutes"))
            big("1 minute").tap()
            XCTAssertTrue(app.buttons["breathe in"].waitForExistence(timeout: 8))
            XCTAssertTrue(app.buttons[second].waitForExistence(timeout: 6))
            app.buttons[second].tap()
            XCTAssertTrue(her.waitForExistence(timeout: 3))
            XCTAssertEqual(value(her), "breathing")
        }
    }

    func testFiveFourThreeTwoOne() {
        let her = open(startingWith: "breathing")
        let app = XCUIApplication()
        func begin() {
            app.buttons["Breathe with her"].tap()
            XCTAssertTrue(app.buttons["5-4-3-2-1"].waitForExistence(timeout: 3))
            XCTAssertGreaterThanOrEqual(app.buttons["5-4-3-2-1"].frame.height, 40)
            app.buttons["5-4-3-2-1"].tap()
        }

        begin()
        for line in ["5 things you can see", "4 things you can touch", "3 things you can hear", "2 things you can smell", "1 thing you can taste"] {
            XCTAssertTrue(app.buttons[line].waitForExistence(timeout: 3), line)
            app.buttons[line].tap()
        }
        XCTAssertTrue(app.buttons["You're right here. So am I."].waitForExistence(timeout: 3))
        // It leaves by itself.
        XCTAssertTrue(her.waitForExistence(timeout: 12))

        // And stopping early is fine.
        begin()
        app.buttons["5 things you can see"].tap()
        app.buttons["Back"].tap()
        XCTAssertTrue(her.waitForExistence(timeout: 3))
    }

    /// The watch asks this once, the first time a timer starts.
    private func allowNotificationsIfAsked() {
        let allow = XCUIApplication(bundleIdentifier: "com.apple.Carousel").buttons["Allow"]
        if allow.waitForExistence(timeout: 3) { allow.tap() }
    }

    func testStudyingTogether() {
        let her = open(startingWith: "studying")
        let app = XCUIApplication()

        // Start, close the app, open it again: she is still studying.
        app.buttons["Study with her"].tap()
        for choice in ["15 minutes", "25 minutes", "50 minutes"] {
            XCTAssertTrue(app.buttons[choice].waitForExistence(timeout: 3), choice)
            XCTAssertGreaterThanOrEqual(app.buttons[choice].frame.height, 40)
        }
        app.buttons["25 minutes"].tap()
        allowNotificationsIfAsked()
        XCTAssertTrue(app.staticTexts["25 min left"].waitForExistence(timeout: 5))
        app.terminate()
        app.launch()
        XCTAssertTrue(app.staticTexts["25 min left"].waitForExistence(timeout: 10))

        // Stopping early is fine.
        app.buttons["I'm done"].tap()
        XCTAssertTrue(app.buttons["I'm done"].waitForNonExistence(timeout: 3))
        XCTAssertTrue(her.waitForExistence(timeout: 14))

        // And one that runs to its end, with very short minutes.
        app.terminate()
        app.launchArguments = ["-activity", "studying", "-keepsActivity", "YES", "-hasSeenCrownHint", "YES", "-testMinute", "0.6"]
        app.launch()
        XCTAssertTrue(app.buttons["Study with her"].waitForExistence(timeout: 10))
        app.buttons["Study with her"].tap()
        app.buttons["15 minutes"].tap()
        XCTAssertTrue(app.buttons["15 minutes. Stretch if you like."].waitForExistence(timeout: 14))
        XCTAssertTrue(her.waitForExistence(timeout: 14))
    }

    func testAThoughtIsSavedAtNightAndComesBackInTheMorning() {
        let app = XCUIApplication()
        let night = ["-activity", "resting", "-keepsActivity", "YES", "-hasSeenCrownHint", "YES"]
        func reopen(_ arguments: [String]) {
            app.terminate()
            app.launchArguments = arguments
            app.launch()
        }

        // Let go of anything an earlier, broken run left behind.
        reopen(night + ["-testMorning", "YES"])
        while app.buttons["Got it"].waitForExistence(timeout: 3) { app.buttons["Got it"].tap() }

        reopen(night)
        app.buttons["Sleep"].tap()
        let save = app.buttons["Save a thought"]
        for thought in ["Call the dentist", "Water the plants"] {
            XCTAssertTrue(save.waitForExistence(timeout: 6))
            if thought == "Water the plants" {
                // In the dark, the first touch only wakes the screen.
                Thread.sleep(forTimeInterval: 12)
                save.tap()
                XCTAssertFalse(app.buttons["Done"].waitForExistence(timeout: 2))
            }
            save.tap()
            XCTAssertTrue(app.buttons["Done"].waitForExistence(timeout: 5))
            app.typeText(thought)
            app.buttons["Done"].tap()
            XCTAssertTrue(app.staticTexts["Got it. It's safe\ntill morning."].waitForExistence(timeout: 4))
        }

        // Still night: she keeps quiet about them.
        reopen(night)
        XCTAssertTrue(app.buttons["Sleep"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.staticTexts["Call the dentist"].exists)

        reopen(night + ["-testMorning", "YES"])
        for thought in ["Call the dentist", "Water the plants"] {
            XCTAssertTrue(app.staticTexts[thought].waitForExistence(timeout: 10), thought)
            app.buttons["Got it"].tap()
        }
        XCTAssertTrue(app.buttons["Sleep"].waitForExistence(timeout: 5))

        // Gone for good.
        reopen(night + ["-testMorning", "YES"])
        XCTAssertTrue(app.buttons["Sleep"].waitForExistence(timeout: 10))
    }

    func testTouchAndHoldSwitchesBetweenStickersAndAvatar() {
        let her = open(startingWith: "eating")
        let avatar = her.screenshot().pngRepresentation
        her.press(forDuration: 1.2)
        Thread.sleep(forTimeInterval: 5)
        XCTAssertEqual(value(her), "eating", "a long touch must not also show a mood")
        let sticker = her.screenshot().pngRepresentation
        XCTAssertNotEqual(avatar, sticker)
        // The still sticker does not move. The avatar does.
        Thread.sleep(forTimeInterval: 1)
        XCTAssertEqual(sticker, her.screenshot().pngRepresentation)
        her.press(forDuration: 1.2)
        Thread.sleep(forTimeInterval: 1)
        let one = her.screenshot().pngRepresentation
        Thread.sleep(forTimeInterval: 1)
        XCTAssertNotEqual(one, her.screenshot().pngRepresentation, "the avatar should move")
    }

    /// You must always be able to leave, and the crown must work afterwards.
    func testLeavingTheSleepScreen() {
        let her = open(startingWith: "resting")
        let app = XCUIApplication()
        for isDark in [false, true] {
            app.buttons["Sleep"].tap()
            XCTAssertTrue(app.buttons["Back"].waitForExistence(timeout: 3))
            if isDark {
                Thread.sleep(forTimeInterval: 12)
                app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4)).tap()
                XCTAssertTrue(app.buttons["Back"].waitForExistence(timeout: 3))
            }
            app.buttons["Back"].tap()
            XCTAssertTrue(her.waitForExistence(timeout: 3), "stuck in the sleep screen")
        }
        XCUIDevice.shared.rotateDigitalCrown(delta: -0.25)
        XCTAssertNotEqual(value(her), "resting", "the crown no longer works")
    }

    func testChangingYourMindGoesBackOneStepAtATime() {
        let her = open(startingWith: "breathing")
        let app = XCUIApplication()
        app.buttons["Breathe with her"].tap()
        app.buttons["Long breath out"].tap()
        XCTAssertTrue(app.buttons["1 minute"].waitForExistence(timeout: 3))
        app.buttons["Back"].tap()
        XCTAssertTrue(app.buttons["Box breath"].waitForExistence(timeout: 3))
        app.buttons["Back"].tap()
        XCTAssertTrue(her.waitForExistence(timeout: 3))
    }
}
