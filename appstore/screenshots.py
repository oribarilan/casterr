#!/usr/bin/env python3
"""Makes the App Store screenshots and the README's GIF from the teaser's HTML twin of the app.

    appstore/screenshots.py

Writes appstore/screenshots/6.9-inch-1.png to 7 and .github/readme/screens.gif. Needs what teaser/export.py needs.
Run `swift teaser/assets.swift` first. When Casterr's screens change, change the twin (teaser/twin.js, twin.css).
"""

import base64
import subprocess
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "teaser"))
import export  # noqa: E402

OUT = ROOT / "appstore" / "screenshots"
WIDTH, HEIGHT = 1320, 2868

# Each screen of the twin: its ?screen= value, and what to change before the picture.
SWIPED = """() => {
  const card = $("#card-planet-money");
  card.style.transform = "translateX(118px) rotate(5.9deg)";
  card.querySelector(".stamp.queue").style.opacity = 1;
  $("#card-pod-save-america").style.opacity = 1;
}"""
NOTED = """() => {
  const jump = teaserContent.nowPlaying.jump, pill = $("#np-chapter"), note = $("#toast-note");
  $("#np-elapsed").textContent = jump.elapsed;
  $("#np-remaining").textContent = jump.remaining;
  $("#np-scrub").style.setProperty("--p", jump.progress);
  pill.style.opacity = 1;
  pill.style.setProperty("--p", 0.02);
  pill.classList.add("jumped");
  note.textContent = note.dataset.text;
  $("#bookmark-toast .action").style.opacity = 0;
}"""
CHAPTERS = """() => { $("#np-chapters").style.transform = "none"; }"""
SCREENS = {
    "inbox": ("inbox,chrome", None),
    "swiped": ("inbox,chrome", SWIPED),
    "empty": ("inbox,inbox-empty,chrome&cheer", None),
    "queue": ("queue,chrome", None),
    "noted": ("now-playing,bookmark-toast", NOTED),
    "chapters": ("now-playing", CHAPTERS),
}
PANELS = [
    ("Podcasts,", "not homework.", "inbox"),
    ("Want it?", "Swipe it to your Queue.", "swiped"),
    ("Don't? Do nothing.", "It leaves by itself.", "empty"),
    ("Press play.", "Your Queue is ready.", "queue"),
    ("Hear something good?", "Casterr writes the note.", "noted"),
    ("Skip to the", "good part.", "chapters"),
    ("No account.", "No ads. No tracking.", None),
]
STYLE = """
@font-face { font-family: R; src: url("/assets/SFNSRounded.ttf"); font-weight: 1 1000; }
:root { --cream: #FFF4EC; --tangerine: #FF5A1F; --on-tangerine: #3A1405; }
body { margin: 0; position: relative; overflow: hidden; font-family: R; }
.panel { position: absolute; top: 0; overflow: hidden; background: #FFF4EC; }
h2 { position: absolute; left: 80px; right: 80px; top: 140px; margin: 0; text-align: center; font-size: 106px;
  line-height: 1.04; font-weight: 900; letter-spacing: -0.015em; color: #2A1A12; }
em { font-style: normal; color: #E8501A; display: block; }
p { position: absolute; left: 110px; right: 110px; top: 1720px; margin: 0; text-align: center; font-size: 76px;
  line-height: 1.25; font-weight: 600; color: #2A1A12; }
.phone { position: absolute; box-sizing: border-box; left: 110px; top: 596px; width: 1100px; border: 16px solid #1B1B1D; border-radius: 128px;
  overflow: hidden; box-shadow: 0 40px 80px rgba(58, 20, 5, 0.25); }
.phone img { display: block; width: 100%; }
.big { position: absolute; left: 280px; top: 820px; width: 760px; filter: drop-shadow(0 30px 40px rgba(58, 20, 5, 0.25)); }
.big svg { display: block; width: 100%; overflow: visible; }
.big .idle-only, .big .worried-only { display: none; }
.days { position: absolute; top: 440px; width: 400px; padding: 16px 0; border-radius: 60px; background: #2A1A12;
  color: #FFF4EC; font-size: 46px; font-weight: 800; text-align: center; }
.arc { position: absolute; top: 0; overflow: visible; fill: none; stroke: #FF5A1F; stroke-width: 12; stroke-linecap: round;
  stroke-linejoin: round; }
"""


