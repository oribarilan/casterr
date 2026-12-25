import AVFoundation
import CasterrCore
import os

/// Cuts a clip and writes it as a square video of the art. The clip's sound wave moves past the middle as it
/// plays, with the part already played in tangerine.
enum ClipVideo {
    static let side = 1080
    /// Frames a second: 30 makes the wave move smoothly. A file over 10 minutes gets 15, which halves the wait.
    static func framesPerSecond(for duration: TimeInterval) -> Int { duration <= 600 ? 30 : 15 }
    /// The bars in the editor's still preview.
    static let barCount = 48
    /// Where the wave sits, in the 1080 px frame, from the top left.
    static let waveformArea = CGRect(x: 60, y: 865, width: 960, height: 115)
    /// Loudness readings a second in the wave: one bar each, so the wave moves 160 px a second.
    static let wavePerSecond = 8.0
    /// The audio's bits a second for each channel.
    private static let audioBitRate = 48_000
    private static let barPitch = 20.0
    private static let barWidth = 11.0
    /// The shares of the work that cutting the audio and reading its loudness are, for the progress line.
    private static let cutShare = 0.1
    private static let waveShare = 0.05
    private static let log = Logger(subsystem: "sh.oribi.Casterr", category: "clips")

    /// The video's bits a second, so that a clip stays near 4 MB a minute and 20 minutes stay near 30 MB.
    /// Measured at 30 frames a second: show art under the moving wave is clean at 300 kbit/s and breaks up at 200,
    /// and Cassy's art is clean at 100 and breaks up at 60.
    static func bitRate(for duration: TimeInterval) -> Int {
        min(500_000, max(100_000, Int(90_000_000 / max(duration, 1))))
    }

