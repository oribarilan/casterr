import XCTest

/// Notifications for starred shows: Cassy's tip before iOS asks, the Settings switch, and a posted notification.
/// The simulator can't run a background refresh, so with `NOTIFY_FIXTURE` the app posts when it goes to the
/// background, as if each followed show's newest episode had just arrived.
final class NotificationTests: UITestCase {
    private let headsUp = "Want a heads-up for Planet Money?"

    @MainActor
    private func launch(fixture: Bool = false, onboarding: Bool = false, environment: [String: String] = [:]) {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding", onboarding ? "NO" : "YES",
            "-hasSeenTip.star", "NO",
        ]
        app.launchEnvironment = environment
        if fixture { app.launchEnvironment["NOTIFY_FIXTURE"] = "1" }
        app.launch()
        if !onboarding { app.tabBars.buttons["Shows"].tap() }
    }

    @MainActor
    private func openPlanetMoney() {
        let tile = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Planet Money'")).firstMatch
        XCTAssertTrue(tile.waitForExistence(timeout: 30))
        tile.tap()
        XCTAssertTrue(app.buttons["starShow"].waitForExistence(timeout: 30))
    }

    @MainActor
    private func notifySwitch() -> XCUIElement {
        app.tabBars.buttons["Queue"].tap()
        app.navigationBars["Queue"].buttons["Settings"].tap()
        let toggle = app.switches["notifyStarred"]
        app.swipeUp()
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        return toggle
    }

    /// The first star asks once. Not Now leaves notifications off, and an unstar or a second star asks nothing.
    @MainActor
    func testFirstStarAsksOnce() throws {
        launch()
        follow([feed])
        openPlanetMoney()
        let star = app.buttons["starShow"]
        star.tap()
        XCTAssertTrue(app.staticTexts[headsUp].waitForExistence(timeout: 5), "no tip on the first star")
        XCTAssertTrue(app.buttons["Notify Me"].exists)
        snapshot("40 Notify Tip")
        app.buttons["Not Now"].tap()
        XCTAssertTrue(app.staticTexts[headsUp].waitForNonExistence(timeout: 5))

        star.tap()
        XCTAssertTrue(star.wait(for: \.label, toEqual: "Star", timeout: 5), "didn't unstar")
        star.tap()
        XCTAssertTrue(star.wait(for: \.label, toEqual: "Starred", timeout: 5), "didn't star again")
        sleep(1)
        XCTAssertFalse(app.staticTexts[headsUp].exists, "the tip showed twice")

        XCTAssertTrue(notifySwitch().waitForValue("0"), "Not Now turned notifications on")
    }

    /// In onboarding, starring a show while Cassy's starring tip shows swaps it for the notification tip.
    @MainActor
    func testOnboardingSwapsTheTips() throws {
        launch(onboarding: true)
        app.buttons["Let's add some shows"].tap()
        XCTAssertTrue(waitForTopShows())
        app.buttons.matching(identifier: "subscribeButton").firstMatch.tap()
        let starTip = app.staticTexts["Never miss this one? Star it and I'll queue its new episodes."]
        XCTAssertTrue(starTip.waitForExistence(timeout: 30))
        app.buttons.matching(identifier: "starButton").firstMatch.tap()
        let question = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Want a heads-up for'"))
        XCTAssertTrue(question.firstMatch.waitForExistence(timeout: 5), "no notification tip after the star")
        XCTAssertFalse(starTip.exists, "both tips are showing")
    }

    /// Notify Me turns the switch on; going to the background posts for the starred show only, and the
    /// notification opens its page.
    @MainActor
    func testNotifyMeAndOpenTheNotification() throws {
        launch(fixture: true)
        follow([feed, upFirstFeed])
        openPlanetMoney()
        app.buttons["starShow"].tap()
        XCTAssertTrue(app.buttons["Notify Me"].waitForExistence(timeout: 5))
        app.buttons["Notify Me"].tap()
        // iOS asks only once per install.
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons["Allow"]
        if allow.waitForExistence(timeout: 5) { allow.tap() }
        let toggle = notifySwitch()
        XCTAssertTrue(toggle.waitForValue("1"), "Notify Me didn't turn it on")
        snapshot("41 Notifications Setting")

        XCUIDevice.shared.press(.home)
        let banner = springboard.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS 'New from Planet Money'")).firstMatch
        XCTAssertTrue(banner.waitForExistence(timeout: 20), "no notification for the starred show")
        XCTAssertFalse(
            springboard.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'New from Up First'"))
                .firstMatch.exists, "a show that isn't starred notified")
        banner.tap()
        XCTAssertTrue(app.buttons["starShow"].waitForExistence(timeout: 15), "the notification didn't open the show")
        XCTAssertEqual(app.buttons["starShow"].label, "Starred")
        XCTAssertTrue(app.tabBars.buttons["Shows"].isSelected)
    }

    /// The Import list asks too, on its own star.
    @MainActor
    func testImportListAsks() throws {
        let shows = #"{"version": 1, "count": 1, "shows": [{"name": "Up First", "feed": "\#(upFirstFeed)", "id": ""}]}"#
        launch(environment: ["APPLE_IMPORT_FIXTURE": shows])
        openAddMenu()
        choose("Import from Apple Podcasts")
        XCTAssertTrue(app.buttons["runShortcut"].waitForExistence(timeout: 5))
        app.buttons["runShortcut"].tap()
        XCTAssertTrue(app.navigationBars["Import Shows"].waitForExistence(timeout: 20))
        let star = app.buttons.matching(identifier: "starButton").firstMatch
        XCTAssertTrue(star.waitForExistence(timeout: 20))
        star.tap()
        let question = app.staticTexts["Want a heads-up for Up First?"]
        XCTAssertTrue(question.waitForExistence(timeout: 5), "no tip in the Import list")
        snapshot("42 Notify Tip Import")
    }

    /// The Settings switch starts off; turning it on asks iOS (once per install), and it stays on.
    @MainActor
    func testSettingsSwitch() throws {
        launch()
        let toggle = notifySwitch()
        XCTAssertTrue(toggle.waitForValue("0"), "the switch starts on")
        toggle.switches.firstMatch.tap()
        let allow = XCUIApplication(bundleIdentifier: "com.apple.springboard").buttons["Allow"]
        if allow.waitForExistence(timeout: 5) { allow.tap() }
        XCTAssertTrue(toggle.waitForValue("1"), "the switch didn't stay on")
    }
}
