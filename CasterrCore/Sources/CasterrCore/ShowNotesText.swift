import Foundation

/// Turns an episode's HTML description into text with paragraphs and links. It never loads anything: pictures,
/// styles and every tag it doesn't know are dropped.
enum ShowNotesText {
    /// Longer notes are cut. The longest in twelve real feeds had 27,000 characters, and a broken or hostile feed can
    /// send millions, which take seconds to search for addresses.
    private static let longest = 50_000

    /// Nil when the description has no text.
    static func attributed(_ html: String?) -> AttributedString? {
        guard let html else { return nil }
        let source = html.prefix(longest)
            .replacing(/(?is)<!--.*?(?:-->|\z)|<(script|style)\b.*?(?:<\/\1\s*>|\z)/, with: "")
        // Without tags that break lines, the feed's own line breaks are the paragraphs.
        let keepsNewlines = !source.contains(/(?i)<(?:br|p|div|li)\b/)
        var writer = Writer(keepsNewlines: keepsNewlines)
        var textStart = source.startIndex
        for match in source.matches(of: /<(\/?)([a-zA-Z][a-zA-Z0-9]*+)([^<>]*+)>/) {
            writer.write(source[textStart..<match.range.lowerBound])
            writer.apply(tag: match.2.lowercased(), closing: !match.1.isEmpty, attributes: match.3)
            textStart = match.range.upperBound
        }
        writer.write(source[textStart...])
        guard !writer.text.characters.isEmpty else { return nil }
        return linkingAddresses(in: writer.text)
    }

    /// Only web and mail addresses are links, because the feed can hold any address.
    private static func link(_ address: String) -> URL? {
        guard let url = URL(string: address.trimmingCharacters(in: .whitespacesAndNewlines)) else { return nil }
        switch url.scheme?.lowercased() {
        case "http", "https": return url.host()?.isEmpty == false ? url : nil
        case "mailto": return url
        default: return nil
        }
    }

    /// Links the addresses that the feed wrote as plain text.
    private static func linkingAddresses(in text: AttributedString) -> AttributedString {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else {
            return text
        }
        var linked = text
        let plain = String(text.characters)
        for match in detector.matches(in: plain, range: NSRange(plain.startIndex..., in: plain)) {
            guard let url = match.url.flatMap({ link($0.absoluteString) }),
                let range = Range(match.range, in: linked),
                linked[range].runs.allSatisfy({ $0.link == nil })
            else { continue }
            linked[range].link = url
        }
        return linked
    }

    /// Collects the text, one space between words and at most one empty line between paragraphs.
    private struct Writer {
        let keepsNewlines: Bool
        private(set) var text = AttributedString()
        /// Line breaks to write before the next word, so none are left at the end.
        private var breaks = 0
        private var listDepth = 0
        private var needsSpace = false
        private var startsItem = false
        private var link: URL?

        init(keepsNewlines: Bool) {
            self.keepsNewlines = keepsNewlines
        }

        mutating func apply(tag: String, closing: Bool, attributes: Substring) {
            switch tag {
            case "br": breaks = min(breaks + 1, 2)
            case "ul", "ol":
                if closing { listDepth = max(listDepth - 1, 0) }
                breakParagraph()
                if !closing { listDepth += 1 }
            case "p", "blockquote", "h1", "h2", "h3", "h4", "h5", "h6", "hr", "figure": breakParagraph()
            case "div", "tr": breaks = max(breaks, 1)
            case "td", "th": needsSpace = true
            case "li":
                breaks = max(breaks, 1)
                startsItem = !closing
            case "a": link = closing ? nil : address(in: attributes)
            default: break
            }
        }

        /// An empty line, except inside a list, whose items stay together.
        private mutating func breakParagraph() {
            breaks = max(breaks, listDepth > 0 ? 1 : 2)
        }

        mutating func write(_ html: Substring) {
            let decoded = HTMLText.decodingEntities(String(html))
            guard keepsNewlines else { return writeLine(decoded) }
            for (index, line) in decoded.split(separator: /\r\n|\r|\n/, omittingEmptySubsequences: false).enumerated() {
                if index > 0 { breaks = min(breaks + 1, 2) }
                writeLine(String(line))
            }
        }

        private mutating func writeLine(_ line: String) {
            let words = line.split(whereSeparator: \.isWhitespace).joined(separator: " ")
            guard !words.isEmpty else {
                needsSpace = needsSpace || !line.isEmpty
                return
            }
            var lead = ""
            if !text.characters.isEmpty {
                if breaks > 0 {
                    lead = String(repeating: "\n", count: breaks)
                } else if needsSpace || line.first?.isWhitespace == true {
                    lead = " "
                }
            }
            if startsItem { lead += "\u{2022} " }
            // A space between two parts of one link belongs to the link.
            let continuesLink = lead == " " && link != nil && text.runs.last?.link == link
            text += AttributedString(continuesLink ? "" : lead)
            var run = AttributedString(continuesLink ? lead + words : words)
            run.link = link
            text += run
            breaks = 0
            startsItem = false
            needsSpace = line.last?.isWhitespace == true
        }

        private func address(in attributes: Substring) -> URL? {
            guard
                let match = attributes.firstMatch(of: /(?i)(?:^|[\s"'])href\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"']+))/),
                let address = match.1 ?? match.2 ?? match.3
            else { return nil }
            return ShowNotesText.link(HTMLText.decodingEntities(String(address)))
        }
    }
}
