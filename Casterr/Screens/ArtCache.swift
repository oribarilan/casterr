import CasterrCore
import CryptoKit
import UIKit

/// Show art, kept once loaded: originals in the 300 MB download cache, read without asking the server again;
/// shrunk copies as small files, so a launch doesn't shrink 3000-pixel art again; decoded images in memory,
/// so lists don't flash the placeholder; and one copy of each followed show's art outside the caches, which iOS
/// can empty, so it shows offline at any size.
@MainActor
enum ArtCache {
    private static let memory = NSCache<NSString, UIImage>()
    private static let folder = URL.cachesDirectory.appending(path: "Art")
    private static let kept = KeptArt()
    /// Wide enough for Now Playing's 280-point art at 3x.
    private static let keptPixels: CGFloat = 900

    /// Bytes of shrunk copies on disk.
    static var diskSize: Int { FileManager.default.size(ofFolder: folder) }

    /// The decoded art already in memory, if any.
    static func inMemory(_ url: URL, pixels: CGFloat) -> UIImage? {
        memory.object(forKey: key(url, pixels))
    }

    /// The art at `url`, shrunk to `pixels` wide. Nil when it can't be loaded.
    static func image(for url: URL, pixels: CGFloat) async -> UIImage? {
        let key = key(url, pixels)
        if let image = memory.object(forKey: key) { return image }
        let file = folder.appending(
            path: SHA256.hash(data: Data((key as String).utf8)).map { String(format: "%02x", $0) }.joined())
        if let saved = UIImage(contentsOfFile: file.path(percentEncoded: false)),
            let image = await saved.byPreparingForDisplay()
        {
            memory.setObject(image, forKey: key)
            return image
        }
        // The kept copy makes any size offline. Without one, download the art and keep a copy.
        let full: UIImage
        if let data = kept.data(for: url), let image = UIImage(data: data) {
            full = image
        } else if let image = await download(url) {
            full = image
        } else {
            return nil
        }
        let image = await shrink(full, to: pixels)
        memory.setObject(image, forKey: key)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try? image.jpegData(compressionQuality: 0.85)?.write(to: file, options: .atomic)
        return image
    }

    /// Downloads art not yet kept, so it shows at once later, offline too.
    static func keep(_ urls: [URL]) {
        for url in urls { Task { _ = await data(for: url) } }
    }

    /// Keeps a copy of the art at `urls`, outside the caches iOS empties, and deletes every other kept copy.
    /// One download at a time, only for art with no copy yet.
    static func keepOnly(_ urls: [URL]) async {
        kept.keepOnly(Set(urls))
        for url in kept.missing(from: urls) { _ = await download(url) }
    }

    /// Forgets every cached image, except the kept copies of followed shows' art. Feeds and charts download again
    /// when needed.
    static func clear() {
        memory.removeAllObjects()
        URLCache.shared.removeAllCachedResponses()
        try? FileManager.default.removeItem(at: folder)
    }

    private static func key(_ url: URL, _ pixels: CGFloat) -> NSString {
        "\(Int(pixels.rounded(.up))) \(url.absoluteString)" as NSString
    }

    /// Downloads the art at `url` and keeps a copy big enough for Now Playing. Nil when it can't be loaded.
    private static func download(_ url: URL) async -> UIImage? {
        guard let data = await data(for: url), let full = UIImage(data: data) else { return nil }
        let copy = await shrink(full, to: keptPixels)
        let kept = kept
        Task.detached(priority: .utility) {
            if let jpeg = copy.jpegData(compressionQuality: 0.85) { kept.save(jpeg, for: url) }
        }
        return full
    }

    /// `image` at most `pixels` wide. Feeds often carry 3000-pixel art; shrinking keeps memory small and decodes it
    /// off the main thread.
    private static func shrink(_ image: UIImage, to pixels: CGFloat) async -> UIImage {
        let side = min(max(pixels.rounded(.up), 1), image.size.width * image.scale)
        let size = CGSize(width: side, height: side * image.size.height / max(image.size.width, 1))
        return await image.byPreparingThumbnail(ofSize: size) ?? image
    }

    private static func data(for url: URL) async -> Data? {
        let request = URLRequest(url: url.secure, cachePolicy: .returnCacheDataElseLoad)
        return try? await URLSession.shared.data(for: request).0
    }
}
