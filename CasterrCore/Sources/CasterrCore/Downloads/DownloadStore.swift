import Foundation

/// Downloaded episode files. A file exists only once its download is complete,
/// so the folder's contents are the only download state.
public struct DownloadStore: Sendable {
    public let folder: URL

    public init(folder: URL) {
        self.folder = folder
    }

    /// `Application Support/Downloads`, excluded from iCloud backup.
    public static func standard() throws -> DownloadStore {
        DownloadStore(folder: try FileManager.default.supportFolderWithoutBackup(named: "Downloads"))
    }

    /// The file name without its extension: the SHA-256 hex of the episode key.
    public static func stem(for key: EpisodeKey) -> String {
        key.rawValue.sha256Hex
    }

    /// Where the episode's file goes. Keeps the audio URL's extension, which `AVPlayer` uses to detect the type.
    public func file(for key: EpisodeKey, audioURL: URL) -> URL {
        let ext = audioURL.pathExtension.isEmpty ? "mp3" : audioURL.pathExtension
        return folder.appending(path: "\(Self.stem(for: key)).\(ext)")
    }

    /// The episode's file, if its download is complete. A feed can change the audio's file type after the download,
    /// so a file with the episode's name counts whatever its extension.
    public func localFile(for key: EpisodeKey, audioURL: URL) -> URL? {
        let url = file(for: key, audioURL: audioURL)
        if FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) { return url }
        let stem = Self.stem(for: key)
        return files().first { $0.deletingPathExtension().lastPathComponent == stem }
    }

    /// Moves a finished download into place, replacing any older file of the episode.
    public func save(_ downloaded: URL, for key: EpisodeKey, audioURL: URL) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        delete(stem: Self.stem(for: key))
        try FileManager.default.moveItem(at: downloaded, to: file(for: key, audioURL: audioURL))
    }

    /// Bytes of downloaded files.
    public var size: Int { FileManager.default.size(ofFolder: folder) }

    /// The stems of the files in the folder.
    public func stems() -> [String] {
        files().map { $0.deletingPathExtension().lastPathComponent }
    }

    /// Deletes every file with this stem.
    public func delete(stem: String) {
        for file in files() where file.deletingPathExtension().lastPathComponent == stem {
            try? FileManager.default.removeItem(at: file)
        }
    }

    private func files() -> [URL] {
        (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
    }
}
