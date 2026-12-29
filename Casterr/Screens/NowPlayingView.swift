import CasterrCore
import SwiftUI

struct NowPlayingView: View {
    @Environment(Player.self) private var player
    @Environment(\.displayScale) private var scale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric private var showLineHeight: CGFloat = 22
    /// Closes Now Playing and opens the show page.
    let openShow: (ShowKey) -> Void
    @State private var controlSheet: ControlSheetKind?
    @State private var tint = NowPlayingView.plainTint
    /// The show's art, for the background tint and the share sheet's preview.
    @State private var showArt: UIImage?
    @State private var clipRequest: ClipRequest?
    @State private var fileShare: FileShare?
    /// The notes of the episode they were loaded for, or nil notes when it has none.
    @State private var loaded: (episode: EpisodeKey, notes: ShowNotes?)?
    /// The episode whose notes are open. Another episode has another key, so its art shows.
    @State private var openNotes: EpisodeKey?

    var body: some View {
        VStack(spacing: 20) {
            Group {
                if let notes, let episode = player.episode, openNotes == episode.key {
                    NotesReader(
                        notes: notes, title: episode.title, artworkURL: player.show?.artworkURL,
                        showTitle: player.show?.title ?? ""
                    ) {
                        showLine
                    } close: {
                        withAnimation { openNotes = nil }
                    }
                } else {
                    listening.dynamicTypeSize(...Self.largestText)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            controls.dynamicTypeSize(...Self.largestText)
        }
        .padding()
        .overlay(alignment: .topTrailing) {
            shareMenu.dynamicTypeSize(...DynamicTypeSize.xLarge).padding(.trailing, 18).padding(.top, 8)
        }
        .background(
            LinearGradient(colors: [tint, tint.mix(with: .black, by: 0.45)], startPoint: .top, endPoint: .bottom)
        )
        .tint(.white)
        .environment(\.colorScheme, .dark)
        .task(id: player.show?.artworkURL) { await loadTint() }
        .task(id: player.episode?.key) {
            openNotes = nil
            guard let episode = player.episode else { return }
            let notes = await ShowNotes.load(episode)
            // A slow load must not replace the notes of the episode that started since.
            guard !Task.isCancelled else { return }
            loaded = (episode.key, notes)
        }
        .bookmarkToast()
        .cassyToast()
        .sheet(item: $controlSheet) { kind in
            switch kind {
            case .speed: SpeedSheet()
            case .voiceBoost: VoiceBoostSheet()
            case .sleepTimer: SleepTimerSheet()
            }
        }
        .sheet(item: $clipRequest) { ClipEditor(request: $0) }
        .fileShareSheet($fileShare)
    }

    /// The art and what's playing. The text takes the height it needs, and the art gets the rest.
    private var listening: some View {
        VStack(spacing: 24) {
            artwork
            VStack(spacing: 4) {
                Text(player.episode?.title ?? "").font(.headline.weight(.heavy)).multilineTextAlignment(.center)
                showLine
                firstLines.padding(.top, 6)
                ChapterPill().padding(.top, 8)
            }
            .layoutPriority(1)
        }
        // Clear of Share, which sits in the corner.
        .padding(.top, 44)
    }

    /// The show, which opens its page, and the release date. A long show name gives way to the date.
    private var showLine: some View {
        HStack(spacing: 0) {
            Button {
                if let show = player.show?.key { openShow(show) }
            } label: {
                Text(player.show?.title ?? "").lineLimit(1)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("nowPlayingShow")
            .accessibilityHint("Opens the show page")
            if let releaseDate {
                Text(" · " + releaseDate)
                    .fixedSize()
                    .accessibilityLabel("Released \(releaseDate)")
                    .accessibilityIdentifier("releaseDate")
            }
        }
        .foregroundStyle(.secondary)
        // The tap area is taller than the line, so it takes only the line's height.
        .padding(.vertical, min(0, (showLineHeight - 44) / 2))
    }

    /// Nil for a file in Shared with Casterr, whose date is the day it was shared.
    private var releaseDate: String? {
        guard let episode = player.episode, episode.showKey != .shared else { return nil }
        return episode.publishDate.map { ReleaseDateText.text($0) }
    }

    /// The start of the notes. While they load, the lines keep their place.
    @ViewBuilder private var firstLines: some View {
        if let episode = player.episode, episode.showKey != .shared,
            notes != nil || (isLoadingNotes && episode.summary != nil)
        {
            FirstNotesLines(notes: notes) {
                withAnimation { openNotes = episode.key }
            }
        }
    }

    private var isLoadingNotes: Bool { loaded?.episode != player.episode?.key }

    /// Nil until the playing episode's notes are ready, and for an episode without any.
    private var notes: ShowNotes? { isLoadingNotes ? nil : loaded?.notes }

    /// At the bottom, near the thumb, with play lowest. They stay in place when the notes open.
    private var controls: some View {
        VStack(spacing: 20) {
            HStack(spacing: 0) {
                Button {
                    controlSheet = .speed
                } label: {
                    Text(player.speed.title).roundControl()
                }
                .accessibilityIdentifier("speed")
                Spacer(minLength: 4)
                Button {
                    controlSheet = .voiceBoost
                } label: {
                    Image(systemName: "waveform").roundControl(on: player.voiceBoost)
                }
                .accessibilityIdentifier("voiceBoost")
                .accessibilityLabel("Voice boost")
                .accessibilityValue(player.voiceBoost ? "On" : "Off")
                Spacer(minLength: 4)
                BookmarkButton()
                Spacer(minLength: 4)
                SleepTimerButton { controlSheet = .sleepTimer }
                Spacer(minLength: 4)
                AirPlayButton()
            }
            .buttonStyle(.plain)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            // Larger text would push the row past the screen when the sleep timer counts down.
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .padding(.horizontal, 4)

            scrubber

            HStack(spacing: 32) {
                Button {
                    player.skipBack()
                } label: {
                    Label("Back 15 seconds", systemImage: "gobackward.15").tapArea()
                }
                Button {
                    Task { try? await player.togglePlayPause() }
                } label: {
                    // One white circle for both looks, so play and pause cross-fade. Playing, the mini player's meter
                    // takes the pause bars' place; paused, the triangle is cut out of the circle, as in the symbol.
                    Circle().fill(.white)
                        .frame(width: 64, height: 64)
                        .overlay {
                            if player.isPlaying {
                                PauseMeter(height: 24, base: Color(white: 0.12))
                            } else {
                                Image(systemName: "play.fill").font(.system(size: 28)).offset(x: 2)
                                    .blendMode(.destinationOut)
                            }
                        }
                        .compositingGroup()
                        .animation(reduceMotion ? nil : .snappy, value: player.isPlaying)
                }
                .accessibilityLabel(player.isPlaying ? "Pause" : "Play")
                .accessibilityIdentifier(player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                Button {
                    player.skipForward()
                } label: {
                    Label("Forward 30 seconds", systemImage: "goforward.30").tapArea()
                }
            }
            .labelStyle(.iconOnly)
            .font(.title)
        }
    }

    /// Share Episode and Share Clip. A file shared to Casterr has no link, so it gets Share File and
    /// Share as Video.
    @ViewBuilder private var shareMenu: some View {
        if let episode = player.episode {
            Menu {
                if episode.showKey == .shared {
                    FileShareButtons(episode: episode, sharing: $fileShare)
                } else {
                    ArtShareLink(share: ShareText.episode(episode, show: player.show), art: showArt) {
                        Text("Share Episode")
                    }
                    Button("Share Clip") {
                        clipRequest = ClipRequest(
                            window: ClipWindow(position: player.position, duration: player.duration ?? 0),
                            episode: episode, show: player.show, audioURL: player.loadedURL,
                            chapterArt: player.currentChapter?.artwork)
                    }
                }
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.headline)
                    .frame(width: 44, height: 44)
                    .background(.white.opacity(0.14), in: .circle)
            }
            .accessibilityLabel("Share")
            .accessibilityIdentifier("nowPlayingShare")
        }
    }

    private static let artSize: CGFloat = 280
    /// Larger text would push the controls off a small iPhone. The open notes have no limit.
    private static let largestText = DynamicTypeSize.accessibility2

    /// Up to 280 points, and smaller when the screen is short. It's drawn at 280 and scaled, so every size uses the
    /// same loaded picture.
    private var artwork: some View {
        GeometryReader { proxy in
            picture
                .scaleEffect(min(proxy.size.width, proxy.size.height, Self.artSize) / Self.artSize)
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .frame(maxHeight: Self.artSize)
        .shadow(color: .black.opacity(0.35), radius: 18, y: 12)
    }

    /// The playing chapter's picture when the file has one, otherwise the show's art.
    @ViewBuilder private var picture: some View {
        if let data = player.currentChapter?.artwork, let image = UIImage(data: data) {
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: Self.artSize, height: Self.artSize)
                .clipShape(.rect(cornerRadius: Self.artSize * 0.23))
                .accessibilityHidden(true)
        } else {
            ArtworkView(url: player.show?.artworkURL, title: player.show?.title ?? "", size: Self.artSize)
        }
    }

    private static let plainTint = Color(white: 0.18)

    /// The background comes from the artwork's average color, darkened for white text. A new show starts plain,
    /// so the last show's art and color don't stay.
    private func loadTint() async {
        showArt = nil
        tint = Self.plainTint
        // The size of the art on screen, so it comes from memory.
        guard let url = player.show?.artworkURL, let art = await ArtCache.image(for: url, pixels: Self.artSize * scale),
            let rgb = await Self.averageColor(of: art), !Task.isCancelled
        else { return }
        showArt = art
        withAnimation { tint = Color(red: rgb.red, green: rgb.green, blue: rgb.blue) }
    }

    /// Off the main actor: averaging the art's pixels takes a moment.
    private nonisolated static func averageColor(of art: UIImage) async -> ArtworkTint.RGB? {
        art.cgImage.map { ArtworkTint.color(of: $0) }
    }

    private var scrubber: some View {
        let duration = max(player.duration ?? 0, 1)
        let shown = player.position
        return VStack {
            // Seeks as the thumb moves, so a drag that never reports its end still lands where it stopped.
            Slider(value: Binding(get: { min(shown, duration) }, set: { player.seek(to: $0) }), in: 0...duration)
            HStack {
                Text(shown.clock).accessibilityIdentifier("elapsed")
                Spacer()
                Text("-" + (duration - shown).clock)
            }
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
        }
    }
}

private enum ControlSheetKind: Identifiable {
    case speed, voiceBoost, sleepTimer
    var id: Self { self }
}

/// The sheet each control above the scrubber opens: name and value on top, an optional line under them,
/// the control, and an optional "Use my default" switch. All three share one height.
private struct ControlSheet<Control: View>: View {
    let title: String
    let value: Text
    var note: String?
    /// On while the show follows the default from Settings. Nil for a control without a default.
    var followsDefault: Binding<Bool>?
    var defaultValue = ""
    @ViewBuilder let control: Control

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline) {
                    Text(title)
                    Spacer()
                    value.monospacedDigit().foregroundStyle(.secondary)
                }
                .font(.headline)
                if let note { Text(note).font(.footnote).foregroundStyle(.secondary) }
            }
            control
            if let followsDefault {
                Toggle(isOn: followsDefault) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Use my default")
                        Text("\(defaultValue), from Settings").font(.caption).foregroundStyle(.secondary)
                    }
                }
                .tint(.tangerine)
                .accessibilityIdentifier("useMyDefault")
                .padding(12)
                .background(.white.opacity(0.08), in: .rect(cornerRadius: 14))
            }
            Spacer(minLength: 0)
        }
        .padding()
        .padding(.top, 8)
        .presentationDetents([.height(330)])
        .presentationDragIndicator(.visible)
        // Dark like Now Playing behind it, so white text reads on any show's tint.
        .presentationBackground {
            Rectangle().fill(.regularMaterial).environment(\.colorScheme, .dark)
        }
        .environment(\.colorScheme, .dark)
        .tint(.white)
    }
}

