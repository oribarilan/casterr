import Foundation

extension URL {
    /// The address to load: `http` becomes `https`, because iOS refuses plain http and it would travel unencrypted.
    /// Every other address, `https` and files included, stays as it is. Stored addresses keep their scheme.
    public var secure: URL {
        guard scheme?.lowercased() == "http", var components = URLComponents(url: self, resolvingAgainstBaseURL: false)
        else { return self }
        components.scheme = "https"
        return components.url ?? self
    }
}
