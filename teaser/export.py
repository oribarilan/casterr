#!/usr/bin/env python3
"""Renders the teaser frame by frame into a 1080x1920 MP4 with its sound.

    teaser/export.py                           the whole teaser at 60 fps
    teaser/export.py --from 7 --to 16 --fps 30 a quick check of one part

Needs Google Chrome, ffmpeg, and Playwright for Python (pip install playwright, no browser download).
Run `swift teaser/assets.swift` first. The video goes to teaser/out/, with the music next to it as casterr-teaser.wav.
"""

import argparse
import base64
import functools
import http.server
import math
import subprocess
import sys
import threading
from pathlib import Path

from playwright.sync_api import sync_playwright

TEASER = Path(__file__).resolve().parent
OUT = TEASER / "out"


def serve():
    handler = functools.partial(QuietHandler, directory=str(TEASER))
    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    return server


class QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


def encoder(output, fps, start, frames, soundtrack):
    """An ffmpeg process that takes PNG frames on stdin and writes them to `output` as H.264, with the soundtrack's
    part from `start` as AAC."""
    return subprocess.Popen(
        ["ffmpeg", "-y", "-loglevel", "error", "-f", "image2pipe", "-framerate", str(fps), "-i", "-",
         "-ss", str(start), "-t", str(frames / fps), "-i", str(soundtrack),
         "-map", "0:v", "-map", "1:a",
         "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18", "-preset", "slow",
         # About -16 LUFS, a common loudness for social video, with peaks kept under -1.5 dB.
         "-af", "loudnorm=I=-16:TP=-1.5:LRA=11", "-ar", "48000", "-c:a", "aac", "-b:a", "192k",
         "-movflags", "+faststart", str(output)],
        stdin=subprocess.PIPE,
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--fps", type=int, default=60)
    parser.add_argument("--from", dest="start", type=float, default=0.0, help="start time in seconds")
    parser.add_argument("--to", dest="end", type=float, help="end time in seconds (default: the end)")
    parser.add_argument("--output", type=Path, help="default: teaser/out/casterr-teaser.mp4, or a name with the times")
    parser.add_argument("--variant", help="the page's ?variant=, shown in the corner, while the listener picks one")
    args = parser.parse_args()

    if not (TEASER / "assets" / "SFNSRounded.ttf").exists():
        sys.exit("export.py: run `swift teaser/assets.swift` first")

    server = serve()
    OUT.mkdir(exist_ok=True)
    try:
        with sync_playwright() as playwright:
            # GPU rasterization reuses text drawn at other scales, so the same time could render differently
            # depending on the frames before it. Software rasterization is exact.
            browser = playwright.chromium.launch(channel="chrome", args=["--disable-gpu"])
            page = browser.new_page(viewport={"width": 1080, "height": 1920}, device_scale_factor=1)
            page.goto(f"http://127.0.0.1:{server.server_port}/index.html?export{f'&variant={args.variant}' if args.variant else ''}", wait_until="networkidle")
            page.evaluate("teaser.ready")
            duration = page.evaluate("teaser.duration")
            end = min(args.end if args.end is not None else duration, duration)
            frames = math.floor((end - args.start) * args.fps + 1e-9)
            if frames <= 0:
                sys.exit("export.py: nothing to render in that range")

            # The whole track is rendered even for a part, so notes that started before the part ring on.
            soundtrack = OUT / "casterr-teaser.wav"
            soundtrack.write_bytes(base64.b64decode(page.evaluate("teaser.renderAudio()")))

            whole = args.start == 0 and end == duration and args.fps == 60
            name = "casterr-teaser.mp4" if whole else f"casterr-teaser-{args.start:g}-{end:g}-{args.fps}fps.mp4"
            output = args.output or OUT / name
            ffmpeg = encoder(output, args.fps, args.start, frames, soundtrack)
            for n in range(frames):
                page.evaluate("t => teaser.seek(t)", args.start + n / args.fps)
                ffmpeg.stdin.write(page.screenshot(type="png"))
                if n % args.fps == 0:
                    print(f"\r{n}/{frames} frames", end="", flush=True)
            ffmpeg.stdin.close()
            if ffmpeg.wait() != 0:
                sys.exit("export.py: ffmpeg failed")
            browser.close()
    finally:
        server.shutdown()
    print(f"\r{frames} frames, {frames / args.fps:.2f} s: {output}")


if __name__ == "__main__":
    main()
