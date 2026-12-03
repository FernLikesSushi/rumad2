#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["pillow>=10", "numpy>=1.26"]
# ///
"""Build the Android adaptive-icon layers that flutter_launcher_icons reads.

    pipx run assets/android_icon_layers.py
    cd rumad2_ui && dart run flutter_launcher_icons

The Icon Composer exports have the background baked in, but an adaptive icon needs the
logo on its own layer. This renders assets/logo_layered.svg with Inkscape and writes,
into assets/generated/:

- foreground.png: the logo, shrunk to stay inside the 66dp safe circle of the 108dp canvas
- monochrome.png: the same shape with its dark outlines cut out (Android 13 themed icons)
- background.png: the export's own top-to-bottom gradient
"""

from __future__ import annotations

import subprocess
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent  # repo root
SVG = ROOT / "assets/logo_layered.svg"
EXPORT = ROOT / "assets/composer/apple_icon 2 Exports/apple_icon 2-iOS-Default-1024@1x.png"
OUT = ROOT / "assets/generated"
INKSCAPE = "/Applications/Inkscape.app/Contents/MacOS/inkscape"
N = 1024
SAFE = 66 / 108 / 2  # safe-circle radius as a fraction of the canvas


def render_svg() -> Image.Image:
    with tempfile.TemporaryDirectory() as tmp:
        png = Path(tmp) / "logo.png"
        subprocess.run([INKSCAPE, str(SVG), "--export-type=png", f"--export-filename={png}",
                        f"--export-width={N}", "--export-background-opacity=0"],
                       check=True, capture_output=True)
        return Image.open(png).convert("RGBA")


def fit_to_safe_zone(logo: Image.Image) -> Image.Image:
    a = np.asarray(logo.getchannel("A"))
    ys, xs = np.nonzero(a > 128)
    cy, cx = (ys.min() + ys.max()) / 2, (xs.min() + xs.max()) / 2
    radius = np.sqrt((xs - cx) ** 2 + (ys - cy) ** 2).max()
    scale = SAFE * N / radius
    size = round(N * scale)
    small = logo.resize((size, size), Image.LANCZOS)
    canvas = Image.new("RGBA", (N, N))
    canvas.alpha_composite(small, (round(N / 2 - cx * scale), round(N / 2 - cy * scale)))
    return canvas


def monochrome(fg: Image.Image) -> Image.Image:
    a = np.asarray(fg, dtype=np.float64) / 255
    lum = a[..., :3] @ np.array([0.2126, 0.7152, 0.0722])
    alpha = a[..., 3] * np.clip((lum - 0.2) / 0.3, 0, 1)
    out = np.dstack([np.ones((N, N, 3)), alpha])
    return Image.fromarray(np.rint(out * 255).astype(np.uint8), "RGBA")


def background() -> Image.Image:
    export = np.asarray(Image.open(EXPORT).convert("RGB"), dtype=np.float64)
    top = export[48:96, N // 2 - 32 : N // 2 + 32].mean(axis=(0, 1))
    bottom = export[N - 96 : N - 48, N // 2 - 32 : N // 2 + 32].mean(axis=(0, 1))
    t = np.linspace(0, 1, N)[:, None]
    rows = top * (1 - t) + bottom * t
    rgb = np.repeat(rows[:, None, :], N, axis=1)
    return Image.fromarray(np.rint(rgb).astype(np.uint8), "RGB")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    fg = fit_to_safe_zone(render_svg())
    for name, im in {"foreground": fg, "monochrome": monochrome(fg), "background": background()}.items():
        path = OUT / f"{name}.png"
        im.save(path, optimize=True)
        print(path.relative_to(ROOT))


if __name__ == "__main__":
    main()
