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
}
