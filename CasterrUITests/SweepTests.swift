import XCTest

/// Defects found in the 1.5 sweep, one test each.
final class SweepTests: UITestCase {
    @MainActor
    private func launch(_ more: [String] = [], environment: [String: String] = [:]) {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments =
            [
                "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES",
                "-hasSeenOnboarding", "YES",
            ] + more
        app.launchEnvironment = environment
        app.launch()
    }

    /// Follows Planet Money, opens its page and plays its first episode.
    @MainActor
    private func playPlanetMoney() {
        app.tabBars.buttons["Shows"].tap()
        follow([feed])
        app.buttons["Planet Money, NPR"].tap()
        let episode = app.buttons.matching(identifier: "episode").firstMatch
        XCTAssertTrue(episode.waitForExistence(timeout: 10))
        episode.playFromRow()
        XCTAssertTrue(app.buttons["miniPlayer"].waitForExistence(timeout: 15))
    }

    @MainActor
    private func setSpeedToTwo() {
        app.buttons["speed"].tap()
        let slider = app.sliders["speedSlider"]
        XCTAssertTrue(slider.waitForExistence(timeout: 5), "no slider in the speed sheet")
        slider.adjust(toNormalizedSliderPosition: 1.0)
        closeSheet()
    }

    /// A speed chosen in Now Playing for a file in Shared with Casterr must apply and stay.
    @MainActor
    func testSpeedOnASharedFile() throws {
        let fixture = try XCTUnwrap(Bundle(for: Self.self).path(forResource: "shared-interview", ofType: "m4a"))
        launch(environment: ["SHARED_FIXTURE": fixture, "SHARED_FIXTURE_TITLE": "Interview with Dana"])
        let play = app.buttons["upNextPlay"]
        XCTAssertTrue(play.waitForExistence(timeout: 10))
        play.tap()
        let pause = app.buttons["Pause"].firstMatch
        XCTAssertTrue(pause.waitForExistence(timeout: 10))
        pause.tap()
        app.buttons["miniPlayer"].tap()
        setSpeedToTwo()
        let speed = app.buttons["speed"]
        XCTAssertTrue(speed.wait(for: \.label, toEqual: "2.0×", timeout: 5), "speed button says \(speed.label)")
    }

    /// Reset next to "Speed (this show)" on the show page must bring the playing episode back to the default.
    @MainActor
    func testResetSpeedReachesThePlayer() throws {
        launch()
        playPlanetMoney()
        app.buttons["miniPlayer"].tap()
        setSpeedToTwo()
        let speed = app.buttons["speed"]
        XCTAssertTrue(speed.wait(for: \.label, toEqual: "2.0×", timeout: 10), "speed button says \(speed.label)")
        // The show's name closes Now Playing and opens the show page.
        app.buttons["nowPlayingShow"].tap()
        let reset = app.buttons["Speed (this show), Reset"]
        XCTAssertTrue(reset.waitForExistence(timeout: 10), "no Reset on the show page")
        reset.tap()
        XCTAssertTrue(reset.waitForNonExistence(timeout: 5))
        app.buttons["miniPlayer"].tap()
        XCTAssertTrue(speed.wait(for: \.label, toEqual: "1.0×", timeout: 5), "speed button says \(speed.label)")
    }

    /// After the listener heard part of an episode, its row says how many minutes are left.
    @MainActor
    func testRowShowsMinutesLeftAfterListening() throws {
        launch()
        app.tabBars.buttons["Shows"].tap()
        follow([feed])
        app.buttons["Planet Money, NPR"].tap()
        queue(1)
        app.tabBars.buttons["Queue"].tap()
        let rows = app.buttons.matching(identifier: "queueItem")
        XCTAssertTrue(rows.firstMatch.waitForExistence(timeout: 5))
        rows.firstMatch.playFromRow()
        XCTAssertTrue(app.buttons["miniPlayer"].waitForExistence(timeout: 15))
        app.buttons["miniPlayer"].tap()
        let position = app.sliders.firstMatch
        XCTAssertTrue(position.waitForExistence(timeout: 10))
        position.adjust(toNormalizedSliderPosition: 0.5)
        app.buttons["Pause"].firstMatch.tap()
        app.swipeDown(velocity: .fast)
        XCTAssertTrue(rows.firstMatch.waitForExistence(timeout: 5))
        let left = NSPredicate(format: "label CONTAINS 'min left'")
        let shown = XCTWaiter().wait(
            for: [XCTNSPredicateExpectation(predicate: left, object: rows.firstMatch)], timeout: 8)
        XCTAssertEqual(shown, .completed, "the row says \(rows.firstMatch.label)")
    }

