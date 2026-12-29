import Foundation
import Testing

@testable import CasterrCore

struct ReleaseDateTextTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Jerusalem")!
        return calendar
    }()

    /// The text for a December 2026 day and hour, read on 29 December 2026 at 08:00.
    private func text(day: Int, hour: Int = 12) -> String {
        func date(_ day: Int, _ hour: Int) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
        }
        return ReleaseDateText.text(
            date(day, hour), now: date(29, 8), calendar: calendar, locale: Locale(identifier: "en_GB"))
    }

    @Test func theFirstWeekCountsDays() {
        #expect(text(day: 29, hour: 0) == "Today")
        #expect(text(day: 28) == "Yesterday")
        #expect(text(day: 27) == "2 days ago")
        #expect(text(day: 23) == "6 days ago")
    }

    @Test func lateLastNightIsYesterday() {
        #expect(text(day: 28, hour: 23) == "Yesterday")
    }

    @Test func aWeekOrOlderShowsTheDate() {
        #expect(text(day: 22) == "22 Dec 2026")
        #expect(text(day: 1) == "1 Dec 2026")
    }

    @Test func aDateInTheFutureShowsTheDate() {
        #expect(text(day: 30) == "30 Dec 2026")
        #expect(text(day: 29, hour: 20) == "Today")
    }
}
