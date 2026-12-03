#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["pillow>=10"]
# ///
"""Build the launch-screen images that flutter_native_splash reads.

    pipx run assets/splash_images.py
    cd rumad2_ui && dart run flutter_native_splash:create

Renders the in-app logo (rumad2_ui/assets/logo.svg) with Inkscape onto
transparent square canvases, into assets/splash/:

- logo.png: 512px. flutter_native_splash treats it as 4x, so it shows at
  128pt, the size of the logo circle on the Connect page.
- logo_android12.png: 1152px, the Android 12+ splash icon canvas. The system
  masks it to a 768px circle, so the logo stays inside that.
"""

from __future__ import annotations

import subprocess
import tempfile
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent  # repo root
SVG = ROOT / "rumad2_ui/assets/logo.svg"
OUT = ROOT / "assets/splash"
INKSCAPE = "/Applications/Inkscape.app/Contents/MacOS/inkscape"


def render_svg(width: int) -> Image.Image:
    with tempfile.TemporaryDirectory() as tmp:
        png = Path(tmp) / "logo.png"
        subprocess.run(
            [INKSCAPE, str(SVG), "--export-type=png",
             f"--export-width={width}", "--export-background-opacity=0",
             f"--export-filename={png}"],
            check=True, capture_output=True,
        )
        return Image.open(png).convert("RGBA")


def centered(canvas: int, fit: int) -> Image.Image:
    """The logo scaled to fit a `fit`-px box, centered on a `canvas`-px square."""
    logo = render_svg(fit * 2)
    logo.thumbnail((fit, fit), Image.LANCZOS)
    out = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    out.paste(logo, ((canvas - logo.width) // 2, (canvas - logo.height) // 2))
    return out


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    centered(512, 512).save(OUT / "logo.png")
    # A box inside the 768px circle: its diagonal is the diameter.
    centered(1152, int(768 / 2**0.5)).save(OUT / "logo_android12.png")
    print(f"wrote {OUT}")


if __name__ == "__main__":
    main()
