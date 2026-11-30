#!/usr/bin/env python3
"""Compose the native splash masters: the white wordmark only.

OWNER DECISION (2026-11-27): the launch screen is the fixed #111111 field with
the **white TokiGo wordmark** centred; there is no icon tile above it, no
parasol and no red "Go" in either appearance. The owner later restored the
parasol only on the Home Packages quick tile, from separate files.

Android 12+ therefore uses a single compact white wordmark in the icon slot;
the duplicate branding slot below it was removed because it looked like a
second, older splash. Pre-12 Android and iOS use the composed masters below.

Writes:
  assets/branding/logo_splash.png              light composed splash
  assets/branding/logo_splash_dark.png         dark composed splash
  assets/branding/logo_branding.png            Android 12+ light branding
  assets/branding/logo_branding_dark.png       Android 12+ dark branding
  assets/branding/logo_splash_android12.png    Android 12+ splash mark

The Android 12+ mark is a splash-only copy of the compact mark (same #111111
plate, smaller ink), so shrinking the splash name never shrinks the launcher
icon or the in-app AI mark, which keep using the app_icon_adaptive masters.

Then regenerate the native resources:

    dart run flutter_native_splash:create

Usage:  python tool/branding/generate_splash.py
"""
from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image, ImageDraw

# --- canonical composition spec -------------------------------------------
CANVAS = (1024, 640)  # 4x: 256x160dp on the device
WORDMARK_INK_W = 448  # 4x: 112dp of real ink (owner 2026-11-30: smaller splash name)

BRANDING_CANVAS = (800, 320)  # Android 12+ branding slot, 200x80dp @4x
BRANDING_INK_W = 640  # 4x: 160dp of real ink

# Android 12+ splash mark: mirrors build_compact_mark in generate_wordmark.py
# (1024px plate, radius 220, #111111) at 7/8 of its 612px ink — the same
# reduction as the composed splash above (512 -> 448).
ANDROID12_CANVAS = 1024
ANDROID12_INK_W = 536  # 612 * 7/8, rounded
ANDROID12_PLATE = (0x11, 0x11, 0x11)
ANDROID12_RADIUS = 220

WORDMARK_LIGHT = Path("assets/branding/logo_wordmark.png")
WORDMARK_DARK = Path("assets/branding/logo_wordmark_dark.png")

OUT_LIGHT = Path("assets/branding/logo_splash.png")
OUT_DARK = Path("assets/branding/logo_splash_dark.png")
OUT_BRANDING = Path("assets/branding/logo_branding.png")
OUT_BRANDING_DARK = Path("assets/branding/logo_branding_dark.png")
OUT_ANDROID12 = Path("assets/branding/logo_splash_android12.png")


def _load_rgba(path: Path) -> Image.Image:
    if not path.exists():
        raise SystemExit(f"missing {path} (run from the repo root)")
    return Image.open(path).convert("RGBA")


def _scaled_ink(
    path: Path, ink_width: int
) -> tuple[Image.Image, tuple[int, int], tuple[int, int]]:
    """Return the wordmark scaled to `ink_width`, plus ink offset and size."""
    image = _load_rgba(path)
    bbox = image.getbbox()
    if bbox is None:
        raise SystemExit(f"{path}: the wordmark is empty")
    ink_w = bbox[2] - bbox[0]
    ink_h = bbox[3] - bbox[1]
    scale = ink_width / ink_w
    scaled = image.resize(
        (round(image.width * scale), round(image.height * scale)),
        Image.Resampling.LANCZOS,
    )
    offset = (round(bbox[0] * scale), round(bbox[1] * scale))
    size = (round(ink_w * scale), round(ink_h * scale))
    return scaled, offset, size


def _compose(wordmark_path: Path, out: Path) -> None:
    canvas = Image.new("RGBA", CANVAS, (0, 0, 0, 0))
    wordmark, (ink_x, ink_y), (ink_w, ink_h) = _scaled_ink(
        wordmark_path, WORDMARK_INK_W
    )
    left = (CANVAS[0] - ink_w) // 2 - ink_x
    top = (CANVAS[1] - ink_h) // 2 - ink_y
    canvas.alpha_composite(wordmark, (left, top))
    canvas.save(out, format="PNG", optimize=True)
    print(f"{out}: canvas={CANVAS} wordmark={WORDMARK_INK_W}px")


def _branding(wordmark_path: Path, out: Path) -> None:
    canvas = Image.new("RGBA", BRANDING_CANVAS, (0, 0, 0, 0))
    wordmark, (ink_x, ink_y), (_, ink_h) = _scaled_ink(
        wordmark_path, BRANDING_INK_W
    )
    ink_top = (BRANDING_CANVAS[1] - ink_h) // 2
    wordmark_x = (BRANDING_CANVAS[0] - BRANDING_INK_W) // 2 - ink_x
    canvas.alpha_composite(wordmark, (wordmark_x, ink_top - ink_y))
    canvas.save(out, format="PNG", optimize=True)
    print(f"{out}: canvas={BRANDING_CANVAS} wordmark={BRANDING_INK_W}px")


def _android12(wordmark_path: Path, out: Path) -> None:
    """The compact splash mark: wordmark ink on the #111111 plate.

    Same plate geometry as build_compact_mark in generate_wordmark.py, drawn
    from the dark (fixed) wordmark master at ANDROID12_INK_W.
    """
    canvas = Image.new("RGBA", (ANDROID12_CANVAS, ANDROID12_CANVAS), (0, 0, 0, 0))
    plate = Image.new("RGBA", canvas.size, ANDROID12_PLATE + (0,))
    mask = Image.new("L", canvas.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, ANDROID12_CANVAS - 1, ANDROID12_CANVAS - 1),
        radius=ANDROID12_RADIUS,
        fill=255,
    )
    plate.putalpha(mask)
    canvas.alpha_composite(plate)
    wordmark, (ink_x, ink_y), (ink_w, ink_h) = _scaled_ink(
        wordmark_path, ANDROID12_INK_W
    )
    left = (ANDROID12_CANVAS - ink_w) // 2 - ink_x
    top = (ANDROID12_CANVAS - ink_h) // 2 - ink_y
    canvas.alpha_composite(wordmark, (left, top))
    canvas.save(out, format="PNG", optimize=True)
    print(f"{out}: canvas={(ANDROID12_CANVAS, ANDROID12_CANVAS)} wordmark={ANDROID12_INK_W}px")


def main() -> int:
    _compose(WORDMARK_LIGHT, OUT_LIGHT)
    _compose(WORDMARK_DARK, OUT_DARK)
    _branding(WORDMARK_LIGHT, OUT_BRANDING)
    _branding(WORDMARK_DARK, OUT_BRANDING_DARK)
    _android12(WORDMARK_DARK, OUT_ANDROID12)
    print("now run: dart run flutter_native_splash:create")
    return 0


if __name__ == "__main__":
    sys.exit(main())
