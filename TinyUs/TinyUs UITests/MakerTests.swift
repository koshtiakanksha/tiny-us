//
//  MakerTests.swift
//  TinyUs UITests
//
//  Opens the real iPhone app and makes an avatar, like a hand would.
//

import XCTest

@MainActor
final class MakerTests: XCTestCase {
    private func open() -> XCUIApplication {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.buttons["Your avatar"].waitForExistence(timeout: 10))
        return app
    }

    private func keepPicture(_ name: String) {
        let picture = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        picture.name = name
        picture.lifetime = .keepAlways
        add(picture)
    }

    func testMakingBothAndTheyAreStillThereNextTime() {
        var app = open()
        app.buttons["Male"].tap()
        app.buttons["Hair"].tap()
        app.buttons["Hair, Bald"].tap()
        XCTAssertTrue(app.buttons["Hair, Bald"].isSelected)
        keepPicture("male-hair")

        app.buttons["Female"].tap()
        XCTAssertFalse(app.buttons["Hair, Bald"].exists, "each body has its own choices")
        app.buttons["Hair, Bun"].tap()
        app.buttons["Hair colour 6"].tap()
        keepPicture("female-hair")
        app.buttons["Face"].tap()
        app.buttons["Skin 4"].tap()
        keepPicture("female-face")
        app.buttons["Clothes"].tap()
        app.buttons["Clothes, Kurta"].tap()
        keepPicture("female-clothes")

        app.terminate()
        app = open()
        XCTAssertTrue(app.buttons["Female"].isSelected)
        XCTAssertTrue(app.buttons["Skin 4"].isSelected)
        app.buttons["Hair"].tap()
        XCTAssertTrue(app.buttons["Hair, Bun"].isSelected)
        app.buttons["Male"].tap()
        XCTAssertTrue(app.buttons["Hair, Bald"].isSelected)
    }

    func testPickingHairTakesAHeadscarfOff() {
        let app = open()
        app.buttons["Female"].tap()
        app.buttons["Extras"].tap()
        app.buttons["Headwear, Headscarf"].tap()
        XCTAssertTrue(app.buttons["Headwear, Headscarf"].isSelected)
        keepPicture("extras")
        app.buttons["Hair"].tap()
        app.buttons["Hair, Bob"].tap()
        app.buttons["Extras"].tap()
        XCTAssertTrue(app.buttons["Headwear, None"].isSelected)
    }

    func testMoodSurpriseAndSetup() {
        let app = open()
        let me = app.buttons["Your avatar"]
        me.tap()
        XCTAssertFalse((me.value as? String ?? "").isEmpty)
        app.buttons["Surprise me"].tap()
        XCTAssertTrue((me.value as? String ?? "").isEmpty)
        app.buttons["Scrolling and headphones"].tap()
        XCTAssertTrue(app.buttons["Try scrolling"].waitForExistence(timeout: 5) || app.buttons["Put the phone down"].exists)
        keepPicture("setup")
        app.buttons["Done"].tap()
        XCTAssertTrue(me.waitForExistence(timeout: 5))
    }
}