/// This show's speed. The slider is always there; moving it gives the show its own speed.
private struct SpeedSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(Player.self) private var player
    /// Nil follows the default.
    @State private var override: PlaybackSpeed?
    @State private var global = PlaybackSpeed.normal

    var body: some View {
        let speed = override ?? global
        ControlSheet(
            title: "Speed", value: Text(speed.title),
            // Turning the default off keeps the default speed as the show's own.
            followsDefault: Binding(get: { override == nil }, set: { save($0 ? nil : global) }),
            defaultValue: global.title
        ) {
            Slider(value: Binding(get: { speed.value }, set: { save(PlaybackSpeed($0)) }), in: 1.0...2.0, step: 0.1) {
                Text("Speed")
            } minimumValueLabel: {
                Text("1.0×").font(.caption)
            } maximumValueLabel: {
                Text("2.0×").font(.caption)
            }
            .accessibilityIdentifier("speedSlider")
        }
        .task { await load() }
    }

    private func load() async {
        global = (try? await model.library.globalSpeed()) ?? .normal
        if let show = player.episode?.showKey {
            override = try? await model.library.speedOverride(show)
        }
    }

    /// Applies right away, so there's no Done button.
    private func save(_ speed: PlaybackSpeed?) {
        guard speed != override, let show = player.episode?.showKey else { return }
        override = speed
        let library = model.library
        Task {
            await model.change(.follows) {
                try await library.setSpeedOverride(show, to: speed)
                try await player.reloadSpeed()
            }
        }
    }
}

