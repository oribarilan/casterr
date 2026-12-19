import XCTest

/// Import from Apple Podcasts. The simulator can't run the shortcut, so Run hands the app `APPLE_IMPORT_FIXTURE`,
/// through the same code the Import Shows action uses.
final class AppleImportTests: UITestCase {
    /// What the shortcut would send: Planet Money twice, The Indicator, Up First, The Daily with only its Apple ID,
    /// and a show with no feed.
    private var library: String {
        """
        {"version": 1, "count": 6, "shows": [
          {"name": "Planet Money", "feed": "\(feed)", "id": "290783428"},
          {"name": "The Indicator from Planet Money", "feed": "\(indicatorFeed)", "id": "1320118593"},
          {"name": "Up First", "feed": "\(upFirstFeed)", "id": "1222114325"},
          {"name": "The Daily", "feed": "", "id": "1200361736"},
          {"name": "Members Only", "feed": "", "id": ""},
          {"name": "Planet Money", "feed": "\(feed)", "id": "290783428"}
        ]}
        """
    }

    @MainActor
    private func launch(onboarding: Bool = false) {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            onboarding ? "NO" : "YES",
        ]
        app.launchEnvironment = ["APPLE_IMPORT_FIXTURE": library]
        app.launch()
        if !onboarding { app.tabBars.buttons["Shows"].tap() }
    }

    /// Opens Import from Apple Podcasts from the + menu, runs the shortcut, and waits for the list.
    @MainActor
    private func openList() {
        openAddMenu()
        choose("Import from Apple Podcasts")
        XCTAssertTrue(app.buttons["getShortcut"].waitForExistence(timeout: 5))
        snapshot("31 Apple Import Steps")
        app.buttons["runShortcut"].tap()
        XCTAssertTrue(app.navigationBars["Import Shows"].waitForExistence(timeout: 20))
    }

    /// From the + menu: a followed show waits below as Following, one show is unfollowed and one starred,
    /// and Import follows the rest.
    @MainActor
    func testImportFromApplePodcasts() throws {
        launch()
        follow([feed])
        openList()

        let importButton = app.buttons["importShows"]
        XCTAssertTrue(importButton.waitForExistence(timeout: 5))
        XCTAssertEqual(importButton.label, "Import 3 Shows")
        XCTAssertTrue(app.staticTexts["Already Following"].exists, "Planet Money isn't under Already Following")
        XCTAssertTrue(app.staticTexts["Only on Apple Podcasts"].exists, "the show with no feed isn't set apart")
        XCTAssertTrue(app.staticTexts["The Daily"].exists, "The Daily's feed wasn't found by its Apple ID")
        // Unfollow Up First, the second row, and star The Daily, the third.
        app.buttons.matching(identifier: "subscribeButton").element(boundBy: 1).tap()
        app.buttons.matching(identifier: "starButton").element(boundBy: 2).tap()
        XCTAssertEqual(importButton.label, "Import 2 Shows")
        XCTAssertTrue(app.buttons["Unstar"].exists)
        snapshot("32 Apple Import List")
        importButton.tap()

        // The Shows tab: The Daily under Starred, The Indicator with Planet Money, and no Up First.
        XCTAssertTrue(app.navigationBars["Import Shows"].waitForNonExistence(timeout: 5))
        let starred = app.staticTexts["Starred"]
        XCTAssertTrue(starred.waitForExistence(timeout: 60), "The Daily wasn't starred")
        let tile = { (title: String) in
            self.app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", title)).firstMatch
        }
        XCTAssertTrue(tile("The Daily").waitForExistence(timeout: 10))
        XCTAssertTrue(tile("The Indicator").waitForExistence(timeout: 30))
        XCTAssertFalse(tile("Up First").exists, "an unfollowed show was followed")
        snapshot("33 Apple Import Done")
    }

    /// Closing the list follows nothing.
    @MainActor
    func testClosingTheImportListFollowsNothing() throws {
        launch()
        openList()
        app.navigationBars["Import Shows"].buttons["Cancel"].tap()
        XCTAssertTrue(app.navigationBars["Import Shows"].waitForNonExistence(timeout: 5))
        // With no shows followed, the Shows tab shows Find Shows' top shows.
        XCTAssertTrue(waitForTopShows())
        XCTAssertFalse(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Planet Money'")).firstMatch.exists)
    }

    /// On first launch, onboarding's row opens the import, and Import ends onboarding on the Shows tab.
    @MainActor
    func testImportFromOnboarding() throws {
        launch(onboarding: true)
        app.buttons["Let's add some shows"].tap()
        let row = app.buttons["applePodcastsRow"]
        XCTAssertTrue(row.waitForExistence(timeout: 10), "no Apple Podcasts row in onboarding")
        snapshot("34 Apple Import Onboarding")
        row.tap()
        app.buttons["runShortcut"].tap()
        let importButton = app.buttons["importShows"]
        XCTAssertTrue(importButton.waitForExistence(timeout: 20))
        XCTAssertEqual(importButton.label, "Import 4 Shows")
        importButton.tap()
        XCTAssertTrue(app.navigationBars["Shows"].waitForExistence(timeout: 10), "onboarding didn't close")
        XCTAssertTrue(
            app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Planet Money'")).firstMatch
                .waitForExistence(timeout: 60))
    }
}
