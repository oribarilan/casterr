import XCTest

final class QueueTests: UITestCase {
    /// Remove on the playing episode starts the next one; Played on a paused one unloads it.
    @MainActor
    func testDoneWithTheLoadedEpisode() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES",
        ]
        app.launch()

        app.tabBars.buttons["Shows"].tap()
        follow([feed])
        app.buttons["Planet Money, NPR"].tap()
        queue(2)
        app.tabBars.buttons["Queue"].tap()
        let rows = app.buttons.matching(identifier: "queueItem")
        XCTAssertTrue(rows.firstMatch.waitForExistence(timeout: 5))
        rows.firstMatch.playFromRow()
        let playing = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Playing'")).firstMatch
        XCTAssertTrue(playing.waitForExistence(timeout: 15), "playback didn't start")

        // Remove the playing episode: the next one takes its place and plays.
        rows.firstMatch.swipeLeft()
        app.buttons["Remove"].tap()
        XCTAssertTrue(rows.element(boundBy: 1).waitForNonExistence(timeout: 5), "the row stayed")
        XCTAssertTrue(playing.waitForExistence(timeout: 15), "the next episode didn't start")
        XCTAssertEqual(rows.count, 1)

        // Pause, then Played: nothing is loaded and the mini player leaves.
        app.buttons["Pause"].tap()
        XCTAssertTrue(
            app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Paused'")).firstMatch.waitForExistence(
                timeout: 5))
        rows.firstMatch.tap()
        app.buttons["Played"].tap()
        XCTAssertTrue(rows.firstMatch.waitForNonExistence(timeout: 5), "the row stayed")
        XCTAssertTrue(app.buttons["miniPlayer"].waitForNonExistence(timeout: 5), "the episode stayed loaded")
    }
}
