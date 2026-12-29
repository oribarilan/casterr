import XCTest

final class ShowsTests: UITestCase {
    @MainActor
    func testScreens() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES",
        ]
        app.launch()

        // Queue is the home screen; empty state links to shows.
        XCTAssertTrue(app.staticTexts["Silence. Lovely, but let's fix that."].waitForExistence(timeout: 5))
        snapshot("1 Empty Queue")
        app.buttons["Find Shows"].tap()
        XCTAssertTrue(waitForTopShows())

        // Follow by RSS URL: error messages, then success.
        subscribe(to: "https://example.com/")
        XCTAssertTrue(app.staticTexts["That feed isn't a podcast Casterr can read."].waitForExistence(timeout: 20))
        XCTAssertTrue(app.buttons["reportFollowFailure"].exists)
        snapshot("2 Not a Podcast")
        app.buttons["Cancel"].tap()
        subscribe(to: "https://nonexistent.invalid/feed.xml")
        XCTAssertTrue(
            app.staticTexts["Couldn't reach the show's feed. Check your connection, or try again later."]
                .waitForExistence(timeout: 20))
        app.buttons["Cancel"].tap()
        subscribe(to: feed)
        let show = app.buttons["Planet Money, NPR"]
        XCTAssertTrue(show.waitForExistence(timeout: 30))
        snapshot("3 Shows")

        // Show page: add three episodes to the Queue, mark the third played.
        show.tap()
        // Swipes add the first two episodes, and a tap opens a row's actions, where Play Next queues the third.
        self.queue(2)
        let episodes = app.buttons.matching(identifier: "episode")
        episodes.element(boundBy: 2).tap()
        XCTAssertTrue(app.buttons["Play Next"].waitForExistence(timeout: 5), "no action line")
        snapshot("4a Row Actions")
        app.buttons["Play Next"].tap()
        // Played in the line folds the third away.
        episodes.element(boundBy: 2).tap()
        app.buttons["Played"].tap()
        // Played episodes fold into a row above the list.
        XCTAssertTrue(app.staticTexts["Played"].waitForExistence(timeout: 5))
        snapshot("4 Show Page")

        // Star from the page sends an Inbox show's new episodes to the Queue; unstarring keeps that.
        let star = app.buttons["starShow"]
        XCTAssertEqual(star.label, "Star")
        star.tap()
        XCTAssertTrue(app.buttons["Starred"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["newEpisodesRow"].waitForValue("Queue"))
        star.tap()
        XCTAssertTrue(star.wait(for: \.label, toEqual: "Star", timeout: 5), "still starred")
        sleep(1)
        XCTAssertEqual(app.buttons["newEpisodesRow"].value as? String, "Queue", "unstarring changed the setting")

        // Unfollow asks first, keeps queued episodes, and leaves the page with Follow.
        let follow = app.buttons["followShow"]
        XCTAssertEqual(follow.label, "Following")
        follow.tap()
        // The question counts the two queued episodes and offers to remove them; Unfollow keeps them.
        XCTAssertTrue(app.staticTexts["2 of its episodes are in your Queue."].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Unfollow and Remove"].exists)
        app.buttons.matching(identifier: "Unfollow").element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["Follow"].waitForExistence(timeout: 5), "the page lost Follow after unfollowing")
        XCTAssertFalse(app.buttons["newEpisodesRow"].exists)
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(waitForTopShows())
        app.tabBars.buttons["Queue"].tap()

        // Queue: two items in the order added; remove the second.
        let queue = app.buttons.matching(identifier: "queueItem")
        XCTAssertTrue(queue.firstMatch.waitForExistence(timeout: 5))
        XCTAssertEqual(queue.count, 2)
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Up next'")).firstMatch.exists)
        // Nothing plays yet, so the bar offers the first Queue episode as new, not as continue.
        let upNext = app.buttons["upNextBar"]
        XCTAssertTrue(upNext.waitForExistence(timeout: 5))
        XCTAssertTrue(upNext.label.hasPrefix("Up next"), upNext.label)
        snapshot("5 Queue")

        // The first two rows have no Play Next, where it would change nothing. Tapping another row moves the line
        // there, and tapping it again closes it.
        queue.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["Show"].waitForExistence(timeout: 5), "no action line")
        XCTAssertFalse(app.buttons["Play Next"].exists, "Play Next on the first row")
        queue.element(boundBy: 1).tap()
        XCTAssertTrue(app.buttons["Played"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Play Next"].exists, "Play Next on the second row")
        XCTAssertEqual(app.buttons.matching(NSPredicate(format: "label == 'Show'")).count, 1, "two lines open")
        snapshot("5a Queue Row Actions")
        queue.element(boundBy: 1).tap()
        XCTAssertTrue(app.buttons["Show"].waitForNonExistence(timeout: 5), "the line didn't close")

        // Long-press and drag reorders without an Edit button.
        let firstBefore = queue.element(boundBy: 0).label
        queue.element(boundBy: 1).press(
            forDuration: 1.5, thenDragTo: queue.element(boundBy: 0),
            withVelocity: .slow, thenHoldForDuration: 0.8)
        XCTAssertTrue(queue.element(boundBy: 1).waitForExistence(timeout: 5))
        XCTAssertTrue(
            queue.element(boundBy: 1).label.contains(
                firstBefore.components(separatedBy: ", ").dropFirst().first ?? "?"),
            "first: \(queue.element(boundBy: 0).label)")
        queue.element(boundBy: 1).swipeLeft()
        app.buttons["Remove"].tap()
        XCTAssertEqual(queue.count, 1)

        // Downloads: the top of the Queue downloads on Wi-Fi, and Off deletes it.
        let downloaded = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Downloaded'")).firstMatch
        XCTAssertTrue(downloaded.waitForExistence(timeout: 120))
        snapshot("5b Downloaded")
        app.navigationBars.buttons["Settings"].tap()
        XCTAssertTrue(app.buttons["Off"].waitForExistence(timeout: 5))
        // The size line follows the choice, and Off has none.
        let estimate = app.staticTexts["downloadEstimate"]
        XCTAssertTrue(estimate.waitForExistence(timeout: 5), "no download size line")
        XCTAssertTrue(estimate.label.hasSuffix("for the top 3."), estimate.label)
        snapshot("5c Download Size")
        app.buttons["Off"].tap()
        XCTAssertTrue(estimate.waitForNonExistence(timeout: 5), "Off still shows a size")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(downloaded.waitForNonExistence(timeout: 10))

        // Now Playing: play from the bar, sleep timer.
        app.buttons["upNextPlay"].tap()
        let miniPlayer = app.buttons["miniPlayer"]
        XCTAssertTrue(miniPlayer.waitForExistence(timeout: 15))
        XCTAssertTrue(app.staticTexts["Playing"].waitForExistence(timeout: 10))
        miniPlayer.tap()
        app.buttons["Sleep timer"].tap()
        app.buttons["15 minutes"].tap()
        let timer = app.buttons["Sleep timer"]
        let counting = NSPredicate(format: "value BEGINSWITH 'Pauses at'")
        expectation(for: counting, evaluatedWith: timer)
        waitForExpectations(timeout: 5)
        snapshot("6 Now Playing")
        // The sheet marks the running timer and offers Turn Off.
        timer.tap()
        XCTAssertTrue(app.buttons["Turn Off"].waitForExistence(timeout: 5), "no Turn Off for a running timer")
        XCTAssertTrue(app.buttons["15 minutes"].isSelected, "the running timer isn't marked")
        snapshot("6b Sleep Timer")
        closeSheet()
        app.buttons["speed"].tap()
        XCTAssertTrue(app.switches.firstMatch.waitForExistence(timeout: 5))
        snapshot("7 Speed")
        closeSheet()

        // The show name opens the show page in the Shows tab.
        let showName = app.buttons["nowPlayingShow"]
        XCTAssertTrue(showName.waitForExistence(timeout: 5))
        showName.tap()
        XCTAssertTrue(app.navigationBars.buttons["Shows"].waitForExistence(timeout: 5), "the show page didn't open")
        XCTAssertTrue(app.tabBars.buttons["Shows"].isSelected)
    }

    /// After onboarding: Find Shows in the + menu, and a Shows search that covers only your shows and opens Find Shows.
    @MainActor
    func testFindMoreShows() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES",
        ]
        app.launch()

        app.tabBars.buttons["Shows"].tap()
        subscribe(to: feed)
        XCTAssertTrue(app.buttons["Planet Money, NPR"].waitForExistence(timeout: 30))

        openAddMenu()
        app.buttons["Find Shows"].tap()
        XCTAssertTrue(app.navigationBars["Find Shows"].waitForExistence(timeout: 5))
        XCTAssertTrue(waitForTopShows())
        snapshot("25 Find Shows Sheet")
        // A row opens the show's page without following it. The directory's name shows at once,
        // while the episodes are still placeholders.
        let row = app.buttons.matching(identifier: "directoryShow").firstMatch
        let title = String(row.label.split(separator: ",").first ?? "")
        row.tap()
        XCTAssertTrue(
            app.staticTexts[title].waitForExistence(timeout: 2), "the directory's name \(title) didn't show at once")
        snapshot("25a Show Loading")
        XCTAssertTrue(
            app.buttons.matching(identifier: "episode").firstMatch.waitForExistence(timeout: 30),
            "no episodes on a Find Shows page")
        XCTAssertEqual(app.buttons["followShow"].label, "Follow")
        // The feed address comes from the show's preview, so a show you don't follow can be shared too.
        XCTAssertTrue(
            app.navigationBars.buttons["Share Show"].waitForExistence(timeout: 5), "no Share Show on an unfollowed show"
        )
        snapshot("25b Show From Find Shows")
        app.navigationBars.buttons.element(boundBy: 0).tap()

        // Cassy cheers for a star given during this visit, and stops when it's taken back.
        let invite = app.staticTexts["Let's add some shows!"]
        let cheer = app.staticTexts["Nice pick!"]
        XCTAssertTrue(invite.waitForExistence(timeout: 5))
        let star = app.buttons.matching(identifier: "starButton").firstMatch
        star.tap()
        XCTAssertTrue(cheer.waitForExistence(timeout: 30), "no cheer for a star")
        star.tap()
        XCTAssertTrue(invite.waitForExistence(timeout: 30), "still cheering after unstarring")
        star.tap()
        XCTAssertTrue(cheer.waitForExistence(timeout: 30))
        app.navigationBars["Find Shows"].buttons["Done"].tap()
        XCTAssertTrue(app.navigationBars["Find Shows"].waitForNonExistence(timeout: 5))

        // On the next visit, a star from before doesn't count.
        openAddMenu()
        app.buttons["Find Shows"].tap()
        XCTAssertTrue(waitForTopShows())
        XCTAssertTrue(invite.waitForExistence(timeout: 5), "a star from an earlier visit made Cassy cheer")
        XCTAssertFalse(cheer.exists)
        app.navigationBars["Find Shows"].buttons["Done"].tap()
        XCTAssertTrue(app.navigationBars["Find Shows"].waitForNonExistence(timeout: 5))

        let search = app.searchFields["Search shows"]
        search.tap()
        search.typeText("planet")
        XCTAssertTrue(app.buttons["Planet Money, NPR"].waitForExistence(timeout: 5))
        XCTAssertFalse(
            app.buttons.matching(identifier: "starButton").firstMatch.waitForExistence(timeout: 3),
            "directory shows in the Shows search")
        snapshot("26 Search Your Shows")

        // The row under the matches opens Find Shows with the same words, and Done comes back to the search.
        let searchPodcasts = app.buttons["searchPodcasts"]
        XCTAssertTrue(searchPodcasts.waitForExistence(timeout: 5))
        XCTAssertEqual(searchPodcasts.label, "Search podcasts for “planet”")
        snapshot("27 Search Podcasts Row")
        searchPodcasts.tap()
        XCTAssertTrue(app.navigationBars["Find Shows"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.searchFields["Search podcasts"].value as? String, "planet")
        XCTAssertTrue(app.buttons.matching(identifier: "starButton").firstMatch.waitForExistence(timeout: 15))
        app.navigationBars["Find Shows"].buttons["Done"].tap()
        XCTAssertTrue(app.navigationBars["Find Shows"].waitForNonExistence(timeout: 5))
        XCTAssertEqual(search.value as? String, "planet")
        XCTAssertTrue(app.buttons["Planet Money, NPR"].exists)

        // With no match, the message says so, and its button opens Find Shows with the words.
        search.tap()
        search.typeText("zzz")
        XCTAssertTrue(app.staticTexts["None of your shows match “planetzzz”"].waitForExistence(timeout: 5))
        XCTAssertFalse(searchPodcasts.exists)
        snapshot("28 None of Your Shows Match")
        app.buttons["Search Podcasts"].tap()
        XCTAssertTrue(app.navigationBars["Find Shows"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.searchFields["Search podcasts"].value as? String, "planetzzz")
        app.navigationBars["Find Shows"].buttons["Done"].tap()
        XCTAssertTrue(app.navigationBars["Find Shows"].waitForNonExistence(timeout: 5))
    }

    /// The row opens Find Shows with the words also when Find Shows hasn't opened before.
    @MainActor
    func testSearchPodcastsFirst() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES",
        ]
        app.launch()
        app.tabBars.buttons["Shows"].tap()
        subscribe(to: feed)
        XCTAssertTrue(app.buttons["Planet Money, NPR"].waitForExistence(timeout: 30))
        let search = app.searchFields["Search shows"]
        search.tap()
        search.typeText("planet")
        app.buttons["searchPodcasts"].tap()
        XCTAssertTrue(app.navigationBars["Find Shows"].waitForExistence(timeout: 5))
        snapshot("30 Find Shows Searching")
        XCTAssertEqual(app.searchFields["Search podcasts"].value as? String, "planet")
        XCTAssertFalse(app.staticTexts["Flipping through the shelves…"].exists, "the loading Cassy shows for a search")
        XCTAssertTrue(app.buttons.matching(identifier: "starButton").firstMatch.waitForExistence(timeout: 15))
    }

    /// A feed with an http address follows over https, from Find Shows (ציון 3, in Israel's store). A feed that can't
    /// be reached says so, with Report a Bug in the Add Show sheet.
    @MainActor
    func testFollowFailures() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES", "-chartCountry", "il",
        ]
        app.launch()
        app.tabBars.buttons["Shows"].tap()

        openAddMenu()
        app.buttons["Find Shows"].tap()
        let search = app.searchFields["Search podcasts"]
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("ציון 3")
        let name = NSPredicate(format: "label BEGINSWITH 'ציון 3'")
        let row = app.cells.containing(name).firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 30), "ציון 3 isn't in the search")
        row.buttons["subscribeButton"].tap()
        // A failed follow puts Follow back and shows the message.
        XCTAssertFalse(
            app.buttons["reportFollowFailure"].waitForExistence(timeout: 15), "the http feed didn't follow")
        XCTAssertEqual(row.buttons["subscribeButton"].label, "Unfollow")
        // While the search field is active, the bar shows only the search's Close.
        app.navigationBars["Find Shows"].buttons["Close"].tap()
        app.navigationBars["Find Shows"].buttons["Done"].tap()
        XCTAssertTrue(app.buttons.matching(name).firstMatch.waitForExistence(timeout: 30), "no ציון 3 in Shows")

        // A name under .invalid never resolves, so the phone is online and the feed still can't be reached.
        subscribe(to: "https://casterr.invalid/feed.xml")
        let message = app.staticTexts["Couldn't reach the show's feed. Check your connection, or try again later."]
        XCTAssertTrue(message.waitForExistence(timeout: 30))
        snapshot("29 Follow Failed")
        app.buttons["reportFollowFailure"].tap()
        XCTAssertTrue(app.navigationBars["Report a Bug"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Nothing personal in it"].exists)
        app.navigationBars["Report a Bug"].buttons.firstMatch.tap()
        XCTAssertTrue(message.waitForExistence(timeout: 5), "Back didn't return to the message")
        app.navigationBars["Add Show"].buttons["Cancel"].tap()
    }

    /// Follow, Star, the New episodes row and Settings show a tap at once, before the save lands.
    /// Each check reads the state right after the tap, with no waiting.
    @MainActor
    func testInstantControls() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenTip.star",
            "YES", "-hasSeenOnboarding", "NO",
        ]
        app.launch()
        // Onboarding's Find Shows stays open after a follow, unlike the Shows tab, which then shows the grid.
        app.buttons["Let's add some shows"].tap()
        XCTAssertTrue(waitForTopShows())

        // Find Shows: Follow shows Unfollow while the feed still downloads.
        let follow = app.buttons.matching(identifier: "subscribeButton").firstMatch
        follow.tap()
        XCTAssertEqual(follow.label, "Unfollow", "Follow waited for the feed")
        XCTAssertTrue(follow.isEnabled, "the row's buttons are disabled while saving")
        XCTAssertTrue(follow.wait(for: \.label, toEqual: "Unfollow", timeout: 40))
        let star = app.buttons.matching(identifier: "starButton").firstMatch
        star.tap()
        XCTAssertEqual(star.label, "Unstar", "Star waited for the save")

        // The show page: Star flips at once, and so does the New episodes row.
        app.buttons.matching(identifier: "directoryShow").firstMatch.tap()
        let starShow = app.buttons["starShow"]
        XCTAssertTrue(starShow.waitForExistence(timeout: 30))
        XCTAssertTrue(starShow.wait(for: \.label, toEqual: "Starred", timeout: 10))
        starShow.tap()
        XCTAssertEqual(starShow.label, "Star", "Star on the show page waited for the save")
        let newEpisodes = app.buttons["newEpisodesRow"]
        XCTAssertTrue(newEpisodes.waitForExistence(timeout: 10))
        newEpisodes.tap()
        choose("Skip")
        XCTAssertEqual(newEpisodes.value as? String, "Skip", "the row waited for the save")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.buttons["Done"].tap()

        // Settings: Keep downloaded shows the new choice at once.
        app.tabBars.buttons["Queue"].tap()
        app.navigationBars.buttons["Settings"].tap()
        let one = app.buttons["1"]
        XCTAssertTrue(one.waitForExistence(timeout: 5))
        one.tap()
        XCTAssertTrue(one.isSelected, "Keep downloaded waited for the save")
    }

    /// A long show draws its newest 30 episodes, then Show older episodes, which adds the next 30 below.
    @MainActor
    func testShowOlderEpisodes() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES",
        ]
        app.launch()
        app.tabBars.buttons["Shows"].tap()
        subscribe(to: feed)
        let tile = app.buttons["Planet Money, NPR"]
        XCTAssertTrue(tile.waitForExistence(timeout: 30))
        tile.tap()
        XCTAssertTrue(app.buttons.matching(identifier: "episode").firstMatch.waitForExistence(timeout: 30))
        // The long description folds to two lines with Show more, and a tap anywhere on it opens it.
        let description = app.buttons["showDescription"]
        XCTAssertTrue(description.waitForExistence(timeout: 5), "no Show more on a long description")
        XCTAssertTrue(description.label.contains("Show more"), description.label)
        description.tap()
        expectation(for: NSPredicate(format: "label CONTAINS 'Show less'"), evaluatedWith: description)
        waitForExpectations(timeout: 5)
        description.tap()
        let older = app.buttons["showOlder"]
        for _ in 0..<15 where !older.isHittable { app.swipeUp() }
        XCTAssertTrue(older.isHittable, "no Show older episodes after the first 30")
        snapshot("30 Show Older Episodes")
        older.tap()
        // The next 30 slide in above the row, so it's pushed off screen until the list scrolls again.
        XCTAssertTrue(older.waitForNonExistence(timeout: 2) || !older.isHittable, "Show older episodes added nothing")
        for _ in 0..<15 where !older.isHittable { app.swipeUp() }
        XCTAssertTrue(older.isHittable, "no Show older episodes after 60")
    }

    /// Play in order is the last new-episode row, on for a new follow; turned off, it stays off.
    @MainActor
    func testPlayInOrder() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES",
        ]
        app.launch()
        app.tabBars.buttons["Shows"].tap()
        subscribe(to: feed)
        let tile = app.buttons["Planet Money, NPR"]
        XCTAssertTrue(tile.waitForExistence(timeout: 30))
        tile.tap()
        let toggle = app.switches["playInOrder"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 30))
        XCTAssertTrue(toggle.waitForValue("1"), "Play in order starts off")
        XCTAssertGreaterThan(toggle.frame.minY, app.buttons["removedAfterRow"].frame.minY, "not the last row")
        XCTAssertTrue(app.staticTexts["Earlier episodes first. Turn it off for news."].exists)
        snapshot("43 Play In Order")

        toggle.switches.firstMatch.tap()
        XCTAssertTrue(toggle.waitForValue("0"), "didn't turn off")
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(tile.waitForExistence(timeout: 5))
        tile.tap()
        XCTAssertTrue(toggle.waitForExistence(timeout: 30))
        XCTAssertTrue(toggle.waitForValue("0"), "didn't stay off")

        app.buttons["newEpisodesRow"].tap()
        let caption = app.descendants(matching: .any).matching(
            NSPredicate(format: "label CONTAINS 'At the top of the Queue'"))
        XCTAssertTrue(caption.firstMatch.waitForExistence(timeout: 5), "old Play next caption")
        choose("Queue")
        XCTAssertTrue(app.buttons["removedAfterRow"].waitForNonExistence(timeout: 5))
        XCTAssertTrue(toggle.exists, "no Play in order on a Queue show")
        snapshot("44 Play In Order Queue")
    }

    /// Outside the United States, the heading switches the chart to the United States, and the choice is kept.
    @MainActor
    func testChartCountry() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-uiTesting", "-hasSeenTip.notifyStarred", "YES", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding",
            "YES", "-AppleLocale", "en_IL",
        ]
        app.launch()
        app.tabBars.buttons["Shows"].tap()
        XCTAssertTrue(waitForTopShows())

        // Start from the region, whatever an earlier run left.
        pickChart("Israel")
        XCTAssertTrue(waitForTopShows())
        XCTAssertTrue(app.buttons["chartCountry"].label.hasPrefix("Popular now · Israel"))
        pickChart("United States")
        XCTAssertTrue(waitForTopShows())
        XCTAssertTrue(app.buttons["chartCountry"].label.hasPrefix("Popular now · United States"))
        snapshot("27 Chart Country")

        app.terminate()
        app.launch()
        app.tabBars.buttons["Shows"].tap()
        XCTAssertTrue(waitForTopShows())
        XCTAssertTrue(
            app.buttons["chartCountry"].label.hasPrefix("Popular now · United States"), "the choice wasn't kept")

        // Both charts are saved now, so switching shows the other one at once, with no loading.
        pickChart("Israel")
        XCTAssertFalse(
            app.staticTexts["Flipping through the shelves…"].exists, "switching to a saved chart showed loading")
        XCTAssertTrue(app.buttons.matching(identifier: "starButton").firstMatch.waitForExistence(timeout: 1))
    }

    @MainActor
    private func pickChart(_ country: String) {
        let menu = app.buttons["chartCountry"]
        XCTAssertTrue(menu.waitForExistence(timeout: 5))
        menu.tap()
        let item = app.buttons[country]
        XCTAssertTrue(item.waitForExistence(timeout: 5))
        item.tap()
    }
}
