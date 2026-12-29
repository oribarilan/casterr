import Foundation
import Testing

@testable import CasterrCore

struct ShowNotesTextTests {
    private func text(_ html: String?) -> String? {
        ShowNotesText.attributed(html).map { String($0.characters) }
    }

    /// Each link's words and address.
    private func links(_ html: String) -> [String: String] {
        guard let notes = ShowNotesText.attributed(html) else { return [:] }
        return Dictionary(
            notes.runs.compactMap { run in
                run.link.map { (String(notes[run.range].characters), $0.absoluteString) }
            }, uniquingKeysWith: +)
    }

    @Test func paragraphsAndLineBreaksStay() {
        #expect(text("<p>One\n  line.</p>\n<p>Two.</p>") == "One line.\n\nTwo.")
        #expect(text("One.<br>Two.<br /><br/><br/>Three.") == "One.\nTwo.\n\nThree.")
        #expect(text("<div>One.</div><div>Two.</div>") == "One.\nTwo.")
    }

    @Test func listsGetBullets() {
        #expect(
            text("<p>Links:</p><ul>\n<li>One</li>\n<li><p>Two</p></li></ul><p>End</p>")
                == "Links:\n\n• One\n• Two\n\nEnd")
        #expect(text("<ul><li>One</li><li>Two</li></ul>") == "• One\n• Two")
        #expect(
            text("<ul><li>One<ul><li>Two</li></ul></li><li>Three</li></ul><p>End</p>") == "• One\n• Two\n• Three\n\nEnd"
        )
    }

    @Test func plainTextKeepsItsOwnLineBreaks() {
        #expect(text("One.\nTwo.\r\n\r\n\r\nThree.") == "One.\nTwo.\n\nThree.")
        #expect(text("See <a href=\"https://a.example\">this</a>.\nBye.") == "See this.\nBye.")
    }

    @Test func wordsAroundTagsKeepTheirSpaces() {
        #expect(
            text("<p>When he wrote <i>Messiah</i> (in 24 days), <b>Handel</b>won.</p>")
                == "When he wrote Messiah (in 24 days), Handelwon.")
        #expect(text("One<b> </b>two") == "One two")
    }

    @Test func entitiesDecode() {
        #expect(text("<p>Q&amp;A&nbsp;&mdash; Don&#8217;t &hellip;</p>") == "Q&A \u{2014} Don\u{2019}t \u{2026}")
        #expect(text("<p>1 &lt; 2 and &lt;b&gt;</p>") == "1 < 2 and <b>")
    }

    @Test func linksKeepTheirAddress() {
        #expect(
            links("<p><a href=\"https://a.example/x?a=1&amp;b=2\">A <em>study</em></a>, end</p>") == [
                "A study": "https://a.example/x?a=1&b=2"
            ])
        #expect(links("<a target=_blank href='http://b.example'>B</a>") == ["B": "http://b.example"])
        #expect(links("<a href=\"mailto:hi@c.example\">Write</a>") == ["Write": "mailto:hi@c.example"])
    }

    @Test func addressesInPlainTextBecomeLinks() {
        #expect(
            links("<p>See https://example.com/study.</p>") == [
                "https://example.com/study": "https://example.com/study"
            ])
        #expect(links("Mail hi@example.com") == ["hi@example.com": "mailto:hi@example.com"])
        // The words of a link can be an address too. The link's own address wins.
        #expect(links("<a href=\"https://a.example/ref\">example.com</a>") == ["example.com": "https://a.example/ref"])
    }

    @Test(arguments: [
        "javascript:alert(1)", "JavaScript:alert(1)", "file:///etc/passwd", "casterr://x", "rdar:123", "/about",
        "https://",
        "java&#10;script:alert(1)", "",
    ])
    func otherAddressesStayPlain(_ address: String) {
        let html = "<p><a href=\"\(address)\">Tap me</a> now</p>"
        #expect(text(html) == "Tap me now")
        #expect(links(html).isEmpty)
    }

    @Test func picturesScriptsStylesAndCommentsAreDropped() {
        #expect(text("<p>One<img src=\"https://a.example/pixel.gif\"/> two</p>") == "One two")
        #expect(
            text("<style>p { color: red }</style><script>\nif (a < b) {}\n</script><!-- <p>no</p> --><p>Yes</p>")
                == "Yes")
    }

    @Test func hebrewStays() {
        #expect(text("<p dir=\"rtl\">חיות כיס חוגגת עשור.</p><p>להתראות</p>") == "חיות כיס חוגגת עשור.\n\nלהתראות")
    }

    @Test(arguments: [nil, "", " \n ", "<p> </p><br>", "<p>&nbsp;</p>", "<img src=\"https://a.example/x.png\">"])
    func noTextIsNil(_ html: String?) {
        #expect(text(html) == nil)
    }

    @Test func tableCellsStayApart() {
        #expect(text("<table><tr><td>One</td><td>Two</td></tr><tr><td>Three</td></tr></table>") == "One Two\nThree")
    }

    @Test func aLinkReadsItsOwnHref() {
        #expect(
            links("<a data-href=\"https://b.example\" href=\"https://a.example\">A</a>") == ["A": "https://a.example"])
        #expect(links("<a target=\"_blank\"href=\"https://a.example\">A</a>") == ["A": "https://a.example"])
    }

    /// Each of these took seconds when the search started again at every opening.
    @Test(.timeLimit(.minutes(1)), arguments: ["<style>", "<!--", "<a ", "<", "<p", "http://", "&", "<a href=\""])
    func hostileNotesStayFast(_ piece: String) {
        let html = String(repeating: piece, count: 400_000 / piece.count)
        let time = ContinuousClock().measure { _ = ShowNotesText.attributed(html) }
        #expect(time < .seconds(5), "\(piece) took \(time)")
    }

    @Test func brokenHTMLKeepsItsWords() {
        #expect(text("<p>One <a href=\"https://a.example\">two") == "One two")
        #expect(text("1 < 2 but 3 > 2") == "1 < 2 but 3 > 2")
    }
}
