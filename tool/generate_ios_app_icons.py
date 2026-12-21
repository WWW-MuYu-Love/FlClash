#!/usr/bin/env python3
"""Render the iOS alternate app icons: theme colors and a hue wheel.

iOS alternate icons must ship inside the app, so the custom-color picker
maps the picked color to the nearest of these pre-rendered hue variants.
Each icon keeps the approved design language: a deep diagonal gradient
plate in the color's family, the glyph (the primary icon's alpha shape,
scaled to 90%) filled with a same-family gradient, a soft glow behind it
and a glass light from the top left. Rendered at 4096 and downscaled to
1024, then palette-quantized so each icon stays small in the bundle.
"""

import colorsys
import json
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "ios/Runner/Assets.xcassets")
PRIMARY = os.path.join(ASSETS, "AppIcon.appiconset/Icon-1024.png")
SIZE = 1024
SS = 4  # supersampling factor: render at 4096, downscale to 1024

# The theme page palette (defaultPrimaryColors in lib/common/constant.dart).
THEME_COLORS = {
    "AppIconThemeLightPink": 0xFFB1E8,
    "AppIconThemeBlue": 0x007AFF,
    "AppIconThemeRed": 0xF44847,
    "AppIconThemePink": 0xFF2D55,
    "AppIconThemeOrange": 0xFF8D28,
    "AppIconThemeYellow": 0xFFCC00,
    "AppIconThemeGreen": 0x34C759,
    "AppIconThemeMagenta": 0xCB30E0,
    "AppIconThemeGray": 0x8E8E93,
}

# The custom-color wheel: one variant every 10 degrees of hue.
HUE_STEP = 10
HUES = list(range(0, 360, HUE_STEP))


def hsv(h, s, v):
    r, g, b = colorsys.hsv_to_rgb((h % 360) / 360, s, v)
    return np.array([r, g, b], dtype=np.float32)


def palette_for(color):
    """Plate and glyph gradient stops for a seed color (0xRRGGBB or hue)."""
    if isinstance(color, int):
        r, g, b = ((color >> 16) & 255) / 255, ((color >> 8) & 255) / 255, (color & 255) / 255
        h, s, v = colorsys.rgb_to_hsv(r, g, b)
        h *= 360
    else:
        h, s, v = float(color), 0.85, 1.0
    if s < 0.12:  # gray seed: keep it neutral
        plate = [hsv(h, 0.06, 0.30), hsv(h, 0.05, 0.16), hsv(h, 0.04, 0.07)]
        glyph = [hsv(h, 0.04, 0.55), hsv(h, 0.03, 0.78), hsv(h, 0.02, 0.97)]
        glow = hsv(h, 0.05, 0.85)
    else:
        plate = [
            hsv(h - 8, min(1.0, s + 0.15), 0.34),
            hsv(h, min(1.0, s + 0.18), 0.20),
            hsv(h + 6, min(1.0, s + 0.20), 0.09),
        ]
        glyph = [
            hsv(h - 6, min(1.0, s + 0.10), 0.82),
            hsv(h, max(0.55, s - 0.05), 1.0),
            hsv(h + 10, max(0.18, s - 0.55), 1.0),
        ]
        glow = hsv(h, max(0.5, s - 0.1), 1.0)
    return plate, glyph, glow


def diagonal(size, stops):
    """Three-stop diagonal gradient, dark at the bottom left."""
    y, x = np.mgrid[0:size, 0:size].astype(np.float32)
    t = (x + (size - y)) / (2 * size)  # 0 bottom-left, 1 top-right
    img = np.zeros((size, size, 3), dtype=np.float32)
    lo = t < 0.5
    for c in range(3):
        img[..., c] = np.where(
            lo,
            stops[0][c] + (stops[1][c] - stops[0][c]) * (t * 2),
            stops[1][c] + (stops[2][c] - stops[1][c]) * (t * 2 - 1),
        )
    return img


def radial(size, cx, cy, radius):
    y, x = np.mgrid[0:size, 0:size].astype(np.float32)
    d = np.sqrt((x - cx) ** 2 + (y - cy) ** 2) / radius
    return np.clip(1 - d, 0, 1) ** 2


