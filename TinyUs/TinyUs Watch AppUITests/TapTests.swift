//
//  TapTests.swift
//  TinyUs Watch AppUITests
//
//  Opens the real app and taps her, like a finger would.
//

import XCTest

final class TapTests: XCTestCase {
    @MainActor
    func testTappingShowsAll8Moods() {
        let app = XCUIApplication()
        app.launch()
        let her = app.buttons["Your tiny character"]
        XCTAssertTrue(her.waitForExistence(timeout: 10))

        // She greets you, then rests.
        let resting = NSPredicate(format: "value == 'resting'")
        wait(for: [expectation(for: resting, evaluatedWith: her)], timeout: 10)

        var seen: [String] = []
        for _ in 0..<8 {
            her.tap()
            seen.append(her.value as? String ?? "")
        }
        XCTAssertEqual(Set(seen).count, 8, "saw \(seen)")
        XCTAssertFalse(seen.contains("resting"))
        wait(for: [expectation(for: resting, evaluatedWith: her)], timeout: 10)
    }
}
