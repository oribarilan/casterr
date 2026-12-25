import AVFoundation
import CasterrCore
import SwiftUI
import os

/// A file in Shared with Casterr on its way to the share sheet: as it is, or as a video of the whole file.
enum FileShare: Identifiable {
    /// A copy of the file, named after the episode.
    case file(URL)
    case video(EpisodeInfo, file: URL)

    var id: String {
        switch self {
        case .file(let copy): copy.path()
        case .video(let episode, _): episode.key.rawValue
        }
    }

    /// The episode's title as a file name. The title can come from a file's tag, so nothing in it may act as a path.
    static func fileName(for title: String) -> String {
        var name = title.components(separatedBy: CharacterSet(charactersIn: "/\\:").union(.newlines))
            .joined(separator: "-")
            .trimmingCharacters(in: CharacterSet(charactersIn: ". "))
        // A file name can be 255 bytes with its extension, and one letter can be several bytes.
        while name.utf8.count > 200 { name.removeLast() }
        return name.isEmpty ? "Audio" : name
    }

    /// A copy of the file under the episode's title, in a temporary folder of its own. The copy takes no room
    /// and no time: the file system shares the bytes.
    static func namedCopy(of file: URL, title: String) -> URL? {
        let folder = FileManager.default.temporaryDirectory.appending(path: "Share-\(UUID().uuidString)")
        let copy = folder.appending(path: fileName(for: title)).appendingPathExtension(file.pathExtension)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try FileManager.default.copyItem(at: file, to: copy)
            return copy
        } catch {
            return nil
        }
    }
}

/// Share File and Share as Video, for a menu.
struct FileShareButtons: View {
    @Environment(AppModel.self) private var model
    let episode: EpisodeInfo
    @Binding var sharing: FileShare?

    var body: some View {
        if let file = model.sharedStore?.file(for: episode.audioURL) {
            Button("Share File", systemImage: "waveform") {
                if let copy = FileShare.namedCopy(of: file, title: episode.title) {
                    sharing = .file(copy)
                } else {
                    model.cassyToast = CassyMessage(job: .error, text: "I couldn't get that file ready to share.")
                }
            }
            Button("Share as Video", systemImage: "film") { sharing = .video(episode, file: file) }
        }
    }
}

extension View {
    /// Opens the share sheet for a file, or makes its video first.
    func fileShareSheet(_ sharing: Binding<FileShare?>) -> some View {
        sheet(item: sharing) { share in
            switch share {
            case .file(let copy):
                ActivityView(items: [copy]) { sharing.wrappedValue = nil }
                    .ignoresSafeArea()
                    .onDisappear { try? FileManager.default.removeItem(at: copy.deletingLastPathComponent()) }
            case .video(let episode, let file):
                FileVideoSheet(episode: episode, file: file)
            }
        }
    }
}

/// Makes a square video of a whole file, with progress and Cancel, then opens the share sheet with it.
private struct FileVideoSheet: View {
    @Observable @MainActor final class Making {
        var progress = 0.0
        var failed = false
    }

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let episode: EpisodeInfo
    let file: URL

    @State private var making = Making()
    @State private var work: Task<Void, Never>?
    @State private var sharing: ClipShare?
    private static let log = Logger(subsystem: "sh.oribi.Casterr", category: "clips")

    var body: some View {
        VStack(spacing: 14) {
            CassyView(job: making.failed ? .error : .loading, size: 90)
            Text(making.failed ? "The video wasn't finished." : "Making your video")
                .font(.headline)
            if making.failed {
                Button("Try Again", action: start)
                    .buttonStyle(.borderedProminent)
            } else {
                ProgressView(value: making.progress)
                    .accessibilityIdentifier("videoProgress")
                Text("Keep Casterr open until it's ready.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Button("Cancel", role: .cancel) { dismiss() }
                .padding(.top, 4)
        }
        .multilineTextAlignment(.center)
        .padding(24)
        .presentationDetents([.height(330)])
        .onAppear(perform: start)
        .onDisappear { work?.cancel() }
        .sheet(item: $sharing) { share in
            ActivityView(items: [ClipItem(share), share.text]) { dismiss() }
                .ignoresSafeArea()
                .onDisappear { try? FileManager.default.removeItem(at: share.video) }
        }
    }

    private func start() {
        making.failed = false
        making.progress = 0
        work?.cancel()
        work = Task { [making] in
            do {
                let length = try await AVURLAsset(url: file).load(.duration).seconds
                // No art: the picture draws Cassy at full size, sharper than the show's saved art.
                let renderer = ImageRenderer(
                    content: ClipFrame(art: nil, side: CGFloat(ClipVideo.side), badge: "Shared from\nCasterr"))
                renderer.scale = 1
                guard let frame = renderer.cgImage, length.isFinite, length > 0 else {
                    throw ClipProblem.needsDownload
                }
                let video = try await ClipVideo.make(
                    0...length, of: ClipAudio(file: file, start: 0, isTemporary: false), frame: frame,
                    named: FileShare.fileName(for: episode.title)
                ) { value in
                    Task { @MainActor in making.progress = max(making.progress, value) }
                }
                // Cancel can come as the video ends, and then nothing shares it.
                guard !Task.isCancelled else {
                    try? FileManager.default.removeItem(at: video)
                    return
                }
                sharing = ClipShare(video: video, text: episode.title, link: nil, frame: UIImage(cgImage: frame))
            } catch {
                // iOS stops the encoder when Casterr leaves the screen; Cancel just closes the sheet.
                guard !Task.isCancelled else { return }
                Self.log.error("File video failed: \(error)")
                making.failed = true
            }
        }
    }
}