    /// With no shows yet, Cassy's question on the first star stays until the listener answers it. Find Shows stays
    /// with it, and gives way to the followed show once the question closes.
    @MainActor
    func testFirstStarOnTheEmptyShowsTab() throws {
        launch(["-hasSeenTip.notifyStarred", "NO", "-hasSeenTip.star", "YES"])
        app.tabBars.buttons["Shows"].tap()
        XCTAssertTrue(waitForTopShows())
        let star = app.buttons.matching(identifier: "starButton").firstMatch
        XCTAssertTrue(star.waitForExistence(timeout: 10))
        star.tap()
        let question = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Want a heads-up for'"))
            .firstMatch
        XCTAssertTrue(question.waitForExistence(timeout: 10), "no question on the first star")
        // Long enough for the follow to land. Before the fix, the followed show's grid took the question with it.
        sleep(20)
        XCTAssertTrue(question.exists, "the question went away before the listener answered it")
        app.buttons["Not Now"].tap()
        XCTAssertTrue(star.waitForNonExistence(timeout: 20), "the followed show's grid didn't appear")
    }

    /// "See" on the update message opens What's New, also when Now Playing is open.
    @MainActor
    func testWhatsNewFromNowPlaying() throws {
        let fixture = try XCTUnwrap(Bundle(for: Self.self).path(forResource: "shared-interview", ofType: "m4a"))
        launch(
            ["-lastSeenVersion", "0.1", "-toastSeconds", "60"],
            environment: ["SHARED_FIXTURE": fixture, "SHARED_FIXTURE_TITLE": "Interview with Dana"])
        let play = app.buttons["upNextPlay"]
        XCTAssertTrue(play.waitForExistence(timeout: 10))
        play.tap()
        let pause = app.buttons["Pause"].firstMatch
        XCTAssertTrue(pause.waitForExistence(timeout: 10))
        pause.tap()
        app.buttons["miniPlayer"].tap()
        XCTAssertTrue(app.buttons["speed"].waitForExistence(timeout: 5), "Now Playing didn't open")
        // The toast inside the sheet is the one on top.
        let toast = app.buttons.matching(identifier: "cassyToast").allElementsBoundByIndex.last
        try XCTUnwrap(toast, "no update toast").tap()
        XCTAssertTrue(app.navigationBars["What's New"].waitForExistence(timeout: 5), "What's New didn't open")
    }

    /// The first Queue row is the episode that plays, also after a drag.
    @MainActor
    func testDragAboveThePlayingEpisode() throws {
        launch()
        app.tabBars.buttons["Shows"].tap()
        follow([feed])
        app.buttons["Planet Money, NPR"].tap()
        queue(3)
        app.tabBars.buttons["Queue"].tap()
        let rows = app.buttons.matching(identifier: "queueItem")
        XCTAssertTrue(rows.firstMatch.waitForExistence(timeout: 5))
        rows.firstMatch.playFromRow()
        let playing = NSPredicate(format: "label BEGINSWITH 'Playing'")
        XCTAssertTrue(app.staticTexts.matching(playing).firstMatch.waitForExistence(timeout: 15))
        app.buttons["Pause"].firstMatch.tap()
        rows.element(boundBy: 2).press(
            forDuration: 1.5, thenDragTo: rows.element(boundBy: 0), withVelocity: .slow, thenHoldForDuration: 0.8)
        sleep(1)
        let first = rows.firstMatch.label
        XCTAssertTrue(first.hasPrefix("Paused") || first.hasPrefix("Playing"), "the first row says \(first)")
    }
}
