import XCTest

final class SettingsTests: UITestCase {
    /// Clear Cache in Settings empties the kept art and popular lists.
    @MainActor
    func testClearCache() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES",
        ]
        app.launch()
        // Find Shows keeps both charts and their art.
        app.tabBars.buttons["Shows"].tap()
        XCTAssertTrue(waitForTopShows())

        app.tabBars.buttons["Queue"].tap()
        app.navigationBars.buttons["Settings"].tap()
        let size = app.descendants(matching: .any)["cacheSize"]
        for _ in 0..<4 where !size.exists { app.swipeUp() }
        XCTAssertTrue(size.waitForExistence(timeout: 5))
        let shown = { "\(size.label) \(size.value as? String ?? "")" }
        XCTAssertTrue(app.descendants(matching: .any)["downloadsSize"].exists, "no downloads row in Storage")
        let before = shown()
        app.buttons["Clear Cache"].tap()
        XCTAssertTrue(app.buttons["Cleared"].waitForExistence(timeout: 1), "Clear Cache didn't confirm")
        // The size drops as iOS empties its download cache in the background.
        for _ in 0..<5 where shown() == before { _ = size.waitForNonExistence(timeout: 1) }
        XCTAssertNotEqual(shown(), before)
        snapshot("28 Clear Cache")

        // The iCloud Sync row says On or Off, and the simulator may have no iCloud account.
        let sync = app.descendants(matching: .any)["syncStatus"]
        for _ in 0..<3 where !sync.exists { app.swipeUp() }
        XCTAssertTrue(sync.waitForExistence(timeout: 5), "no iCloud Sync row")
        XCTAssertTrue(
            ["On", "Off"].contains { sync.label.contains($0) || (sync.value as? String) == $0 }, sync.debugDescription)
    }

    /// A tap on Queue opens the Queue, Shows keeps its page, and a second tap on the open tab goes back to its main page.
    @MainActor
    func testTabTaps() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES",
        ]
        app.launch()
        let queueTab = app.tabBars.buttons["Queue"]
        let showsTab = app.tabBars.buttons["Shows"]
        let settings = app.navigationBars["Settings"]

        // Second tap on Queue.
        app.navigationBars["Queue"].buttons["Settings"].tap()
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        queueTab.tap()
        XCTAssertTrue(settings.waitForNonExistence(timeout: 5), "Second tap on Queue stayed in Settings")

        // Back to the Queue from another tab.
        app.navigationBars["Queue"].buttons["Settings"].tap()
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        showsTab.tap()
        queueTab.tap()
        XCTAssertTrue(settings.waitForNonExistence(timeout: 5), "Queue tab reopened Settings")
        XCTAssertTrue(app.navigationBars["Queue"].exists)

        // Shows keeps its place.
        showsTab.tap()
        subscribe(to: feed)
        XCTAssertTrue(app.navigationBars["Add Show"].waitForNonExistence(timeout: 30))
        let tile = app.buttons["Planet Money, NPR"]
        XCTAssertTrue(tile.waitForExistence(timeout: 30))
        tile.tap()
        let showPage = app.buttons["newEpisodesRow"]
        XCTAssertTrue(showPage.waitForExistence(timeout: 5))
        queueTab.tap()
        XCTAssertTrue(app.navigationBars["Queue"].waitForExistence(timeout: 5))
        showsTab.tap()
        XCTAssertTrue(showPage.waitForExistence(timeout: 5), "Shows lost its show page")

        // Second tap on the open tab.
        showsTab.tap()
        XCTAssertTrue(showPage.waitForNonExistence(timeout: 5), "Second tap on Shows stayed on the show page")
        XCTAssertTrue(tile.exists)
    }

    /// Report a Bug says first that nothing personal is in the report, and shows the file before it can be shared.
    @MainActor
    func testReportABug() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES",
        ]
        app.launch()
        app.navigationBars["Queue"].buttons["Settings"].tap()
        let row = app.buttons["Report a Bug"]
        for _ in 0..<4 where !row.isHittable { app.swipeUp() }
        row.tap()

        XCTAssertTrue(app.staticTexts["Nothing personal in it"].waitForExistence(timeout: 5))
        for item in ["Versions and iPhone model", "Your settings and counts", "Recent errors and freezes"] {
            XCTAssertTrue(app.descendants(matching: .any)[item].exists, "no \(item)")
        }
        XCTAssertTrue(app.descendants(matching: .any)["Open a Bug on GitHub"].exists)
        snapshot("28 Report a Bug")

        // The report opens in the preview, which has its own Share button.
        app.buttons["seeReport"].tap()
        let report = app.descendants(matching: .any).matching(
            NSPredicate(format: "label CONTAINS 'Casterr bug report'")
        )
        .firstMatch
        XCTAssertTrue(report.waitForExistence(timeout: 10), "the preview didn't show the report")
        XCTAssertTrue(app.buttons["Share"].exists, "the preview has no Share button")
        snapshot("29 Report Preview")
    }

    /// Credits shows FeedKit's license notice, which has to ship with the app.
    @MainActor
    func testCredits() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES",
        ]
        app.launch()
        app.navigationBars["Queue"].buttons["Settings"].tap()
        let row = app.buttons["Credits"]
        for _ in 0..<4 where !row.isHittable { app.swipeUp() }
        row.tap()

        XCTAssertTrue(app.navigationBars["Credits"].waitForExistence(timeout: 5))
        let notice = app.staticTexts.matching(
            NSPredicate(format: "label CONTAINS 'Nuno Dias' AND label CONTAINS 'WARRANTY'"))
        XCTAssertTrue(notice.firstMatch.exists, "no FeedKit license notice")
        snapshot("29a Credits")
    }

    /// The Easy Resume switch in Playback starts on, and a change is saved.
    @MainActor
    func testEasyResumeSwitch() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES",
        ]
        app.launch()
        let toggle = app.switches["easyResume"]
        let openSettings = {
            self.app.navigationBars["Queue"].buttons["Settings"].tap()
            for _ in 0..<4 where !toggle.isHittable { self.app.swipeUp() }
            XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        }
        openSettings()
        XCTAssertEqual(toggle.value as? String, "1", "Easy Resume isn't on by default")
        toggle.switches.firstMatch.tap()
        XCTAssertEqual(toggle.value as? String, "0")
        // UI tests use a store in memory, so leaving Settings and coming back stands in for a relaunch.
        app.tabBars.buttons["Queue"].tap()
        openSettings()
        XCTAssertEqual(toggle.value as? String, "0", "Easy Resume turned back on")
    }

    /// After a long break, Easy Resume goes back further and Cassy says so once. Her toast opens Playback settings.
    /// `-fastClock` makes one second pass as one day.
    @MainActor
    func testEasyResumeToast() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES", "-fastClock",
        ]
        let fixture = try XCTUnwrap(Bundle(for: Self.self).path(forResource: "easy-resume", ofType: "m4a"))
        app.launchEnvironment = ["SHARED_FIXTURE": fixture, "SHARED_FIXTURE_TITLE": "Interview"]
        app.launch()

        let play = app.buttons["upNextPlay"]
        XCTAssertTrue(play.waitForExistence(timeout: 10))
        play.tap()
        let pause = app.buttons["Pause"].firstMatch
        XCTAssertTrue(pause.waitForExistence(timeout: 10))
        // Past 20 s of the 30 s file, so the 8 to 20 s window has gaps in it.
        _ = app.staticTexts["never"].waitForExistence(timeout: 22)
        pause.tap()
        let resume = app.buttons["Play"].firstMatch
        XCTAssertTrue(resume.waitForExistence(timeout: 5))
        _ = app.staticTexts["never"].waitForExistence(timeout: 2)
        resume.tap()

        let toast = app.buttons["cassyToast"]
        XCTAssertTrue(toast.waitForExistence(timeout: 5), "no toast after a long break")
        XCTAssertTrue(toast.label.contains("You were away a while, so I went back a few extra words."), toast.label)
        toast.tap()
        XCTAssertTrue(app.switches["easyResume"].waitForExistence(timeout: 5), "the toast didn't open Settings")

        // Only once.
        pause.tap()
        _ = app.staticTexts["never"].waitForExistence(timeout: 2)
        resume.tap()
        XCTAssertFalse(toast.waitForExistence(timeout: 4), "the toast showed twice")
    }
}
