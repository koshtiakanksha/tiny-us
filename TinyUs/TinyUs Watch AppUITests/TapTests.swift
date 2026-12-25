//
//  TapTests.swift
//  TinyUs Watch AppUITests
//
//  Opens the real app, taps her and turns the crown, like a hand would.
//

import XCTest

@MainActor
final class TapTests: XCTestCase {
    private func open(startingWith activity: String? = nil) -> XCUIElement {
        let app = XCUIApplication()
        // "-activity walking" makes the app start as if walking was saved.
        if let activity { app.launchArguments = ["-activity", activity] }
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
}
