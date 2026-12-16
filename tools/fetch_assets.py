#!/usr/bin/env python3
"""Fetch / generate every binary asset before building the Flutter app.

The repository stays text-only; this script (run in CI before `flutter pub
get`) materialises:
  * icon.png / icon_foreground.png — decoded from the base64 product photo of
    the wooden radio (tools/assets_b64/radio_icon.jpg.b64), autocropped and
    padded for standard + adaptive launcher icons
  * Vazirmatn fonts            — downloaded from the official GitHub repo
  * Orbitron fonts             — downloaded from the Fontsource CDN
  * click.wav / tuning.wav     — synthesised mechanically (stdlib only)

Usage:  python3 tools/fetch_assets.py
"""
import base64
import io
import math
import os
import random
import struct
import sys
import urllib.request

from PIL import Image, ImageChops

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets")
FONTS = os.path.join(ASSETS, "fonts")
SOUNDS = os.path.join(ASSETS, "sounds")
ICON_B64 = os.path.join(ROOT, "tools", "assets_b64", "radio_icon.jpg.b64")

FONT_URLS = {
    os.path.join(FONTS, "Vazirmatn-Regular.ttf"): (
        "https://raw.githubusercontent.com/rastikerdar/vazirmatn/master/"
        "fonts/ttf/Vazirmatn-Regular.ttf"
    ),
    os.path.join(FONTS, "Vazirmatn-Bold.ttf"): (
        "https://raw.githubusercontent.com/rastikerdar/vazirmatn/master/"
        "fonts/ttf/Vazirmatn-Bold.ttf"
    ),
    os.path.join(FONTS, "Orbitron-Regular.ttf"): (
        "https://cdn.jsdelivr.net/fontsource/fonts/orbitron@latest/"
        "latin-400-normal.ttf"
    ),
    os.path.join(FONTS, "Orbitron-Bold.ttf"): (
        "https://cdn.jsdelivr.net/fontsource/fonts/orbitron@latest/"
        "latin-700-normal.ttf"
    ),
}

# ------------------------------------------------------------------ fonts


def fetch_fonts() -> None:
    os.makedirs(FONTS, exist_ok=True)
    for path, url in FONT_URLS.items():
        if os.path.exists(path) and os.path.getsize(path) > 10000:
            print(f"ok (cached) {os.path.basename(path)}")
            continue
        req = urllib.request.Request(url, headers={"User-Agent": "VintageRadio/1.0"})
        with urllib.request.urlopen(req, timeout=60) as resp:
            data = resp.read()
        if len(data) < 10000:
            raise RuntimeError(f"font too small: {url}")
        with open(path, "wb") as fh:
            fh.write(data)
        print(f"downloaded {os.path.basename(path)} ({len(data)} bytes)")


# ----------------------------------------------------------------- sounds


def synth_wav(path, gen) -> None:
    sr = 44100
    samples = [gen(t, i, sr) for i, t in enumerate(gen.timeline(sr))]
    with open(path, "wb") as fh:
        fh.write(b"RIFF")
        payload = b"".join(struct.pack("<h", max(-32767, min(32767, int(s * 32767)))) for s in samples)
        fh.write(struct.pack("<I", 36 + len(payload)))
        fh.write(b"WAVEfmt ")
        fh.write(struct.pack("<IHHIIHH", 16, 1, 1, sr, sr * 2, 2, 16))
        fh.write(b"data")
        fh.write(struct.pack("<I", len(payload)))
        fh.write(payload)
    print(f"generated {os.path.basename(path)} ({len(samples)} frames)")


class ClickGen:
    """Short mechanical key click: filtered noise burst + tiny body ping."""

    dur = 0.045

    def timeline(self, sr):
        return [i / sr for i in range(int(sr * self.dur))]

    def __call__(self, t, i, sr):
        if not hasattr(self, "_lp"):
            random.seed(7)
            self._lp = 0.0
        env = math.exp(-t * 130)
        raw = random.uniform(-1, 1)
        self._lp += 0.55 * (raw - self._lp)
        body = math.sin(2 * math.pi * 1400 * t) * math.exp(-t * 200) * 0.7
        return (self._lp * 1.4 + body) * env * 0.9


class TuningGen:
    """Short tuning scrub: rising sweep with light noise."""

    dur = 0.22

    def timeline(self, sr):
        return [i / sr for i in range(int(sr * self.dur))]

    def __call__(self, t, i, sr):
        if not hasattr(self, "_lp"):
            random.seed(11)
            self._lp = 0.0
        f = 620 + 900 * (t / self.dur) + 40 * math.sin(2 * math.pi * 9 * t)
        env = math.exp(-t * 6)
        raw = random.uniform(-1, 1)
        self._lp += 0.35 * (raw - self._lp)
        tone = math.sin(2 * math.pi * f * t) * 0.55
        return (tone + self._lp * 0.5) * env * 0.6


def gen_sounds() -> None:
    os.makedirs(SOUNDS, exist_ok=True)
    synth_wav(os.path.join(SOUNDS, "click.wav"), ClickGen())
    synth_wav(os.path.join(SOUNDS, "tuning.wav"), TuningGen())


# ------------------------------------------------------------------- icon


def _load_photo() -> Image.Image:
    """Decode the base64 product photo of the wooden radio."""
    with open(ICON_B64, "r") as fh:
        raw = fh.read().strip()
    data = base64.b64decode("".join(raw.split()))
    img = Image.open(io.BytesIO(data)).convert("RGB")

    # Autocrop any residual white margins.
    bg = Image.new("RGB", img.size, (255, 255, 255))
    diff = ImageChops.difference(img, bg)
    diff = ImageChops.add(diff, diff, 2.0, -24)
    bbox = diff.getbbox()
    if bbox:
        img = img.crop(bbox)
    return img


def _place(img: Image.Image, side: int, fill: float) -> Image.Image:
    """Place the photo on a transparent square canvas."""
    target = int(side * fill)
    if img.width >= img.height:
        new_w = target
        new_h = int(img.height * target / img.width)
    else:
        new_h = target
        new_w = int(img.width * target / img.height)
    scaled = img.resize((new_w, new_h), Image.LANCZOS)
    canvas = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    canvas.paste(scaled, ((side - new_w) // 2, (side - new_h) // 2))
    return canvas


def gen_icon() -> None:
    photo = _load_photo()
    # Standard / round launcher icon (moderate padding).
    icon = _place(photo, 1024, 0.94)
    icon.save(os.path.join(ASSETS, "icon.png"))
    # Adaptive-icon foreground (safe zone: only ~66% of the canvas is
    # guaranteed visible, so the radio occupies ~52%).
    fg = _place(photo, 1024, 0.52)
    fg.save(os.path.join(ASSETS, "icon_foreground.png"))
    print("generated icon.png + icon_foreground.png (1024x1024)")


# ------------------------------------------------------------------- main


def main() -> int:
    fetch_fonts()
    gen_sounds()
    gen_icon()
    print("all assets ready")
    return 0


if __name__ == "__main__":
    sys.exit(main())
