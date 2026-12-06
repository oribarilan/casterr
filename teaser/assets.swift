// Fills teaser/assets/ with what the teaser twin needs but the repository must not hold:
// the shows' art from Apple's podcast directory, the Mac's rounded system font, the app icon, SF Symbols as PNGs,
// the music track, and three.js for the 3D stage.
// Run from the repository root: swift teaser/assets.swift

import AppKit

let assets = URL(fileURLWithPath: "teaser/assets")
let fileManager = FileManager.default
try fileManager.createDirectory(at: assets.appending(path: "art"), withIntermediateDirectories: true)
try fileManager.createDirectory(at: assets.appending(path: "symbols"), withIntermediateDirectories: true)

// Apple podcast IDs, keyed by the file name the page uses.
let shows: [String: Int] = [
    "the-daily": 1_200_361_736,
    "up-first": 1_222_114_325,
    "radiolab": 152_249_110,
    "99-invisible": 394_775_318,
    "planet-money": 290_783_428,
    "crime-junkie": 1_322_200_189,
    "hard-fork": 1_528_594_034,
    "freakonomics": 354_668_519,
    "pod-save-america": 1_192_761_536,
    "dateline": 1_464_919_521,
    "the-indicator": 1_320_118_593,
]

let symbols = [
    "tray", "list.bullet", "square.stack", "square.stack.fill", "bookmark", "bookmark.fill", "gearshape",
    "play.fill", "pause.fill", "star.fill", "waveform", "gobackward.15", "goforward.30", "xmark",
    "chevron.right", "chevron.left", "chevron.down", "ellipsis", "moon.zzz", "square.and.arrow.up",
    "speaker.wave.2.fill", "airplayaudio", "checkmark", "text.badge.plus", "minus.circle", "clock", "wifi",
]

struct Lookup: Decodable {
    struct Result: Decodable {
        let collectionId: Int
        let artworkUrl600: String?
    }
    let results: [Result]
}

var failures = 0

@MainActor func fetchArt() async {
    let ids = shows.values.map(String.init).joined(separator: ",")
    do {
        let url = URL(string: "https://itunes.apple.com/lookup?id=\(ids)&entity=podcast")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let artwork = Dictionary(
            uniqueKeysWithValues: try JSONDecoder().decode(Lookup.self, from: data).results.map {
                ($0.collectionId, $0.artworkUrl600)
            })
        for (name, id) in shows.sorted(by: { $0.key < $1.key }) {
            guard let address = artwork[id] ?? nil, let source = URL(string: address) else {
                print("No art for \(name)")
                failures += 1
                continue
            }
            let (image, _) = try await URLSession.shared.data(from: source)
            try image.write(to: assets.appending(path: "art/\(name).jpg"))
            print("Art: \(name)")
        }
    } catch {
        print("Art download failed: \(error.localizedDescription)")
        failures += 1
    }
}

/// The music: "Turn This Up a Little Louder!" by Michael Ramir C., from Mixkit, under the Mixkit Stock Music Free
/// License (https://mixkit.co/license/). The license allows its use in the video, but not the file on its own.
@MainActor func fetchMusic() async {
    do {
        let (data, _) = try await URLSession.shared.data(
            from: URL(string: "https://assets.mixkit.co/music/1048/1048.mp3")!)
        try data.write(to: assets.appending(path: "music.mp3"))
        print("Music: music.mp3")
    } catch {
        print("Music download failed: \(error.localizedDescription)")
        failures += 1
    }
}

/// three.js 0.187.0 (MIT) from the npm registry, for teaser/stage.html: its build/ and examples/jsm/ folders, unpacked
/// into teaser/assets/three. The version is pinned, so renders stay the same.
@MainActor func fetchThree() async {
    let target = assets.appending(path: "three")
    do {
        let (archive, _) = try await URLSession.shared.download(
            from: URL(string: "https://registry.npmjs.org/three/-/three-0.187.0.tgz")!)
        try? fileManager.removeItem(at: target)
        try fileManager.createDirectory(at: target, withIntermediateDirectories: true)
        let tar = Process()
        tar.executableURL = URL(fileURLWithPath: "/usr/bin/tar")
        tar.arguments = [
            "-xzf", archive.path, "-C", target.path, "--strip-components", "1", "package/build", "package/examples/jsm",
        ]
        try tar.run()
        tar.waitUntilExit()
        guard tar.terminationStatus == 0 else { throw CocoaError(.fileReadCorruptFile) }
        print("three.js: three/")
    } catch {
        print("three.js download failed: \(error.localizedDescription)")
        failures += 1
    }
}