/// This show's voice boost: On or Off as its own choice, or the default from Settings.
private struct VoiceBoostSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(Player.self) private var player
    /// Nil follows the default.
    @State private var choice: Bool?
    @State private var global = false

    var body: some View {
        let isOn = choice ?? global
        ControlSheet(
            title: "Voice boost", value: Text(isOn ? "On" : "Off"), note: "Evens out loud and quiet voices.",
            followsDefault: Binding(get: { choice == nil }, set: { save($0 ? nil : global) }),
            defaultValue: global ? "On" : "Off"
        ) {
            Picker("Voice boost", selection: Binding(get: { isOn }, set: { save($0) })) {
                Text("On").tag(true)
                Text("Off").tag(false)
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier("voiceBoostPicker")
        }
        .task { await load() }
    }

    private func load() async {
        global = (try? await model.library.globalVoiceBoost()) ?? false
        if let show = player.episode?.showKey {
            choice = try? await model.library.voiceBoostOverride(show)
        }
    }

    /// Applies right away, so there's no Done button.
    private func save(_ isOn: Bool?) {
        guard isOn != choice, let show = player.episode?.showKey else { return }
        choice = isOn
        let library = model.library
        Task {
            await model.change(.follows) {
                try await library.setVoiceBoostOverride(show, to: isOn)
                try await player.reloadVoiceBoost()
            }
        }
    }
}

