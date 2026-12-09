import Foundation
import Testing

@testable import CasterrCore

struct PlaybackProblemTests {
    /// How AVFoundation reports a network failure: its own error, with the URL error under it.
    private func wrapped(_ code: URLError.Code) -> NSError {
        NSError(domain: "AVFoundationErrorDomain", code: -11800, userInfo: [NSUnderlyingErrorKey: URLError(code)])
    }

    @Test func offline() {
        #expect(PlaybackProblem(URLError(.notConnectedToInternet)) == .offline)
        #expect(PlaybackProblem(wrapped(.notConnectedToInternet)) == .offline)
        #expect(PlaybackProblem(wrapped(.dataNotAllowed)) == .offline)
    }

    @Test func connectionDropped() {
        for code: URLError.Code in [.timedOut, .networkConnectionLost, .cannotConnectToHost, .cannotFindHost] {
            #expect(PlaybackProblem(URLError(code)) == .connectionDropped)
            #expect(PlaybackProblem(wrapped(code)) == .connectionDropped)
        }
    }

    @Test func anythingElseSaysTheAudioMayHaveMoved() {
        #expect(PlaybackProblem(URLError(.badServerResponse)) == .other)
        #expect(PlaybackProblem(NSError(domain: "AVFoundationErrorDomain", code: -11828)) == .other)
        #expect(PlaybackProblem.other.message == "This episode wouldn't play. Its audio may have moved.")
    }
}
