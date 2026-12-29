import Foundation

/// An episode's release date in words: "Today", "Yesterday" or "2 days ago" in its first week, then "24 Dec 2026".
public enum ReleaseDateText {
    /// Counts days on the calendar, so an episode from late last night is from yesterday.
    public static func text(
        _ date: Date, now: Date = .now, calendar: Calendar = .current, locale: Locale = .current
    ) -> String {
        let days = calendar.dateComponents(
            [.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: now)
        ).day
        guard let days, (0..<7).contains(days) else {
            return date.formatted(
                Date.FormatStyle(
                    date: .abbreviated, time: .omitted, locale: locale, calendar: calendar,
                    timeZone: calendar.timeZone))
        }
        return days == 0 ? "Today" : days == 1 ? "Yesterday" : "\(days) days ago"
    }
}