/// Copies `source` into teaser/assets as `name`, replacing an older copy.
func copy(_ source: String, as name: String) {
    let target = assets.appending(path: name)
    try? fileManager.removeItem(at: target)
    do {
        try fileManager.copyItem(at: URL(fileURLWithPath: source), to: target)
        print("Copied: \(name)")
    } catch {
        print("Copy failed for \(name): \(error.localizedDescription)")
        failures += 1
    }
}

/// The light app icon at 1024 px, from the layers in Casterr/AppIcon.icon: the background gradient from icon.json,
/// then the light layers bottom to top, with a soft shadow under Cassy for the group shadow. Liquid Glass and the
/// system lighting are left out. The page rounds the corners.
func renderIcon() {
    let size = 1024
    let layers = ["shadow-deep", "body-cream", "sockets", "ink", "glints"]
    guard
        let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8, samplesPerPixel: 4,
            hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
        let context = NSGraphicsContext(bitmapImageRep: bitmap)
    else {
        print("Icon: no bitmap")
        failures += 1
        return
    }
    let rect = NSRect(x: 0, y: 0, width: size, height: size)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = context
    NSGradient(
        starting: NSColor(srgbRed: 1, green: 0.478, blue: 0.239, alpha: 1),
        ending: NSColor(srgbRed: 0.910, green: 0.278, blue: 0.059, alpha: 1))?.draw(in: rect, angle: -90)
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.28)
    shadow.shadowBlurRadius = 28
    shadow.shadowOffset = NSSize(width: 0, height: -14)
    context.cgContext.beginTransparencyLayer(auxiliaryInfo: nil)
    shadow.set()
    context.cgContext.beginTransparencyLayer(auxiliaryInfo: nil)
    for name in layers {
        guard let layer = NSImage(contentsOfFile: "Casterr/AppIcon.icon/Assets/\(name).svg") else {
            print("Icon: no layer \(name)")
            failures += 1
            continue
        }
        layer.draw(in: rect)
    }
    context.cgContext.endTransparencyLayer()
    context.cgContext.endTransparencyLayer()
    NSGraphicsContext.restoreGraphicsState()
    do {
        try bitmap.representation(using: .png, properties: [:])?.write(to: assets.appending(path: "icon.png"))
        print("Icon: icon.png")
    } catch {
        print("Icon write failed: \(error.localizedDescription)")
        failures += 1
    }
}

/// Black symbols on transparent ground, large enough to stay sharp at any size the page shows them.
func renderSymbols() {
    let config = NSImage.SymbolConfiguration(pointSize: 160, weight: .semibold)
    for name in symbols {
        guard
            let image = NSImage(systemSymbolName: name, accessibilityDescription: nil)?
                .withSymbolConfiguration(config),
            let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil),
            let png = NSBitmapImageRep(cgImage: cgImage).representation(using: .png, properties: [:])
        else {
            print("No symbol \(name)")
            failures += 1
            continue
        }
        do {
            try png.write(to: assets.appending(path: "symbols/\(name).png"))
        } catch {
            print("Symbol write failed for \(name): \(error.localizedDescription)")
            failures += 1
        }
    }
    print("Symbols: \(symbols.count)")
}

// The Mac's rounded font, and the app icon for the end card.
copy("/System/Library/Fonts/SFNSRounded.ttf", as: "SFNSRounded.ttf")
renderIcon()
renderSymbols()
await fetchArt()
await fetchMusic()
await fetchThree()
exit(failures == 0 ? 0 : 1)
