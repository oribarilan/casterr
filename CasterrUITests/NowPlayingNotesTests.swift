import XCTest

/// Now Playing's layout: the controls at the bottom, tap areas, the release date and the show notes.
final class NowPlayingNotesTests: UITestCase {
    /// Plays Planet Money's newest episode, puts the next one in the Queue, and opens Now Playing.
    @MainActor
    private func openPlanetMoney(arguments: [String] = []) throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments =
            [
                "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES",
                "-hasSeenOnboarding", "YES",
            ] + arguments
        app.launch()
        app.tabBars.buttons["Shows"].tap()
        subscribe(to: feed)
        let show = app.buttons["Planet Money, NPR"]
        XCTAssertTrue(show.waitForExistence(timeout: 30))
        show.tap()
        queue(2)
        let episode = app.buttons.matching(identifier: "episode").firstMatch
        episode.playFromRow()
        XCTAssertTrue(app.buttons["miniPlayer"].waitForExistence(timeout: 15))
        app.buttons["miniPlayer"].tap()
        XCTAssertTrue(app.staticTexts["elapsed"].waitForExistence(timeout: 5))
    }

    private var controlNames: [String] {
        ["speed", "voiceBoost", "Bookmark", "Sleep timer", "AirPlay", "Back 15 seconds", "Forward 30 seconds"]
    }

    @MainActor
    private func controlFrames() -> [CGRect] {
        controlNames.map { app.buttons[$0].firstMatch.frame } + [app.sliders.firstMatch.frame]
    }

    /// The order from top to bottom, and at least 44 by 44 points for every button.
    @MainActor
    func testLayout() throws {
        try openPlanetMoney()
        let play = app.buttons.matching(NSPredicate(format: "identifier ENDSWITH '.circle.fill'")).firstMatch
        let scrubber = app.sliders.firstMatch
        let speed = app.buttons["speed"]
        let airPlay = app.buttons["AirPlay"]
        let share = app.buttons["nowPlayingShare"]
        XCTAssertTrue(airPlay.waitForExistence(timeout: 5), "no AirPlay button")
        XCTAssertGreaterThan(play.frame.minY, scrubber.frame.maxY, "play isn't under the scrubber")
        XCTAssertGreaterThan(scrubber.frame.minY, speed.frame.maxY, "the scrubber isn't under the small buttons")
        XCTAssertGreaterThan(play.frame.maxY, app.frame.maxY - 90, "play isn't at the bottom")
        XCTAssertLessThan(share.frame.maxY, app.frame.midY)
        XCTAssertGreaterThan(share.frame.minX, app.frame.midX)

        // AirPlay ends the row, on the same line and of the same size as the moon.
        let moon = app.buttons["Sleep timer"]
        XCTAssertEqual(airPlay.frame.midY, moon.frame.midY, accuracy: 2)
        XCTAssertGreaterThan(airPlay.frame.minX, moon.frame.maxX)
        XCTAssertEqual(airPlay.frame.width, moon.frame.width, accuracy: 2)
        // The simulator has no AirPlay devices and opens no list, so the list is an iPhone check.
        XCTAssertTrue(airPlay.isHittable)

        for name in controlNames + ["nowPlayingShare", "nowPlayingShow", "firstNotesLines"] {
            let button = app.buttons[name].firstMatch
            XCTAssertTrue(button.exists, "no \(name)")
            XCTAssertGreaterThanOrEqual(button.frame.width, 43.9, name)
            XCTAssertGreaterThanOrEqual(button.frame.height, 43.9, name)
            XCTAssertTrue(app.frame.contains(button.frame), "\(name) is off the screen: \(button.frame)")
        }

        // Beside the icon, inside the button's 44 points.
        let pause = app.buttons["pause.circle.fill"]
        if pause.exists { pause.tap() }
        scrubber.adjust(toNormalizedSliderPosition: 0.5)
        let elapsed = app.staticTexts["elapsed"]
        let before = elapsed.label
        app.buttons["Back 15 seconds"].coordinate(withNormalizedOffset: CGVector(dx: 0.05, dy: 0.05)).tap()
        let moved = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label != %@", before), object: elapsed)
        XCTAssertEqual(XCTWaiter().wait(for: [moved], timeout: 5), .completed, "a tap beside skip back did nothing")

        // With an hour on the sleep timer, its widest, the row stays on one line.
        moon.tap()
        app.buttons["60 minutes"].tap()
        XCTAssertTrue(app.buttons["60 minutes"].waitForNonExistence(timeout: 5))
        XCTAssertEqual(airPlay.frame.midY, speed.frame.midY, accuracy: 2)
        XCTAssertEqual(moon.frame.height, speed.frame.height, accuracy: 1)
        XCTAssertLessThanOrEqual(airPlay.frame.maxX, app.frame.maxX)
        XCTAssertGreaterThanOrEqual(airPlay.frame.minX, moon.frame.maxX)
        snapshot("31 Now Playing With Timer")
    }

    /// Opens the notes from the first lines, and closes them from the text, the space under it and Close notes. The
    /// controls stay in place, and the next episode brings the art back.
    @MainActor
    func testShowNotes() throws {
        try openPlanetMoney()
        let lines = app.buttons["firstNotesLines"]
        XCTAssertTrue(lines.waitForExistence(timeout: 5), "no first lines")
        XCTAssertTrue(lines.isEnabled)
        snapshot("32 First Lines")
        let date = app.staticTexts["releaseDate"]
        let released = date.label
        XCTAssertTrue(released.hasPrefix("Released "), released)
        XCTAssertEqual(date.frame.midY, app.buttons["nowPlayingShow"].frame.midY, accuracy: 2)
        let controls = controlFrames()
        let notes = app.descendants(matching: .any)["showNotes"].firstMatch
        let close = app.buttons["closeNotes"]

        // At the start of the text, far from "more".
        lines.coordinate(withNormalizedOffset: CGVector(dx: 0.05, dy: 0.25)).tap()
        XCTAssertTrue(close.waitForExistence(timeout: 5), "the notes didn't open")
        XCTAssertTrue(notes.exists)
        XCTAssertFalse(lines.exists)
        XCTAssertTrue(app.buttons["nowPlayingShow"].exists)
        XCTAssertEqual(date.label, released, "the open notes don't show the date")
        XCTAssertEqual(controlFrames(), controls, "the controls moved")
        XCTAssertGreaterThanOrEqual(close.frame.height, 43.9)
        snapshot("33 Notes")

        close.tap()
        XCTAssertTrue(lines.waitForExistence(timeout: 5), "Close notes didn't close them")

        lines.tap()
        XCTAssertTrue(close.waitForExistence(timeout: 5))
        // Beside any link: some episodes' notes start with one.
        let links = app.links.allElementsBoundByIndex.map(\.frame)
        let spot = try XCTUnwrap(
            stride(from: notes.frame.minY + 3, to: close.frame.minY - 20, by: 10).lazy
                .map { CGPoint(x: notes.frame.minX + 3, y: $0) }
                .first { point in !links.contains { $0.contains(point) } }, "links fill the notes")
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: spot.x, dy: spot.y)).tap()
        XCTAssertTrue(lines.waitForExistence(timeout: 5), "a tap on the text didn't close the notes")

        // The next episode in the Queue starts while the notes are open.
        lines.tap()
        XCTAssertTrue(close.waitForExistence(timeout: 5))
        app.sliders.firstMatch.adjust(toNormalizedSliderPosition: 1)
        XCTAssertTrue(lines.waitForExistence(timeout: 30), "the art didn't come back for the next episode")
        XCTAssertFalse(close.exists)
    }

    /// A tap on a link leaves Casterr, and the notes stay open.
    @MainActor
    func testLinkInNotes() throws {
        try openPlanetMoney()
        app.buttons["firstNotesLines"].tap()
        let link = app.links.firstMatch
        XCTAssertTrue(link.waitForExistence(timeout: 5), "no link in the notes")
        link.tap()
        let safari = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
        XCTAssertTrue(safari.wait(for: .runningForeground, timeout: 10), "the link didn't open the browser")
        app.activate()
        XCTAssertTrue(app.buttons["closeNotes"].waitForExistence(timeout: 5), "the tap on the link closed the notes")
    }

    /// A file in Shared with Casterr has no release date and no notes.
    @MainActor
    func testSharedFileShowsNeither() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-hasSeenOnboarding", "YES"]
        let fixture = try XCTUnwrap(Bundle(for: Self.self).path(forResource: "shared-interview", ofType: "m4a"))
        app.launchEnvironment = ["SHARED_FIXTURE": fixture, "SHARED_FIXTURE_TITLE": "Interview with Dana"]
        app.launch()
        let play = app.buttons["upNextPlay"]
        XCTAssertTrue(play.waitForExistence(timeout: 10))
        play.tap()
        XCTAssertTrue(app.buttons["miniPlayer"].waitForExistence(timeout: 10))
        app.buttons["miniPlayer"].tap()
        XCTAssertTrue(app.staticTexts["elapsed"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["firstNotesLines"].exists)
        XCTAssertFalse(app.staticTexts["releaseDate"].exists)
        snapshot("34 Shared File")
    }
}
