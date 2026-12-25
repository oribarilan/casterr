import AVFoundation
import CasterrCore
import UIKit
import os

/// A file holding a clip's audio. Its time zero is `start` in the episode.
struct ClipAudio: Sendable {
    let file: URL
    let start: TimeInterval
    /// A fetched part of a stream, deleted when the editor closes.
    let isTemporary: Bool
}

/// The clip editor's audio: the file, and the span's bars and quiet gaps.
struct ClipSpan: Sendable {
    let audio: ClipAudio
    let bars: [Float]
    let gaps: [TimeInterval]
}

/// Why the editor can't make a clip.
enum ClipProblem: Error {
    /// An M4A, a variable-bitrate MP3, a server that can't send part of a file, or no duration.
    case needsDownload
    case offline
}

/// Gets the editor's two minutes from what the player loaded: the downloaded file, or a ranged fetch of a
/// constant-bitrate MP3 stream with AVPlayer's own User-Agent.
enum ClipFetcher {
    static let barCount = 120
    static let sampleRate = 44_100.0
    private static let log = Logger(subsystem: "sh.oribi.Casterr", category: "clips")

    static func span(of url: URL, window: ClipWindow) async throws(ClipProblem) -> ClipSpan {
        let started = Date.now
        let audio = try await audio(of: url, window: window)
        do {
            let span = try await Task.detached { try await decode(audio, window: window) }.value
            log.debug(
                "Bars ready in \(Date.now.timeIntervalSince(started), format: .fixed(precision: 2)) s from the \(url.isFileURL ? "file" : "stream")"
            )
            return span
        } catch {
            log.error("Clip decode failed: \(error.localizedDescription, privacy: .public)")
            if audio.isTemporary { try? FileManager.default.removeItem(at: audio.file) }
            throw .needsDownload
        }
    }

    // MARK: Fetching

    /// The window's fetch span: the downloaded file itself, or a part of the stream in a temporary file.
    static func audio(of url: URL, window: ClipWindow) async throws(ClipProblem) -> ClipAudio {
        guard window.duration > 0 else { throw .needsDownload }
        if url.isFileURL { return ClipAudio(file: url, start: 0, isTemporary: false) }
        do {
            return try await fetch(url, window: window)
        } catch let problem as ClipProblem {
            throw problem
        } catch let error as URLError {
            log.error("Clip fetch failed: \(error.localizedDescription, privacy: .public)")
            throw .offline
        } catch {
            log.error("Clip fetch failed: \(error.localizedDescription, privacy: .public)")
            throw .needsDownload
        }
    }

    /// The fetch span of a constant-bitrate MP3, into a temporary file.
    private static func fetch(_ url: URL, window: ClipWindow) async throws -> ClipAudio {
        let started = Date.now
        // One request for the first 10 bytes proves partial requests work, gives the total size,
        // and holds the ID3 header.
        let (head, response) = try await get(url, bytes: 0...9)
        guard isMP3(url, response), let total = totalBytes(response),
            let tagSize = MP3Header.id3TagSize(head)
        else {
            log.error(
                "Can't clip this stream: type \(response.mimeType ?? "none", privacy: .public), range \(response.value(forHTTPHeaderField: "Content-Range") ?? "none", privacy: .public)"
            )
            throw ClipProblem.needsDownload
        }
        let (frame, _) = try await get(url, bytes: tagSize...(tagSize + 511))
        guard MP3Header.isVariableBitrate(frame) == false,
            let range = window.byteRange(totalBytes: total, id3TagSize: tagSize)
        else {
            log.error("Can't clip this stream: variable bitrate, or no byte range for the window")
            throw ClipProblem.needsDownload
        }
        let (chunk, _) = try await get(url, bytes: range)
        // The part starts mid-frame; decode from its first real frame, a few milliseconds in.
        guard let first = MP3Header.firstFrame(in: chunk, like: frame) else {
            log.error("Can't clip this stream: no frame like the first one in \(range.lowerBound)-\(range.upperBound)")
            throw ClipProblem.needsDownload
        }
        let file = FileManager.default.temporaryDirectory.appending(path: "clip-\(UUID().uuidString).mp3")
        try chunk.dropFirst(first.offset).write(to: file)
        log.debug(
            """
            Fetched \(chunk.count) bytes (\(range.lowerBound)-\(range.upperBound) of \(total), tag \(tagSize)), \
            first frame at \(first.offset), in \(Date.now.timeIntervalSince(started), format: .fixed(precision: 2)) s
            """)
        let skipped = Double(first.offset * 8) / Double(first.bitrate)
        return ClipAudio(file: file, start: window.fetchSpan.lowerBound + skipped, isTemporary: true)
    }

    /// A ranged GET that must come back as 206 Partial Content.
    private static func get(_ url: URL, bytes: ClosedRange<Int>) async throws -> (Data, HTTPURLResponse) {
        var request = URLRequest(url: url.secure, cachePolicy: .reloadIgnoringLocalCacheData)
        request.setValue("bytes=\(bytes.lowerBound)-\(bytes.upperBound)", forHTTPHeaderField: "Range")
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 206 else {
            log.error(
                "Ranged request for \(bytes.lowerBound)-\(bytes.upperBound) got status \((response as? HTTPURLResponse)?.statusCode ?? -1)"
            )
            throw ClipProblem.needsDownload
        }
        return (data, http)
    }

    private static func isMP3(_ url: URL, _ response: HTTPURLResponse) -> Bool {
        ["audio/mpeg", "audio/mp3"].contains(response.mimeType ?? "") || url.pathExtension.lowercased() == "mp3"
    }

    /// The size after the slash in "Content-Range: bytes 0-9/12345".
    private static func totalBytes(_ response: HTTPURLResponse) -> Int? {
        (response.value(forHTTPHeaderField: "Content-Range")?.split(separator: "/").last).flatMap { Int($0) }
    }

