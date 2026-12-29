import Foundation

enum HTMLText {
    /// The names that feeds use: punctuation, a few signs, and the accented Latin letters.
    private static let namedEntities: [Substring: String] = {
        var entities: [Substring: String] = [
            "amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'", "nbsp": " ",
            "mdash": "\u{2014}", "ndash": "\u{2013}", "hellip": "\u{2026}", "lsquo": "\u{2018}", "rsquo": "\u{2019}",
            "ldquo": "\u{201C}", "rdquo": "\u{201D}", "laquo": "\u{AB}", "raquo": "\u{BB}", "bull": "\u{2022}",
            "middot": "\u{B7}", "copy": "\u{A9}", "reg": "\u{AE}", "trade": "\u{2122}", "deg": "\u{B0}",
            "euro": "\u{20AC}", "pound": "\u{A3}", "times": "\u{D7}",
        ]
        // Each name with its letter at the end.
        for entry in accentedLetters.split(whereSeparator: \.isWhitespace) {
            entities[entry.dropLast()] = String(entry.suffix(1))
        }
        return entities
    }()

    private static let accentedLetters = """
        AgraveÀ AacuteÁ AcircÂ AtildeÃ AumlÄ AringÅ AEligÆ CcedilÇ EgraveÈ EacuteÉ EcircÊ EumlË IgraveÌ
        IacuteÍ IcircÎ IumlÏ ETHÐ NtildeÑ OgraveÒ OacuteÓ OcircÔ OtildeÕ OumlÖ OslashØ UgraveÙ UacuteÚ
        UcircÛ UumlÜ YacuteÝ THORNÞ szligß agraveà aacuteá acircâ atildeã aumlä aringå aeligæ ccedilç
        egraveè eacuteé ecircê eumlë igraveì iacuteí icircî iumlï ethð ntildeñ ograveò oacuteó ocircô
        otildeõ oumlö oslashø ugraveù uacuteú ucircû uumlü yacuteý thornþ yumlÿ
        """

    /// The text of an HTML description on one line, or nil when nothing is left.
    static func plain(_ html: String?) -> String? {
        guard let html else { return nil }
        let text = decodingEntities(html.replacing(/<[^<>]+>/, with: " "))
            .replacing(/\s+/, with: " ").trimmingCharacters(in: .whitespaces)
        return text.isEmpty ? nil : text
    }

    /// Decodes named entities and decimal and hex numbers in one pass, so `&amp;lt;` stays `&lt;`. An entity that
    /// is no character stays as text.
    static func decodingEntities(_ text: String) -> String {
        text.replacing(/&(?:#[xX]([0-9a-fA-F]+)|#([0-9]+)|([a-zA-Z][a-zA-Z0-9]*));/) { match in
            if let name = match.3 { return namedEntities[name] ?? String(match.0) }
            let value = match.1.flatMap { UInt32($0, radix: 16) } ?? match.2.flatMap { UInt32($0) }
            return value.flatMap(Unicode.Scalar.init).map { String($0) } ?? String(match.0)
        }
    }
}
