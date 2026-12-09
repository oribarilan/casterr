import Foundation

/// Why an episode's audio failed, for Cassy's toast. AVFoundation often wraps the network error, so this
/// looks at the error and the errors under it.
enum PlaybackProblem: Equatable {
    case offline
    case connectionDropped
    case other

    init(_ error: any Error) {
        let codes = Self.chain(error as NSError).filter { $0.domain == NSURLErrorDomain }.map(\.code)
        let offline = [URLError.notConnectedToInternet, .dataNotAllowed].map(\.rawValue)
        let dropped = [
            URLError.timedOut, .networkConnectionLost, .cannotConnectToHost, .cannotFindHost, .dnsLookupFailed,
        ]
        .map(\.rawValue)
        if codes.contains(where: offline.contains) {
            self = .offline
        } else if codes.contains(where: dropped.contains) {
            self = .connectionDropped
        } else {
            self = .other
        }
    }

    var message: String {
        switch self {
        case .offline: "You're offline, and this one isn't downloaded yet."
        case .connectionDropped: "The connection dropped before the audio came. Press play to try again."
        case .other: "This episode wouldn't play. Its audio may have moved."
        }
    }

    /// The error, then each error under it.
    private static func chain(_ error: NSError) -> [NSError] {
        [error] + error.underlyingErrors.flatMap { chain($0 as NSError) }
    }
}