def glyph_mask(size):
    """The primary icon's alpha shape at 90%, centered, at render size."""
    alpha = Image.open(PRIMARY).convert("RGBA").getchannel("A")
    box = alpha.getbbox()
    glyph = alpha.crop(box)
    # The primary glyph nearly fills the canvas height; 90% of the canvas
    # for its longer side matches the approved variants' breathing room.
    target_h = int(size * 0.90)
    target_w = int(glyph.size[0] * target_h / glyph.size[1])
    glyph = glyph.resize((target_w, target_h), Image.LANCZOS)
    mask = Image.new("L", (size, size), 0)
    mask.paste(glyph, ((size - target_w) // 2, (size - target_h) // 2))
    return mask


def render(color, mask):
    size = SIZE * SS
    plate_stops, glyph_stops, glow = palette_for(color)
    # Plate: gradient reversed so the deep end sits bottom-left.
    img = diagonal(size, plate_stops[::-1])
    # Ambient glow behind the glyph.
    ambient = radial(size, size * 0.5, size * 0.46, size * 0.72)[..., None]
    img = img + (glow - img) * ambient * 0.35
    # Glass light from the top left and a soft vignette.
    light = radial(size, size * 0.12, size * 0.02, size * 0.95)[..., None]
    img = img + (1 - img) * light * 0.10
    vignette = radial(size, size * 0.5, size * 0.5, size * 0.78)[..., None]
    img = img * (0.82 + 0.18 * vignette)
    base = Image.fromarray((np.clip(img, 0, 1) * 255).astype(np.uint8))

    # Glyph shadow/glow: blurred mask tinted with the glow color.
    glow_mask = mask.filter(ImageFilter.GaussianBlur(size * 0.035))
    glow_img = Image.new("RGB", (size, size), tuple((glow * 255).astype(int)))
    base = Image.composite(glow_img, base, glow_mask.point(lambda a: int(a * 0.55)))

    # Glyph body with its own gradient (bright at the top right).
    glyph_img = diagonal(size, glyph_stops)
    glyph_rgb = Image.fromarray((np.clip(glyph_img, 0, 1) * 255).astype(np.uint8))
    base = Image.composite(glyph_rgb, base, mask)

    # Inner top light: the glyph less a downward-shifted copy of itself.
    shifted = Image.new("L", (size, size), 0)
    shifted.paste(mask, (0, int(size * 0.006)))
    rim = np.clip(
        np.asarray(mask, dtype=np.int16) - np.asarray(shifted, dtype=np.int16),
        0,
        255,
    ).astype(np.uint8)
    rim_img = Image.fromarray(rim).filter(ImageFilter.GaussianBlur(size * 0.002))
    white = Image.new("RGB", (size, size), (255, 255, 255))
    base = Image.composite(white, base, rim_img.point(lambda a: int(a * 0.35)))

    return base.resize((SIZE, SIZE), Image.LANCZOS)


def save_icon(name, image):
    folder = os.path.join(ASSETS, f"{name}.appiconset")
    os.makedirs(folder, exist_ok=True)
    contents = {
        "images": [
            {
                "filename": "Icon-1024.png",
                "idiom": "universal",
                "platform": "ios",
                "size": "1024x1024",
            }
        ],
        "info": {"author": "xcode", "version": 1},
    }
    with open(os.path.join(folder, "Contents.json"), "w") as f:
        json.dump(contents, f, separators=(",", ":"))
    # Palette-quantize with dithering: gradients stay smooth, size drops
    # from ~650 KB to roughly 130-180 KB per icon.
    quantized = image.quantize(
        colors=160, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.FLOYDSTEINBERG
    )
    path = os.path.join(folder, "Icon-1024.png")
    quantized.save(path, "PNG", optimize=True)
    return os.path.getsize(path)


def main():
    mask = glyph_mask(SIZE * SS)
    total = 0
    count = 0
    for name, color in THEME_COLORS.items():
        size = save_icon(name, render(color, mask))
        total += size
        count += 1
        print(f"{name}: {size // 1024} KB")
    for hue in HUES:
        name = f"AppIconHue{hue:03d}"
        size = save_icon(name, render(hue, mask))
        total += size
        count += 1
        print(f"{name}: {size // 1024} KB")
    print(f"{count} icons, {total / 1024 / 1024:.2f} MB total")


if __name__ == "__main__":
    sys.exit(main())