def panel(index, first, second, picture, cassy):
    if picture:
        body = f'<div class="phone"><img src="data:image/png;base64,{base64.b64encode(picture).decode()}"></div>'
    else:
        body = f'<div class="big">{cassy}</div><p>No server between you<br>and your shows.</p>'
    left = index * WIDTH
    return (f'<div class="panel" style="left:{left}px;width:{WIDTH}px;height:{HEIGHT}px">'
            f"<h2>{first}<em>{second}</em></h2>{body}</div>")


def arc():
    """The dotted arrow over the edge of panels 2 and 3, so that they read as one story."""
    edge = 2 * WIDTH
    return (f'<svg class="arc" style="left:{edge}px" width="10" height="10">'
            '<path d="M-460 560C-230 470 230 470 460 560" stroke-dasharray="2 28"/><path d="M410 515L468 566L392 582"/>'
            f'</svg><div class="days" style="left:{edge - 200}px">after 14 days</div>')


def gif(output):
    """The seven pictures in turn, 2.6 seconds each with a short crossfade."""
    hold, fade = 2.6, 0.4
    inputs, steps, last = [], [], "s0"
    for i in range(len(PANELS)):
        inputs += ["-loop", "1", "-framerate", "15", "-t", str(hold), "-i", str(OUT / f"6.9-inch-{i + 1}.png")]
        steps.append(f"[{i}]scale=600:-2:flags=lanczos,setsar=1,format=rgb24[s{i}]")
    for i in range(1, len(PANELS)):
        steps.append(f"[{last}][s{i}]xfade=duration={fade}:offset={i * (hold - fade):.1f}[x{i}]")
        last = f"x{i}"
    steps.append(f"[{last}]split[a][b];[a]palettegen=stats_mode=diff[p]")
    steps.append("[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *inputs, "-filter_complex", ";".join(steps), "-loop", "0",
                    str(output)], check=True)


def main():
    if not (ROOT / "teaser" / "assets" / "SFNSRounded.ttf").exists():
        sys.exit("screenshots.py: run `swift teaser/assets.swift` first")
    server = export.serve()
    address = f"http://127.0.0.1:{server.server_port}"
    try:
        with sync_playwright() as playwright:
            browser = playwright.chromium.launch(channel="chrome", args=["--disable-gpu"])
            page = browser.new_page(viewport={"width": 402, "height": 874}, device_scale_factor=3)
            pictures = {}
            for name, (screens, change) in SCREENS.items():
                page.goto(f"{address}/index.html?screen={screens}&bare", wait_until="networkidle")
                page.evaluate("teaser.ready")
                if change:
                    page.evaluate(change)
                pictures[name] = page.screenshot()
            cassy = page.evaluate("cassy('', true)")

            body = "".join(panel(i, a, b, pictures.get(name), cassy) for i, (a, b, name) in enumerate(PANELS)) + arc()
            sheet = browser.new_page(viewport={"width": WIDTH * len(PANELS), "height": HEIGHT})
            sheet.goto(f"{address}/twin.css")  # Any page of the server, so that the font loads.
            sheet.set_content(f"<!DOCTYPE html><style>{STYLE}</style>{body}")
            sheet.evaluate("Promise.all([document.fonts.ready, ...[...document.images].map((i) => i.decode())])")
            for i in range(len(PANELS)):
                sheet.screenshot(path=OUT / f"6.9-inch-{i + 1}.png",
                                 clip={"x": i * WIDTH, "y": 0, "width": WIDTH, "height": HEIGHT})
            browser.close()
    finally:
        server.shutdown()
    gif(ROOT / ".github" / "readme" / "screens.gif")
    print(f"Wrote {len(PANELS)} screenshots to {OUT}, and the README's GIF")


if __name__ == "__main__":
    main()
