import Foundation

public enum FeedFetchError: Error, Equatable {
    case network(URLError)
    case httpStatus(Int)
}

/// Fetches a feed body with a plain GET, over https also for an `http` address.
public struct FeedFetcher: Sendable {
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func fetch(_ url: URL) async throws(FeedFetchError) -> Data {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url.secure)
        } catch {
            throw .network(error as? URLError ?? URLError(.unknown))
        }
        guard let http = response as? HTTPURLResponse else { throw .network(URLError(.badServerResponse)) }
        guard (200..<300).contains(http.statusCode) else { throw .httpStatus(http.statusCode) }
        return data
    }

    /// The feed body, or nil when it is over `limit` bytes. Stops at the limit, so a huge feed never sits in
    /// memory: for the share extension, which iOS stops when it holds too much.
    public func fetch(_ url: URL, upTo limit: Int) async throws(FeedFetchError) -> Data? {
        do {
            let (bytes, response) = try await session.bytes(from: url.secure)
            guard let http = response as? HTTPURLResponse else {
                throw FeedFetchError.network(URLError(.badServerResponse))
            }
            guard (200..<300).contains(http.statusCode) else { throw FeedFetchError.httpStatus(http.statusCode) }
            // The length is of the body as sent, which can be compressed, so the bytes are counted too.
            var tooBig = response.expectedContentLength > Int64(limit)
            var data = Data()
            if !tooBig {
                for try await byte in bytes {
                    data.append(byte)
                    if data.count > limit {
                        tooBig = true
                        break
                    }
                }
            }
            guard !tooBig else {
                bytes.task.cancel()
                return nil
            }
            return data
        } catch let error as FeedFetchError {
            throw error
        } catch {
            throw .network(error as? URLError ?? URLError(.unknown))
        }
    }
}
