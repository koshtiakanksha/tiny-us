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
        if let activity { app.launchArguments = ["-activity", activity] }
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
        let her = open(startingWith: "studying")
        XCTAssertEqual(value(her), "studying")

        // One full turn is more than enough to reach the last one.
        XCUIDevice.shared.rotateDigitalCrown(delta: 1.5)
        XCTAssertEqual(value(her), "breathing")

        // Go back a little, wait for it to be saved, then open the app again.
        XCUIDevice.shared.rotateDigitalCrown(delta: -0.25)
        let picked = value(her)
        // "resting" is what a new install shows, so it wouldn't prove anything.
        XCTAssertFalse(["breathing", "resting"].contains(picked), "picked \(picked)")
        Thread.sleep(forTimeInterval: 2)
        XCUIApplication().terminate()
        XCTAssertEqual(value(open()), picked)
    }

    func testSwipingChangesTheActivityLikeTheCrown() {
        let her = open(startingWith: "walking")
        her.swipeUp()
        XCTAssertEqual(value(her), "resting")
        her.swipeDown()
        her.swipeDown()
        XCTAssertEqual(value(her), "studying")
        // Already at the first one, so nothing happens.
        her.swipeDown()
        XCTAssertEqual(value(her), "studying")
        // The crown carries on from where the swipes ended.
        XCUIDevice.shared.rotateDigitalCrown(delta: 0.25)
        XCTAssertEqual(value(her), "walking")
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

    func testBreathingStartsWithOneTapAndStopsWithOneTap() {
        let her = open(startingWith: "breathing")
        let app = XCUIApplication()
        let breathe = app.buttons["Breathe with her"]
        breathe.tap()

        // Every choice must be big enough to hit easily.
        for choice in ["1 minute", "3 minutes", "5 minutes"] {
            let button = app.buttons[choice]
            XCTAssertTrue(button.waitForExistence(timeout: 3))
            XCTAssertGreaterThanOrEqual(button.frame.height, 40)
            XCTAssertGreaterThan(button.frame.width, 130)
        }

        // Changing your mind is fine.
        app.buttons["Back"].tap()
        XCTAssertTrue(her.waitForExistence(timeout: 3))

        breathe.tap()
        XCTAssertTrue(app.buttons["1 minute"].waitForExistence(timeout: 3))
        app.buttons["1 minute"].tap()
        let line = app.buttons["breathe in"]
        XCTAssertTrue(line.waitForExistence(timeout: 8))
        XCTAssertTrue(app.buttons["hold"].waitForExistence(timeout: 6))
        app.buttons["hold"].tap()
        XCTAssertTrue(her.waitForExistence(timeout: 3))
        XCTAssertEqual(value(her), "breathing")
    }
}