    /// A temporary `.mp4` of `frame` with the clip's sound wave moving over it, and the clip's audio at normal
    /// speed. `progress` hears 0 to 1. Cancelling the caller's task stops the work and leaves no file.
    static func make(
        _ clip: ClosedRange<TimeInterval>, of audio: ClipAudio, frame: CGImage,
        named name: String = "Clip-\(UUID().uuidString.prefix(8))",
        progress: @escaping @Sendable (Double) -> Void = { _ in }
    ) async throws -> URL {
        let work = Task.detached {
            let started = Date.now
            let temporary = FileManager.default.temporaryDirectory
            let cut = temporary.appending(path: "clip-\(UUID().uuidString).m4a")
            defer { try? FileManager.default.removeItem(at: cut) }
            let length = clip.upperBound - clip.lowerBound
            try await cutAudio(clip, of: audio, to: cut) { progress($0 * cutShare) }
            let levels = LoudnessBars.wave(
                try await ClipFetcher.bars(of: cut, count: max(1, Int((length * wavePerSecond).rounded(.up)))))
            let written = cutShare + waveShare
            progress(written)
            let video = temporary.appending(path: "\(name).mp4")
            try? FileManager.default.removeItem(at: video)
            do {
                try await write(frame: frame, levels: levels, audio: cut, to: video) {
                    progress(written + $0 * (1 - written))
                }
            } catch {
                try? FileManager.default.removeItem(at: video)
                throw error
            }
            let size = (try? video.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            log.debug(
                "Made a \(clip.upperBound - clip.lowerBound, format: .fixed(precision: 1)) s clip video, \(size) bytes, in \(Date.now.timeIntervalSince(started), format: .fixed(precision: 2)) s"
            )
            return video
        }
        return try await withTaskCancellationHandler {
            try await work.value
        } onCancel: {
            work.cancel()
        }
    }

    /// The clip as AAC, cut straight from the file: no speed change.
    private static func cutAudio(
        _ clip: ClosedRange<TimeInterval>, of audio: ClipAudio, to url: URL,
        progress: @escaping @Sendable (Double) -> Void
    ) async throws {
        guard
            let session = AVAssetExportSession(
                asset: AVURLAsset(url: audio.file), presetName: AVAssetExportPresetAppleM4A)
        else { throw ClipProblem.needsDownload }
        session.timeRange = CMTimeRange(
            start: CMTime(seconds: clip.lowerBound - audio.start, preferredTimescale: 600),
            end: CMTime(seconds: clip.upperBound - audio.start, preferredTimescale: 600))
        let states = session.states(updateInterval: 0.25)
        let watching = Task {
            for await state in states {
                if case .exporting(let exported) = state { progress(exported.fractionCompleted) }
            }
        }
        defer { watching.cancel() }
        try await session.export(to: url, as: .m4a)
    }

    /// The art with the wave moving over it, plus the audio as AAC, into an H.264 `.mp4`.
    private static func write(
        frame: CGImage, levels: [Float], audio: URL, to url: URL, progress: @Sendable (Double) -> Void
    ) async throws {
        let asset = AVURLAsset(url: audio)
        guard let track = try await asset.loadTracks(withMediaType: .audio).first,
            let format = try await track.load(.formatDescriptions).first
        else { throw ClipProblem.needsDownload }
        let duration = try await asset.load(.duration)
        let reader = try AVAssetReader(asset: asset)
        // Decoded here and encoded again by the writer: the cut is 256 kbit/s, far more than talk needs.
        let channels = min(Int(format.audioStreamBasicDescription?.mChannelsPerFrame ?? 2), 2)
        let audioSamples = reader.outputProvider(
            for: AVAssetReaderTrackOutput(
                track: track,
                outputSettings: [AVFormatIDKey: kAudioFormatLinearPCM, AVNumberOfChannelsKey: channels]))

        let writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
        let videoReceiver = writer.inputPixelBufferReceiver(
            for: AVAssetWriterInput(
                mediaType: .video,
                outputSettings: [
                    AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: side, AVVideoHeightKey: side,
                    // Without a rate the encoder gives a still picture too few bits to stay sharp, and a moving
                    // wave too many for a long file.
                    AVVideoCompressionPropertiesKey: [
                        AVVideoAverageBitRateKey: bitRate(for: duration.seconds),
                        AVVideoMaxKeyFrameIntervalDurationKey: 10,
                        AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
                    ],
                ]), pixelBufferAttributes: nil)
        let audioReceiver = writer.inputReceiver(
            for: AVAssetWriterInput(
                mediaType: .audio,
                outputSettings: [
                    AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 44_100, AVNumberOfChannelsKey: channels,
                    AVEncoderBitRateKey: audioBitRate * channels,
                ]))
        try writer.start()
        try reader.start()
        writer.startSession(atSourceTime: .zero)

        let rate = framesPerSecond(for: duration.seconds)
        let frames = max(Int((duration.seconds * Double(rate)).rounded(.up)), 1)
        // The writer interleaves the tracks, so it takes from whichever one it's ready for.
        var index = 0
        let still = try pixels(of: frame)
        var pixels = CVReadOnlyPixelBuffer(
            unsafeBuffer: try pixelBuffer(still: still, levels: levels, at: 0))
        var sample = try await audioSamples.next()
        if sample == nil { audioReceiver.finish() }
        while index < frames || sample != nil {
            guard !Task.isCancelled else {
                writer.cancelWriting()
                throw CancellationError()
            }
            var appended = false
            if index < frames,
                try videoReceiver.appendImmediately(
                    pixels, with: CMTime(value: CMTimeValue(index), timescale: CMTimeScale(rate)))
            {
                index += 1
                progress(Double(index) / Double(frames))
                if index == frames {
                    videoReceiver.finish()
                } else {
                    pixels = CVReadOnlyPixelBuffer(
                        unsafeBuffer: try pixelBuffer(
                            still: still, levels: levels, at: Double(index) / Double(rate)))
                }
                appended = true
            }
            if let next = sample, try audioReceiver.appendImmediately(next) {
                sample = try await audioSamples.next()
                if sample == nil { audioReceiver.finish() }
                appended = true
            }
            if !appended {
                // A writer that iOS stopped takes nothing more, so the loop would never end.
                guard writer.status == .writing else { throw writer.error ?? ClipProblem.needsDownload }
                try await Task.sleep(for: .milliseconds(5))
            }
        }
        writer.endSession(atSourceTime: duration)
        await writer.finishWriting()
        guard writer.status == .completed else { throw writer.error ?? ClipProblem.needsDownload }
    }

    private static let bitmapInfo =
        CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue

    /// The still picture's pixels, drawn once: each frame starts as a copy of them.
    private static func pixels(of image: CGImage) throws -> [UInt8] {
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        try pixels.withUnsafeMutableBytes { bytes in
            guard
                let context = CGContext(
                    data: bytes.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                    space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: bitmapInfo)
            else { throw ClipProblem.needsDownload }
            context.interpolationQuality = .high
            context.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
        }
        return pixels
    }

    /// One frame: the still picture with the wave as it is `time` seconds into the clip.
    private static func pixelBuffer(still: [UInt8], levels: [Float], at time: TimeInterval) throws -> CVPixelBuffer {
        var buffer: CVPixelBuffer?
        CVPixelBufferCreate(
            nil, side, side, kCVPixelFormatType_32BGRA,
            [kCVPixelBufferCGBitmapContextCompatibilityKey: true] as CFDictionary, &buffer)
        guard let buffer else { throw ClipProblem.needsDownload }
        CVPixelBufferLockBaseAddress(buffer, [])
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
        let rowBytes = CVPixelBufferGetBytesPerRow(buffer)
        guard let base = CVPixelBufferGetBaseAddress(buffer),
            let context = CGContext(
                data: base, width: side, height: side, bitsPerComponent: 8, bytesPerRow: rowBytes,
                space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: bitmapInfo)
        else { throw ClipProblem.needsDownload }
        still.withUnsafeBytes { pixels in
            guard let source = pixels.baseAddress else { return }
            for row in 0..<side { memcpy(base + row * rowBytes, source + row * side * 4, side * 4) }
        }
        drawWave(levels, at: time, in: context)
        return buffer
    }

    /// The wave around `time`: each reading is a bar, the bar for now sits in the middle, the ones already heard
    /// are tangerine on its left and the ones to come are white on its right.
    private static func drawWave(_ levels: [Float], at time: TimeInterval, in context: CGContext) {
        let now = time * wavePerSecond
        let middle = Double(waveformArea.midX)
        let height = Double(waveformArea.height)
        // The context counts from the bottom.
        let bottom = Double(side) - Double(waveformArea.maxY)
        context.clip(
            to: CGRect(x: Double(waveformArea.minX), y: bottom, width: Double(waveformArea.width), height: height))
        let reach = Int(Double(waveformArea.width) / 2 / barPitch) + 1
        let played = CGColor(srgbRed: 1, green: 0.353, blue: 0.122, alpha: 1)
        let ahead = CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.55)
        for index in max(0, Int(now) - reach)..<min(levels.count, Int(now) + reach + 1) {
            let x = middle + (Double(index) + 0.5 - now) * barPitch
            let tall = max(8, Double(levels[index]) * height)
            context.setFillColor(x <= middle ? played : ahead)
            let bar = CGRect(x: x - barWidth / 2, y: bottom + (height - tall) / 2, width: barWidth, height: tall)
            context.addPath(CGPath(roundedRect: bar, cornerWidth: 4, cornerHeight: 4, transform: nil))
            context.fillPath()
        }
    }
}
