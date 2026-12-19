import XCTest

final class UnfollowTests: UITestCase {
    /// Unfollow and Remove takes the show's queued episodes out of the Queue, from a Shows tile and from the show page.
    @MainActor
    func testUnfollowAndRemove() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES",
        ]
        app.launch()

        app.tabBars.buttons["Shows"].tap()
        follow([feed, indicatorFeed])

        // From a tile: queue 2 Planet Money episodes, then unfollow and remove them.
        let tile = app.buttons["Planet Money, NPR"]
        XCTAssertTrue(tile.waitForExistence(timeout: 30))
        tile.tap()
        queue(2)
        app.navigationBars.buttons.element(boundBy: 0).tap()
        tile.press(forDuration: 1.2)
        app.buttons["Unfollow"].tap()
        XCTAssertTrue(app.staticTexts["2 of its episodes are in your Queue."].waitForExistence(timeout: 5))
        snapshot("27 Unfollow And Remove")
        app.buttons["Unfollow and Remove"].tap()
        XCTAssertTrue(tile.waitForNonExistence(timeout: 5), "Unfollow didn't remove the tile")
        assertQueueEmpty()

        // From the show page: one queued episode, and the question says so.
        app.tabBars.buttons["Shows"].tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'The Indicator'")).firstMatch.tap()
        queue(1)
        // Queuing can scroll the header, with Follow, out of view.
        let follow = app.buttons["followShow"]
        for _ in 0..<3 where !follow.exists { app.swipeDown() }
        follow.tap()
        XCTAssertTrue(app.staticTexts["1 of its episodes is in your Queue."].waitForExistence(timeout: 5))
        app.buttons["Unfollow and Remove"].tap()
        XCTAssertTrue(app.buttons["Follow"].waitForExistence(timeout: 5), "the page lost Follow after unfollowing")
        assertQueueEmpty()
    }

    @MainActor
    private func assertQueueEmpty() {
        app.tabBars.buttons["Queue"].tap()
        XCTAssertTrue(
            app.buttons.matching(identifier: "queueItem").firstMatch.waitForNonExistence(timeout: 5),
            "the show's episodes stayed in the Queue")
    }
}
