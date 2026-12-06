#!/usr/bin/env python3
"""Renders the variants of one section side by side, for the listener to pick. The page shows each key in a corner.

    teaser/variants.py --from 0 --to 5 A B C

Each variant renders at 30 fps through export.py with ?variant=<key>. The clip goes to teaser/out/variants.mp4,
with the sound of the first.
"""

import argparse
import subprocess
import sys

from export import OUT, TEASER

def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--from", dest="start", type=float, required=True)
    parser.add_argument("--to", dest="end", type=float, required=True)
    parser.add_argument("keys", nargs="+")
    args = parser.parse_args()

    clips = []
    for key in args.keys:
        clip = OUT / f"variant-{key}.mp4"
        subprocess.run([sys.executable, str(TEASER / "export.py"), "--from", str(args.start), "--to", str(args.end),
                        "--fps", "30", "--variant", key, "--output", str(clip)], check=True)
        clips.append(clip)

    labels = ";".join(f"[{i}:v]scale=540:960[v{i}]" for i in range(len(clips)))
    stack = "".join(f"[v{i}]" for i in range(len(clips)))
    inputs = [arg for clip in clips for arg in ("-i", str(clip))]
    output = OUT / "variants.mp4"
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *inputs, "-filter_complex",
                    f"{labels};{stack}hstack=inputs={len(clips)}[v]", "-map", "[v]", "-map", "0:a",
                    "-c:v", "libx264", "-crf", "20", "-pix_fmt", "yuv420p", "-c:a", "copy", "-movflags", "+faststart",
                    str(output)], check=True)
    print(output)


if __name__ == "__main__":
    main()
