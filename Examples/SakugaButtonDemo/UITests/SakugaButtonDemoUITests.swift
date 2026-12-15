import XCTest

final class SakugaButtonDemoUITests: XCTestCase {
    func testCheckboxChecksAndUnchecks() {
        let app = XCUIApplication()
        app.launchArguments = ["--show-checkbox"]
        app.launch()

        let checkbox = app.buttons["Accept the mission"]
        XCTAssertTrue(checkbox.waitForExistence(timeout: 10), app.debugDescription)
        XCTAssertEqual(checkbox.value as? String, "Unchecked")
        checkbox.tap()
        XCTAssertEqual(checkbox.value as? String, "Checked")
        Thread.sleep(forTimeInterval: 0.3)
        let checked = XCTAttachment(screenshot: app.screenshot())
        checked.name = "SakugaCheckbox-checked"
        checked.lifetime = .keepAlways
        add(checked)

        checkbox.tap()
        XCTAssertEqual(checkbox.value as? String, "Unchecked")
        let unchecked = XCTAttachment(screenshot: app.screenshot())
        unchecked.name = "SakugaCheckbox-unchecked"
        unchecked.lifetime = .keepAlways
        add(unchecked)
    }

    func testToggleFlipsAndShowsReferenceArtwork() {
        let app = XCUIApplication()
        app.launchArguments = ["--show-toggle"]
        app.launch()
        let toggle = app.buttons["Enable effects"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 10), app.debugDescription)
        XCTAssertEqual(toggle.value as? String, "On")
        let idle = XCTAttachment(screenshot: app.screenshot())
        idle.name = "SakugaToggle-idle"
        idle.lifetime = .keepAlways
        add(idle)
        toggle.tap()
        XCTAssertEqual(toggle.value as? String, "Off")
        let flipped = XCTAttachment(screenshot: app.screenshot())
        flipped.name = "SakugaToggle-flipped"
        flipped.lifetime = .keepAlways
        add(flipped)
    }

    func testConfirmButtonRunsAction() {
        let app = XCUIApplication()
        app.launch()

        let confirmButton = app.buttons["Confirm"]
        XCTAssertTrue(confirmButton.waitForExistence(timeout: 10))
        confirmButton.tap()

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "SakugaButton-immediate-post-tap"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        let updatedCounter = app.staticTexts.matching(
            NSPredicate(format: "label CONTAINS %@ AND label CONTAINS %@", "BUTTON ACTIVATIONS", "1")
        ).firstMatch
        XCTAssertTrue(updatedCounter.waitForExistence(timeout: 5), app.debugDescription)
    }
}
