#!/usr/bin/env python3
"""Fetch / generate every binary asset before building the Flutter app.

The repository stays text-only; this script (run in CI before `flutter pub
get`) materialises:
  * Vazirmatn fonts            — downloaded from the official GitHub repo
  * Orbitron fonts             — downloaded from the Fontsource CDN
  * click.wav / tuning.wav     — synthesised mechanically (stdlib only)
  * icon.png (app icon source) — drawn with PIL

Usage:  python3 tools/fetch_assets.py
"""
import math
import os
import random
import struct
import sys
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets")
FONTS = os.path.join(ASSETS, "fonts")
SOUNDS = os.path.join(ASSETS, "sounds")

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


def gen_icon() -> None:
    from PIL import Image, ImageDraw, ImageFilter

    W = 1024
    img = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    def lerp(a, b, t):
        return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(4))

    # --- wooden body with vertical gradient (rounded square)
    body_colors = [(92, 54, 32, 255), (62, 34, 18, 255), (36, 19, 10, 255)]
    body = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    bdraw = ImageDraw.Draw(body)
    top, bottom = 28, W - 28
    for y in range(top, bottom):
        t = (y - top) / (bottom - top)
        c = lerp(body_colors[0], body_colors[1], min(1.0, t / 0.55)) if t < 0.55 \
            else lerp(body_colors[1], body_colors[2], (t - 0.55) / 0.45)
        bdraw.line([(28, y), (W - 28, y)], fill=c)
    # wood grain streaks
    rng = random.Random(7)
    for _ in range(60):
        y0 = rng.uniform(top, bottom)
        amp = rng.uniform(3, 9)
        phase = rng.uniform(0, math.tau)
        color = (0, 0, 0, 22) if rng.random() < 0.5 else (255, 255, 255, 14)
        pts = [(x, y0 + math.sin(x / 48 + phase) * amp) for x in range(28, W - 28, 6)]
        bdraw.line(pts, fill=color, width=rng.choice([1, 1, 2]))
    mask = Image.new("L", (W, W), 0)
    ImageDraw.Draw(mask).rounded_rectangle([28, 28, W - 28, W - 28], radius=170, fill=255)
    img.paste(body, (0, 0), mask)

    # --- brass trim
    for r, alpha in ((12, 255), (26, 120)):
        draw.rounded_rectangle(
            [28 + r - 12, 28 + r - 12, W - 28 - r + 12, W - 28 - r + 12],
            radius=170 - r + 12 if r > 12 else 170,
            outline=(200, 160, 90, alpha),
            width=6 if r == 12 else 2,
        )
    draw.rounded_rectangle([44, 44, W - 44, W - 44], radius=150,
                           outline=(110, 82, 40, 255), width=4)

    # --- inset panel
    draw.rounded_rectangle([90, 90, W - 90, W - 90], radius=110,
                           fill=(22, 12, 6, 150))

    # --- amber dial glow (upper area)
    dial_cx, dial_cy, dial_r = W * 0.34, W * 0.32, W * 0.17
    glow = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    gdraw = ImageDraw.Draw(glow)
    gdraw.ellipse([dial_cx - dial_r, dial_cy - dial_r, dial_cx + dial_r, dial_cy + dial_r],
                  fill=(255, 140, 26, 210))
    gdraw.ellipse([dial_cx - dial_r * 0.55, dial_cy - dial_r * 0.55,
                   dial_cx + dial_r * 0.55, dial_cy + dial_r * 0.55],
                  fill=(255, 200, 90, 230))
    glow = glow.filter(ImageFilter.GaussianBlur(18))
    img.alpha_composite(glow)
    draw.ellipse([dial_cx - dial_r, dial_cy - dial_r, dial_cx + dial_r, dial_cy + dial_r],
                 outline=(210, 150, 60, 255), width=8)
    # scale ticks around right half of dial
    for i in range(9):
        ang = math.radians(-90 + i * 22)
        x1 = dial_cx + math.cos(ang) * dial_r * 0.80
        y1 = dial_cy + math.sin(ang) * dial_r * 0.80
        x2 = dial_cx + math.cos(ang) * dial_r * 0.95
        y2 = dial_cy + math.sin(ang) * dial_r * 0.95
        draw.line([(x1, y1), (x2, y2)], fill=(120, 70, 20, 255), width=6)
    # red needle
    draw.line([(dial_cx - 10, dial_cy - dial_r * 0.75), (dial_cx + 6, dial_cy + dial_r * 0.75)],
              fill=(255, 59, 31, 255), width=14)

    # --- magic eye tube (green)
    eye_cx, eye_cy, eye_r = W * 0.66, W * 0.30, W * 0.085
    draw.ellipse([eye_cx - eye_r - 8, eye_cy - eye_r - 8,
                  eye_cx + eye_r + 8, eye_cy + eye_r + 8],
                 outline=(110, 82, 40, 255), width=7)
    halo = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    hdraw = ImageDraw.Draw(halo)
    hdraw.ellipse([eye_cx - eye_r, eye_cy - eye_r, eye_cx + eye_r, eye_cy + eye_r],
                  fill=(57, 255, 122, 220))
    halo = halo.filter(ImageFilter.GaussianBlur(10))
    img.alpha_composite(halo)
    draw.ellipse([eye_cx - eye_r * 0.35, eye_cy - eye_r * 0.35,
                  eye_cx + eye_r * 0.35, eye_cy + eye_r * 0.35],
                 fill=(8, 20, 10, 255))

    # --- speaker grille (lower area)
    gy0, gy1 = W * 0.46, W * 0.86
    gx0, gx1 = W * 0.10, W * 0.90
    draw.rounded_rectangle([gx0, gy0, gx1, gy1], radius=60, fill=(23, 16, 10, 255),
                           outline=(176, 141, 87, 255), width=8)
    cell = 36
    for x in range(int(gx0) + 14, int(gx1) - 8, cell):
        draw.rounded_rectangle([x, gy0 + 14, x + 16, gy1 - 14], radius=7,
                               fill=(122, 90, 46, 255))
    for y in range(int(gy0) + 14, int(gy1) - 8, cell * 2):
        draw.rounded_rectangle([gx0 + 14, y, gx1 - 14, y + 12], radius=5,
                               fill=(35, 22, 10, 200))
    # badge
    draw.rounded_rectangle([W * 0.24, W * 0.60, W * 0.76, W * 0.70], radius=22,
                           fill=(200, 160, 90, 255), outline=(110, 82, 40, 255), width=4)

    # --- green power LED
    led_cx, led_cy = W * 0.82, W * 0.40
    halo2 = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    h2 = ImageDraw.Draw(halo2)
    h2.ellipse([led_cx - 22, led_cy - 22, led_cx + 22, led_cy + 22],
               fill=(57, 255, 122, 230))
    halo2 = halo2.filter(ImageFilter.GaussianBlur(8))
    img.alpha_composite(halo2)

    img = img.resize((512, 512), Image.LANCZOS)
    img.save(os.path.join(ASSETS, "icon.png"))
    print("generated icon.png (512x512)")


# ------------------------------------------------------------------- main


def main() -> int:
    fetch_fonts()
    gen_sounds()
    gen_icon()
    print("all assets ready")
    return 0


if __name__ == "__main__":
    sys.exit(main())