    /// What AVPlayer sends, so servers that vary the file by User-Agent return what the player plays.
    private static let userAgent: String = {
        let build =
            ProcessInfo.processInfo.operatingSystemVersionString
            .firstMatch(of: /Build ([0-9A-Za-z]+)/).map { String($0.1) } ?? ""
        let version = ProcessInfo.processInfo.operatingSystemVersion
        let os = [version.majorVersion, version.minorVersion, version.patchVersion].map(String.init).joined(
            separator: "_")
        return "AppleCoreMedia/1.0.0.\(build) (iPhone; U; CPU OS \(os) like Mac OS X; en_us)"
    }()

    // MARK: Decoding

    /// Mono samples of the fetch span, turned into the span's bars and the fetch span's gaps.
    private static func decode(_ audio: ClipAudio, window: ClipWindow) async throws -> ClipSpan {
        let fetchSpan = window.fetchSpan
        let samples = try await samples(
            of: audio.file, from: fetchSpan.lowerBound - audio.start,
            length: fetchSpan.upperBound - fetchSpan.lowerBound)
        // A big tag or a bitrate estimate gone wrong leaves the chunk short; better no clip than a wrong one.
        let decoded = Double(samples.count) / sampleRate
        guard decoded >= fetchSpan.upperBound - fetchSpan.lowerBound - 1 else {
            log.error("Decoded \(decoded) s of a \(fetchSpan.upperBound - fetchSpan.lowerBound) s span")
            throw ClipProblem.needsDownload
        }
        let index = { (time: TimeInterval) in
            min(max(Int((time - fetchSpan.lowerBound) * sampleRate), 0), samples.count)
        }
        let span = window.span
        let bars = LoudnessBars.bars(
            from: Array(samples[index(span.lowerBound)..<index(span.upperBound)]), count: barCount)
        let readings = Loudness.readings(from: samples, sampleRate: sampleRate, startingAt: fetchSpan.lowerBound)
        let gaps = QuietGaps.find(in: readings, neighborhood: QuietGaps.editorNeighborhood)
        log.debug("Decoded \(decoded, format: .fixed(precision: 1)) s: \(gaps.count) gaps")
        return ClipSpan(audio: audio, bars: bars, gaps: gaps)
    }

    /// A whole file's loudness as `count` bars, read in one pass that never holds more than a buffer of samples.
    @concurrent static func bars(of file: URL, count: Int) async throws -> [Float] {
        // Low enough to be quick on a long file; loudness needs no more.
        let rate = 8_000.0
        let duration = try await AVURLAsset(url: file).load(.duration).seconds
        // A file with no readable length gives NaN, which `Int` can't take.
        guard count > 0, duration.isFinite, duration > 0 else { throw ClipProblem.needsDownload }
        let total = max(Int(duration * rate), 1)
        var sums = [Float](repeating: 0, count: count)
        var sizes = [Int](repeating: 0, count: count)
        var index = 0
        try await read(file, from: 0, length: duration, sampleRate: rate) { chunk in
            for sample in chunk {
                let bar = min(count - 1, index * count / total)
                sums[bar] += sample * sample
                sizes[bar] += 1
                index += 1
            }
        }
        return LoudnessBars.bars(fromMeanSquares: zip(sums, sizes).map { $1 > 0 ? $0 / Float($1) : nil })
    }

    /// Mono 32-bit float samples at `sampleRate`, from `start` seconds into the file.
    static func samples(of file: URL, from start: TimeInterval, length: TimeInterval) async throws -> [Float] {
        var samples: [Float] = []
        samples.reserveCapacity(Int(length * sampleRate))
        try await read(file, from: start, length: length, sampleRate: sampleRate) { samples += $0 }
        return samples
    }

    /// Hands `each` the file's mono 32-bit float samples at `sampleRate`, a buffer at a time, from `start` seconds in.
    private static func read(
        _ file: URL, from start: TimeInterval, length: TimeInterval, sampleRate: Double, each: ([Float]) -> Void
    ) async throws {
        let asset = AVURLAsset(url: file)
        guard let track = try await asset.loadTracks(withMediaType: .audio).first else {
            throw ClipProblem.needsDownload
        }
        let reader = try AVAssetReader(asset: asset)
        reader.timeRange = CMTimeRange(
            start: CMTime(seconds: max(start, 0), preferredTimescale: 600),
            duration: CMTime(seconds: length, preferredTimescale: 600))
        let output = AVAssetReaderTrackOutput(
            track: track,
            outputSettings: [
                AVFormatIDKey: kAudioFormatLinearPCM,
                AVLinearPCMBitDepthKey: 32,
                AVLinearPCMIsFloatKey: true,
                AVLinearPCMIsBigEndianKey: false,
                AVLinearPCMIsNonInterleaved: false,
                AVNumberOfChannelsKey: 1,
                AVSampleRateKey: sampleRate,
            ])
        let provider = reader.outputProvider(for: output)
        try reader.start()
        while let buffer = try await provider.next() {
            try Task.checkCancellation()
            let chunk = buffer.withUnsafeSampleBuffer { buffer -> [Float] in
                guard let block = CMSampleBufferGetDataBuffer(buffer) else { return [] }
                let byteCount = CMBlockBufferGetDataLength(block)
                var chunk = [Float](repeating: 0, count: byteCount / MemoryLayout<Float>.size)
                chunk.withUnsafeMutableBytes {
                    _ = CMBlockBufferCopyDataBytes(
                        block, atOffset: 0, dataLength: byteCount, destination: $0.baseAddress!)
                }
                return chunk
            }
            each(chunk)
        }
    }
}
