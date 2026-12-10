#!/usr/bin/env python3
"""Renders the 3D teaser: the twin's frames as stills, filmed on the three.js stage, into a 1080x1920 MP4 with sound.

    teaser/export3d.py                            the whole teaser at 60 fps
    teaser/export3d.py --from 18 --to 22 --fps 30 a quick check of one part

First it saves two stills of each frame in teaser/out/stills/: the screen alone at 3x and the overlay (captions and
full-frame scenes) on a clear ground. It skips that when the saved stills have the same range and fps, so a change
to stage.html renders again quickly. --recapture saves them again after a change to the twin.
The video goes to teaser/out/ as casterr-teaser-3d.mp4, with the same music as the 2D teaser.
Needs what export.py needs, and three.js from `swift teaser/assets.swift`.
"""

import argparse
import base64
import json
import math
import shutil
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright

from export import OUT, TEASER, encoder, serve

STILLS = OUT / "stills"


def capture(browser, base, start, frames, fps, beats):
    """Saves the screen and overlay stills of each frame, and frames.json with the phone's opacity for each."""
    shutil.rmtree(STILLS, ignore_errors=True)
    screen = browser.new_page(viewport={"width": 402, "height": 874}, device_scale_factor=3)
    overlay = browser.new_page(viewport={"width": 1080, "height": 1920}, device_scale_factor=1)
    for layer, page in (("screen", screen), ("overlay", overlay)):
        page.goto(f"{base}/index.html?export&layer={layer}", wait_until="networkidle")
        page.evaluate("teaser.ready")
        (STILLS / layer).mkdir(parents=True)
    phone = []
    for n in range(frames):
        t = start + n / fps
        screen.evaluate("t => teaser.seek(t)", t)
        (STILLS / "screen" / f"{n:05d}.png").write_bytes(screen.screenshot(type="png"))
        phone.append(round(screen.evaluate("teaser.phone()"), 4))
        overlay.evaluate("t => teaser.seek(t)", t)
        (STILLS / "overlay" / f"{n:05d}.png").write_bytes(overlay.screenshot(type="png", omit_background=True))
        if n % fps == 0:
            print(f"\rstills: {n}/{frames}", end="", flush=True)
    info = {"fps": fps, "start": start, "frames": frames, "beats": beats, "phone": phone}
    (STILLS / "frames.json").write_text(json.dumps(info))
    print(f"\rstills: {frames} frames")
    screen.close()
    overlay.close()


def saved(start, frames, fps):
    """True when the saved stills cover the same range at the same fps."""
    try:
        info = json.loads((STILLS / "frames.json").read_text())
    except (OSError, ValueError):
        return False
    return (info["fps"], info["start"], info["frames"]) == (fps, start, frames)


def render(browser, base, start, frames, fps, soundtrack, output, variant=None):
    """Films each frame on the stage and pipes it into ffmpeg with the soundtrack."""
    page = browser.new_page(viewport={"width": 1080, "height": 1920}, device_scale_factor=1)
    page.goto(f"{base}/stage.html?export{f'&variant={variant}' if variant else ''}", wait_until="networkidle")
    page.wait_for_function("window.stage")
    page.evaluate("stage.ready")
    ffmpeg = encoder(output, fps, start, frames, soundtrack)
    for n in range(frames):
        page.evaluate("t => stage.seek(t)", start + n / fps)
        ffmpeg.stdin.write(page.screenshot(type="png"))
        if n % fps == 0:
            print(f"\rframes: {n}/{frames}", end="", flush=True)
    ffmpeg.stdin.close()
    if ffmpeg.wait() != 0:
        sys.exit("export3d.py: ffmpeg failed")
    print(f"\rframes: {frames}, {frames / fps:.2f} s: {output}")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--fps", type=int, default=60)
    parser.add_argument("--from", dest="start", type=float, default=0.0, help="start time in seconds")
    parser.add_argument("--to", dest="end", type=float, help="end time in seconds (default: the end)")
    parser.add_argument("--recapture", action="store_true", help="save the stills again")
    parser.add_argument("--output", type=Path, help="default: out/casterr-teaser-3d.mp4, or a name with the times")
    parser.add_argument("--variant", help="the stage's ?variant=, shown in the corner, while the listener picks one")
    args = parser.parse_args()

    if not (TEASER / "assets" / "three" / "build" / "three.module.js").exists():
        sys.exit("export3d.py: run `swift teaser/assets.swift` first")

    server = serve()
    base = f"http://127.0.0.1:{server.server_port}"
    OUT.mkdir(exist_ok=True)
    try:
        with sync_playwright() as playwright:
            # Software rendering, as in export.py, so a frame renders the same whatever came before it.
            browser = playwright.chromium.launch(channel="chrome", args=["--disable-gpu"])
            twin = browser.new_page()
            twin.goto(f"{base}/index.html?export", wait_until="networkidle")
            duration = twin.evaluate("teaser.duration")
            end = min(args.end if args.end is not None else duration, duration)
            frames = math.floor((end - args.start) * args.fps + 1e-9)
            if frames <= 0:
                sys.exit("export3d.py: nothing to render in that range")

            if args.recapture or not saved(args.start, frames, args.fps):
                capture(browser, base, args.start, frames, args.fps, twin.evaluate("teaser.beats"))
            else:
                print("stills: saved ones match, skipped")
            soundtrack = OUT / "casterr-teaser.wav"
            soundtrack.write_bytes(base64.b64decode(twin.evaluate("teaser.renderAudio()")))
            browser.close()

            # The stage draws every frame from scratch in one WebGL canvas, so the GPU renders it the same each time
            # (checked with shuffled seeks), and about three times faster than software.
            whole = args.start == 0 and end == duration and args.fps == 60
            name = "casterr-teaser-3d.mp4" if whole else f"casterr-teaser-3d-{args.start:g}-{end:g}-{args.fps}fps.mp4"
            gpu = playwright.chromium.launch(channel="chrome")
            render(gpu, base, args.start, frames, args.fps, soundtrack, args.output or OUT / name, args.variant)
            gpu.close()
    finally:
        server.shutdown()


if __name__ == "__main__":
    main()
