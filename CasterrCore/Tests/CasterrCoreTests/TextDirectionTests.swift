import CoreText
import Foundation
import Testing

@testable import CasterrCore

struct TextDirectionTests {
    @Test func aTitleFollowsItsFirstLetter() {
        #expect("12: חיות כיס".startsRightToLeft)
        #expect(!"Hayot Kiss חיות כיס".startsRightToLeft)
        #expect(!"2026".startsRightToLeft)
    }

    @Test func notesFollowMostOfTheirLetters() {
        #expect("OpenAI הודיעה השבוע על מודל חדש, ואנחנו שואלים מה זה אומר".isMostlyRightToLeft)
        #expect(!"This week: חיות כיס, a show about money in Israel".isMostlyRightToLeft)
        #expect(!"".isMostlyRightToLeft)
        #expect(!"2026".isMostlyRightToLeft)
    }

    @Test(arguments: ["בזמן שעבדתם", "Planet Money", "99% Invisible", "חיות כיס Money"])
    func `a show's name comes first, and the English after it stays in reading order`(show: String) throws {
        let name = show.keepingOwnDirection
        let drawn = CTLineCreateWithAttributedString(NSAttributedString(string: "\(name) · 33 min left"))
        func position(_ index: Int) -> CGFloat { CTLineGetOffsetForStringIndex(drawn, index, nil) }

        let nameEnd = name.utf16.count
        let rest = (nameEnd..<nameEnd + " · 33 min left".utf16.count).map(position)
        #expect(rest == rest.sorted())
        #expect(try #require((0..<nameEnd).map(position).max()) <= rest[1])
    }
}
