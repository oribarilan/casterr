import Testing

@testable import CasterrCore

struct HTMLTextTests {
    @Test func eachEntityDecodesOnce() {
        #expect(HTMLText.decodingEntities("&amp;lt;") == "&lt;")
        #expect(HTMLText.decodingEntities("&#38;lt;") == "&lt;")
        #expect(HTMLText.decodingEntities("&amp;#39;") == "&#39;")
        #expect(HTMLText.decodingEntities("Q&amp;A &lt;3 &quot;hi&quot; &unknown;") == "Q&A <3 \"hi\" &unknown;")
    }

    @Test func decimalAndHexNumbersDecode() {
        #expect(HTMLText.decodingEntities("Don&#8217;t") == "Don\u{2019}t")
        #expect(HTMLText.decodingEntities("Don&#x2019;t") == "Don\u{2019}t")
    }

    @Test func accentedLettersAndSignsDecode() {
        #expect(
            HTMLText.decodingEntities("Caf&eacute; &Uuml;ber &szlig; &yuml; &copy; &euro;5") == "Café Über ß ÿ © €5")
    }

    @Test func numberThatIsNoCharacterStaysAsText() {
        #expect(HTMLText.decodingEntities("&#99999999;") == "&#99999999;")
    }
}
