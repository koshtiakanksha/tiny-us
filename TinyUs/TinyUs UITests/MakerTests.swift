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

    /// Follows the same taps the screen asks for.
    func testTheButtonsGoToCalendarAndToSettings() {
        let app = XCUIApplication()
        app.launchArguments = ["-run", "events"]
        app.launch()
        let allow = XCUIApplication(bundleIdentifier: "com.apple.springboard").buttons["Allow Full Access"].firstMatch
        if allow.waitForExistence(timeout: 3) { allow.tap() }
        app.buttons["My day"].tap()
        let calendars = app.buttons["Calendars"]
        XCTAssertTrue(calendars.waitForExistence(timeout: 10))
        calendars.tap()
        app.buttons["Something missing?"].tap()
        XCTAssertTrue(app.buttons["Open Calendar"].waitForExistence(timeout: 5))
        keepPicture("missing")

        app.buttons["Open Calendar"].tap()
        XCTAssertTrue(XCUIApplication(bundleIdentifier: "com.apple.mobilecal").wait(for: .runningForeground, timeout: 10))
        app.activate()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10))
        sleep(2)

        app.buttons["Open Settings"].tap()
        let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        XCTAssertTrue(settings.wait(for: .runningForeground, timeout: 10))
        func item(_ name: String) -> XCUIElement {
            settings.descendants(matching: .any).matching(NSPredicate(format: "label == %@", name)).firstMatch
        }
        // iOS opens the TinyUs page or the main page. The steps fit both.
        XCTAssertTrue(settings.staticTexts.firstMatch.waitForExistence(timeout: 30))
        sleep(2)
        keepPicture("settings-1")
        if !settings.staticTexts["General"].exists { settings.navigationBars.buttons.firstMatch.tap() }
        for _ in 0..<6 where settings.staticTexts["General"].exists || !item("Calendar").exists {
            if item("Apps").exists, item("Apps").isHittable { item("Apps").tap(); break }
            settings.swipeUp()
        }
        let calendar = item("Calendar")
        XCTAssertTrue(calendar.waitForExistence(timeout: 10))
        keepPicture("settings-2")
        calendar.tap()
        let accounts = settings.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Calendar Accounts'")).firstMatch
        XCTAssertTrue(accounts.waitForExistence(timeout: 5))
        keepPicture("settings-3")
    }
}
