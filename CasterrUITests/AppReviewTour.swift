import XCTest

/// A paced walk through the app for App Review's screen recording, made on a physical iPhone while the Mac records its
/// screen. It starts on the Home Screen and opens Casterr from its icon, as a person would, so the app runs with no
/// test flags and its real storage. Install the app fresh first, so the welcome screen shows. It runs only when the
/// test runner gets `APP_REVIEW_TOUR=1` (`TEST_RUNNER_APP_REVIEW_TOUR=1` on the xcodebuild line).
final class AppReviewTour: UITestCase {
    @MainActor
    func testTour() throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["APP_REVIEW_TOUR"] == "1", "only for the recording")
        continueAfterFailure = false

        // Launch from the Home Screen.
        XCUIDevice.shared.press(.home)
        rest(3)
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let icon = springboard.icons["Casterr"]
        // A fresh install lands on a later page, or only in the App Library. Swipe through the pages, then search.
        for _ in 0..<8 where !(icon.exists && icon.isHittable) {
            springboard.swipeLeft()
            rest(1)
        }
        if icon.exists && icon.isHittable {
            icon.tap()
        } else {
            springboard.swipeDown()
            rest(1)
            springboard.typeText("Casterr")
            rest(2)
            let result = springboard.icons["Casterr"]
            XCTAssertTrue(result.waitForExistence(timeout: 10), "no Casterr in Search")
            result.tap()
        }
        app = XCUIApplication()

        // Welcome, then follow a few popular shows, search, and star one.
        let start = app.buttons["Let's add some shows"]
        XCTAssertTrue(start.waitForExistence(timeout: 15))
        rest(3)
        start.tap()
        XCTAssertTrue(waitForTopShows())
        rest(2)
        let follow = app.buttons.matching(identifier: "subscribeButton")
        for index in 0..<3 {
            follow.element(boundBy: index).tap()
            rest(2)
            closeTip()
        }
        let search = app.searchFields.firstMatch
        search.tap()
        search.typeText("planet money")
        let star = app.buttons.matching(identifier: "starButton").firstMatch
        XCTAssertTrue(star.waitForExistence(timeout: 15))
        rest(2)
        star.tap()
        XCTAssertTrue(app.buttons["Unstar"].waitForExistence(timeout: 30))
        rest(3)
        app.buttons["Close"].tap()
        rest(1)
        app.buttons["Done"].tap()

        // The starred show's newest episode is in the Queue. Play it and open Now Playing.
        let queued = app.buttons.matching(identifier: "queueItem").firstMatch
        XCTAssertTrue(queued.waitForExistence(timeout: 30))
        rest(3)
        queued.playFromRow()
        XCTAssertTrue(app.buttons["miniPlayer"].waitForExistence(timeout: 15))
        rest(3)
        app.buttons["miniPlayer"].tap()
        rest(4)
        app.buttons["Bookmark"].firstMatch.tap()
        rest(5)
        app.buttons["speed"].tap()
        let slider = app.sliders["speedSlider"]
        XCTAssertTrue(slider.waitForExistence(timeout: 5))
        rest(2)
        slider.adjust(toNormalizedSliderPosition: 0.4)
        rest(2)
        closeSheet()
        rest(3)
        // Pull Now Playing down to close it.
        let top = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.15))
        top.press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95)))
        rest(2)

        // The Inbox: one episode to the Queue with a swipe right, one removed with a swipe left.
        let newRow = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Inbox · '")).firstMatch
        XCTAssertTrue(newRow.waitForExistence(timeout: 30))
        rest(2)
        newRow.tap()
        let card = app.buttons["inboxCard"]
        XCTAssertTrue(card.waitForExistence(timeout: 10))
        rest(2)
        closeTip()
        card.swipeRight()
        rest(3)
        if card.exists {
            card.swipeLeft()
            rest(3)
        }
        app.navigationBars.buttons.element(boundBy: 0).tap()
        rest(3)

        // Shows, a show page, and Settings.
        app.tabBars.buttons["Shows"].tap()
        rest(3)
        let show = app.buttons["Planet Money, NPR"]
        if show.waitForExistence(timeout: 5) {
            show.tap()
            rest(4)
            app.navigationBars.buttons.element(boundBy: 0).tap()
            rest(2)
        }
        app.tabBars.buttons["Queue"].tap()
        rest(2)
        app.buttons["Settings"].tap()
        rest(5)
        app.navigationBars.buttons.element(boundBy: 0).tap()
        rest(3)
    }

    /// Lets a just-in-time tip be read, then closes it, as a person would.
    @MainActor
    private func closeTip() {
        let dismiss = app.buttons["Dismiss tip"]
        guard dismiss.exists else { return }
        rest(2)
        dismiss.tap()
        rest(1)
    }

    /// A pause that gives the viewer time to see each step, as a person using the app would.
    private func rest(_ seconds: UInt32) {
        sleep(seconds)
    }
}
