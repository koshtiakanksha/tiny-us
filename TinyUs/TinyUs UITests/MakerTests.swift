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

    func testMoodAndSetup() {
        let app = open()
        let me = app.buttons["Your avatar"]
        me.tap()
        XCTAssertFalse((me.value as? String ?? "").isEmpty)
        app.buttons["My day"].tap()
        let setup = app.buttons["Scrolling and headphones"]
        while !setup.isHittable { app.swipeUp() }
        setup.tap()
        XCTAssertTrue(app.buttons["Try scrolling"].waitForExistence(timeout: 5) || app.buttons["Put the phone down"].exists)
        keepPicture("setup")
        app.buttons["Done"].tap()
        XCTAssertTrue(setup.waitForExistence(timeout: 5))
    }

    /// The app first puts three events in the simulator's real calendar.
    func testTheCalendarGuessesAndRemembersAFix() {
        let app = XCUIApplication()
        app.launchArguments = ["-run", "events"]
        app.launch()
        let home = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = home.buttons["Allow Full Access"].firstMatch
        if allow.waitForExistence(timeout: 5) { allow.tap() }
        app.buttons["My day"].tap()
        XCTAssertTrue(app.staticTexts["CSE 142"].waitForExistence(timeout: 10))
        keepPicture("day-top")
        // The class begins in 5 minutes.
        XCTAssertTrue(app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'Now: packing'")).firstMatch.exists)
        XCTAssertFalse(app.staticTexts["Trip"].exists, "a whole day is not an appointment")

        func menu(_ title: String, _ kind: String) -> XCUIElement {
            app.buttons.matching(NSPredicate(format: "label CONTAINS %@ AND (label CONTAINS %@ OR value CONTAINS %@)", title, kind, kind)).firstMatch
        }
        XCTAssertTrue(menu("Lunch with Sam", "Meal").exists, app.debugDescription)
        let pottery = menu("Pottery", "Ignore")
        XCTAssertTrue(pottery.exists)
        if !pottery.isHittable { app.swipeUp() }
        pottery.tap()
        app.buttons["Class"].firstMatch.tap()
        XCTAssertTrue(menu("Pottery", "Class").waitForExistence(timeout: 5))
        keepPicture("day-fixed")

        app.buttons["Calendars"].tap()
        XCTAssertTrue(app.switches.firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Birthdays"].exists || app.staticTexts["US Holidays"].exists, "they last all day")
        keepPicture("calendars")
        app.buttons["Add Google or Outlook"].tap()
        let field = app.textFields["Paste the ICS link"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        keepPicture("calendars-add")
        while !field.isHittable { app.swipeUp() }
        field.tap()
        field.typeText("hello\n")
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'That isn'")).firstMatch.waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()
        app.buttons["Done"].tap()

        app.launchArguments = []
        app.terminate()
        app.launch()
        app.buttons["My day"].tap()
        XCTAssertTrue(menu("Pottery", "Class").waitForExistence(timeout: 5), "the fix is remembered")
        app.swipeUp()
        app.swipeUp()
        keepPicture("day-bottom")
    }
}
