import XCTest

final class LongPressTests: UITestCase {
    /// A long press on an episode row or the Inbox card opens a menu with the line's actions.
    @MainActor
    func testEpisodeMenus() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES",
        ]
        app.launch()

        app.tabBars.buttons["Shows"].tap()
        follow([feed, indicatorFeed, upFirstFeed])
        app.tabBars.buttons["Queue"].tap()
        let newRow = app.buttons["Inbox · 3 new"]
        XCTAssertTrue(newRow.waitForExistence(timeout: 30))
        newRow.tap()

        // An Inbox row's menu lists the line's actions in order.
        let row = app.buttons.matching(identifier: "inboxItem").element(boundBy: 0)
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.press(forDuration: 1.2)
        assertMenu(["Play", "Play Next", "Add to Queue", "Share", "Show", "Remove"])
        snapshot("20 Inbox Row Menu")
        closeMenu()

        // A still press on the card opens the same menu, and the card stays.
        let card = app.buttons["inboxCard"]
        let cardEpisode = card.label
        card.press(forDuration: 1.2)
        assertMenu(["Play", "Play Next", "Add to Queue", "Share", "Show", "Remove"])
        snapshot("21 Inbox Card Menu")
        closeMenu()
        XCTAssertEqual(card.label, cardEpisode, "the card flew off")
        XCTAssertFalse(app.buttons["rowPlay"].exists, "the press opened the line")

        // A menu action does what its button in the line does.
        row.press(forDuration: 1.2)
        app.buttons["Add to Queue"].tap()
        XCTAssertTrue(app.staticTexts["Also new · 1"].waitForExistence(timeout: 5))

        // A tap still opens the line, not the menu.
        card.tap()
        XCTAssertTrue(app.buttons["rowPlay"].waitForExistence(timeout: 5))
        card.tap()

        // A show page row's menu lists its line's actions.
        app.tabBars.buttons["Shows"].tap()
        app.buttons["Planet Money, NPR"].tap()
        let episode = app.buttons.matching(identifier: "episode").element(boundBy: 2)
        XCTAssertTrue(episode.waitForExistence(timeout: 5))
        // Scroll a little: the row starts under the floating up-next bar, which would take the press.
        let list = app.collectionViews.firstMatch
        list.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6))
            .press(forDuration: 0, thenDragTo: list.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.42)))
        episode.press(forDuration: 1.2)
        assertMenu(["Play", "Play Next", "Add to Queue", "Played", "Share"])
        snapshot("22 Show Page Row Menu")
        // Share in a menu opens the share sheet.
        app.buttons["Share"].tap()
        let copy = app.descendants(matching: .any)["Copy"].firstMatch
        XCTAssertTrue(copy.waitForExistence(timeout: 10), "Share didn't open the share sheet")
        snapshot("23 Share From Menu")
        // The sheet has no Close button: drag it down.
        copy.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
            .press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 1)))
        XCTAssertTrue(copy.waitForNonExistence(timeout: 5), "the share sheet stayed open")

        // A still press on a Queue row opens its menu too; dragging is checked in ShowsTests.
        app.tabBars.buttons["Queue"].tap()
        let queued = app.buttons.matching(identifier: "queueItem").element(boundBy: 0)
        XCTAssertTrue(queued.waitForExistence(timeout: 5))
        queued.press(forDuration: 1.2)
        assertMenu(["Play", "Played", "Share", "Show", "Remove"])
        snapshot("24 Queue Row Menu")
        closeMenu()
    }

    /// A long press on a Shows tile opens Star or Unstar, Share Show, and Unfollow, which asks first.
    @MainActor
    func testShowTileMenu() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES",
        ]
        app.launch()

        app.tabBars.buttons["Shows"].tap()
        follow([feed, indicatorFeed])
        let tile = app.buttons["Planet Money, NPR"]
        XCTAssertTrue(tile.waitForExistence(timeout: 30))

        // Star moves the tile under Starred.
        tile.press(forDuration: 1.2)
        assertMenu(["Star", "Share Show", "Unfollow"])
        snapshot("25 Show Tile Menu")
        app.buttons["Star"].tap()
        XCTAssertTrue(app.staticTexts["Starred"].waitForExistence(timeout: 5), "Star didn't move the tile")

        // Unstar moves it back.
        tile.press(forDuration: 1.2)
        assertMenu(["Unstar", "Share Show", "Unfollow"])
        app.buttons["Unstar"].tap()
        XCTAssertTrue(app.staticTexts["Starred"].waitForNonExistence(timeout: 5), "Unstar didn't move the tile back")

        // Unfollow asks first, and nothing changes until the listener confirms.
        tile.press(forDuration: 1.2)
        app.buttons["Unfollow"].tap()
        XCTAssertTrue(app.staticTexts["Episodes you queued stay in your Queue."].waitForExistence(timeout: 5))
        snapshot("26 Unfollow From Tile")
        XCTAssertTrue(tile.exists, "the show was unfollowed before the listener confirmed")
        app.buttons["Unfollow"].tap()
        XCTAssertTrue(tile.waitForNonExistence(timeout: 5), "Unfollow didn't remove the tile")
    }

    /// The open menu holds these items, top to bottom.
    @MainActor
    private func assertMenu(_ titles: [String], file: StaticString = #filePath, line: UInt = #line) {
        let items = titles.map { app.buttons[$0].firstMatch }
        XCTAssertTrue(items[0].waitForExistence(timeout: 5), "no menu", file: file, line: line)
        for (title, item) in zip(titles, items) {
            XCTAssertTrue(item.exists, "no \(title) in the menu", file: file, line: line)
        }
        let tops = items.map(\.frame.minY)
        XCTAssertEqual(tops, tops.sorted(), "menu order: \(titles)", file: file, line: line)
    }

    @MainActor
    private func closeMenu() {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.88)).tap()
        XCTAssertTrue(app.buttons["Share"].waitForNonExistence(timeout: 5), "the menu stayed open")
    }
}