/// The moon in the row of small buttons, with the time left, "Chapter", or "End" while a timer runs.
private struct SleepTimerButton: View {
    @Environment(Player.self) private var player
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: "moon.zzz")
                if let end = player.sleepTimerEndsAt {
                    Text(timerInterval: Date.now...end, countsDown: true).monospacedDigit()
                } else if player.sleepTimer == .endOfChapter {
                    Text("Chapter")
                } else if player.sleepTimer == .endOfEpisode {
                    Text("End")
                }
            }
            .roundControl(on: player.sleepTimer != nil)
        }
        .accessibilityLabel("Sleep timer")
        .accessibilityValue(timerValue)
    }

    private var timerValue: String {
        if let end = player.sleepTimerEndsAt { return "Pauses at \(end.formatted(date: .omitted, time: .shortened))" }
        switch player.sleepTimer {
        case .endOfChapter: return "Pauses at the end of the chapter"
        case .endOfEpisode: return "Pauses at the end of the episode"
        default: return "Off"
        }
    }
}

/// The sleep timer's choices. Picking one starts it and closes the sheet.
private struct SleepTimerSheet: View {
    @Environment(Player.self) private var player
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ControlSheet(title: "Sleep timer", value: value, note: "Pauses the episode for you.") {
            VStack(spacing: 12) {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    ForEach([15, 30, 45, 60], id: \.self) { minutes in
                        choice("\(minutes) min", label: "\(minutes) minutes", timer: .duration(.seconds(minutes * 60)))
                    }
                    if !player.chapters.isEmpty {
                        choice(
                            "This chapter", detail: player.chapterProgress.minutesLeft.map { "\($0) min left" },
                            timer: .endOfChapter)
                    }
                    choice("End of episode", detail: player.minutesLeft.map { "\($0) min left" }, timer: .endOfEpisode)
                }
                if player.sleepTimer != nil {
                    Button {
                        player.setSleepTimer(nil)
                        dismiss()
                    } label: {
                        Label("Turn Off", systemImage: "xmark")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(.white.opacity(0.1), in: .rect(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var value: Text {
        if let end = player.sleepTimerEndsAt { return Text(timerInterval: Date.now...end, countsDown: true) }
        switch player.sleepTimer {
        case .endOfChapter: return Text("Chapter")
        case .endOfEpisode: return Text("End")
        default: return Text("Off")
        }
    }

    private func choice(_ title: String, label: String? = nil, detail: String? = nil, timer: SleepTimer) -> some View {
        let isOn = player.sleepTimer == timer
        return Button {
            player.setSleepTimer(timer)
            dismiss()
        } label: {
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.subheadline.weight(.semibold))
                if let detail {
                    Text(detail).font(.caption).foregroundStyle(isOn ? Color.black.opacity(0.6) : .secondary)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .foregroundStyle(isOn ? Color.black : .white)
            .background(isOn ? Color.white : .white.opacity(0.1), in: .rect(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label ?? title)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

extension PlaybackSpeed {
    /// "1.3×"
    var title: String { "\(value.formatted(.number.precision(.fractionLength(1))))×" }
}

extension View {
    /// Gives a small icon the 44 by 44 points that a finger needs.
    fileprivate func tapArea() -> some View {
        frame(minWidth: 44, minHeight: 44).contentShape(.rect)
    }

    /// The round buttons above the scrubber, and Close notes. White when the control is on.
    func roundControl(on: Bool = false) -> some View {
        font(.subheadline.weight(.semibold))
            .padding(.horizontal, 14)
            .frame(minWidth: 52, minHeight: 44)
            .foregroundStyle(on ? Color.black : .white)
            .background(on ? Color.white : .white.opacity(0.14), in: .capsule)
            .contentShape(.capsule)
    }
}
