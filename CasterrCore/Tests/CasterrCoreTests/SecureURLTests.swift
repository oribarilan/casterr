import Foundation
import Testing

@testable import CasterrCore

struct SecureURLTests {
    @Test(arguments: [
        ("http://tziun3.co.il/?feed=podcast", "https://tziun3.co.il/?feed=podcast"),
        ("HTTP://example.com/a.mp3", "https://example.com/a.mp3"),
        ("http://example.com:8080/feed/path?x=1&y=2", "https://example.com:8080/feed/path?x=1&y=2"),
        ("https://example.com/feed", "https://example.com/feed"),
        ("file:///tmp/a.mp3", "file:///tmp/a.mp3"),
    ])
    func loadsOverHTTPS(address: String, loaded: String) {
        #expect(URL(string: address)!.secure.absoluteString == loaded)
    }
}
