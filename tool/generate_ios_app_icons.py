#!/usr/bin/env python3
"""Render the iOS app icons: light and dark plates, glyph in theme color.

iOS alternate icons must ship inside the app, so each picker entry is a
pre-rendered variant. The theme colors come in a light set (pure-white
plate) and a dark set (near-black plate, name suffixed Dark); the glyph
(the primary icon's alpha
shape, scaled to 90%, kept in tool/app_icon_glyph_mask.png) filled with a
same-family gradient and a soft shadow. Rendered at 4096 and downscaled
to 1024, then palette-quantized so each icon stays small in the bundle.
The primary icon is the pink variant, with a dark appearance variant
for iOS 18 so the system swaps it with the appearance, no alert.

The CFBundleIcons declaration in ios/Runner/Info.plist is written from
the same lists below, never by hand: a full run rewrites it after
rendering, --plist-only rewrites only it, and --check fails when it has
drifted. Neither flag needs the imaging libraries.
"""

import colorsys
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "ios/Runner/Assets.xcassets")
INFO_PLIST = os.path.join(ROOT, "ios/Runner/Info.plist")
PREVIEWS = os.path.join(ROOT, "assets/images")
GLYPH = os.path.join(ROOT, "tool/app_icon_glyph_mask.png")
SIZE = 1024
SS = 4  # supersampling factor: render at 4096, downscale to 1024

# Named variants shown first in the picker.
NAMED_COLORS = {
    "AppIconDark": 0x1C1C1E,
    "AppIconPurple": 0x9333EA,
    "AppIconBlue": 0x2563EB,
    "AppIconMono": 0x6E6E73,
}

# The theme page palette, in defaultPrimaryColors order
# (lib/common/constant.dart); the picker and the plist follow it too.
THEME_COLORS = {
    "AppIconThemePeach": 0xFFB7B4,
    "AppIconThemeLightPink": 0xFFB1E8,
    "AppIconThemeRed": 0xF44847,
    "AppIconThemeBlue": 0x007AFF,
    "AppIconThemeMagenta": 0xCB30E0,
    "AppIconThemePink": 0xFF2D55,
    "AppIconThemeOrange": 0xFF8D28,
    "AppIconThemeYellow": 0xFFCC00,
    "AppIconThemeGreen": 0x34C759,
    "AppIconThemeGray": 0x8E8E93,
}


def alternate_icon_names():
    """Every alternate icon, in Info.plist declaration order."""
    theme = list(THEME_COLORS)
    return list(NAMED_COLORS) + theme + [f"{name}Dark" for name in theme]


def _icon_entry(name, indent):
    pad = "\t" * indent
    return (
        f"{pad}<key>{name}</key>\n"
        f"{pad}<dict>\n"
        f"{pad}\t<key>CFBundleIconFiles</key>\n"
        f"{pad}\t<array>\n"
        f"{pad}\t\t<string>{name}</string>\n"
        f"{pad}\t</array>\n"
        f"{pad}\t<key>UIPrerenderedIcon</key>\n"
        f"{pad}\t<false/>\n"
        f"{pad}</dict>\n"
    )


def _icons_block(key):
    alternates = "".join(
        _icon_entry(name, 3) for name in alternate_icon_names())
    return (
        f"\t<key>{key}</key>\n"
        "\t<dict>\n"
        "\t\t<key>CFBundleAlternateIcons</key>\n"
        "\t\t<dict>\n"
        f"{alternates}"
        "\t\t</dict>\n"
        + _icon_entry("CFBundlePrimaryIcon", 2).replace(
            "<string>CFBundlePrimaryIcon</string>", "<string>AppIcon</string>")
        + "\t</dict>\n"
    )


def sync_info_plist(check=False):
    """Rewrite both CFBundleIcons blocks; return True when already in sync."""
    with open(INFO_PLIST) as f:
        text = f.read()
    start = text.index("\t<key>CFBundleIcons</key>\n")
    end = text.index("\t<key>CFBundleInfoDictionaryVersion</key>\n")
    blocks = _icons_block("CFBundleIcons") + _icons_block("CFBundleIcons~ipad")
    if text[start:end] == blocks:
        return True
    if check:
        print("Info.plist icon declaration is out of sync; run "
              "tool/generate_ios_app_icons.py --plist-only", file=sys.stderr)
        return False
    with open(INFO_PLIST, "w") as f:
        f.write(text[:start] + blocks + text[end:])
    print(f"Info.plist: {len(alternate_icon_names())} alternate icons declared")
    return True



def hsv(h, s, v):
    r, g, b = colorsys.hsv_to_rgb((h % 360) / 360, s, v)
    return np.array([r, g, b], dtype=np.float32)


def palette_for(color):
    """Glyph gradient stops and shadow tint for a seed color or hue."""
    if isinstance(color, int):
        r, g, b = ((color >> 16) & 255) / 255, ((color >> 8) & 255) / 255, (color & 255) / 255
        h, s, v = colorsys.rgb_to_hsv(r, g, b)
        h *= 360
    else:
        h, s, v = float(color), 0.85, 1.0
    if s < 0.12:  # gray or black seed: keep it neutral
        glyph = [hsv(h, 0.03, max(0.08, v - 0.25)), hsv(h, 0.02, v),
                 hsv(h, 0.01, min(0.85, v + 0.35))]
        shadow = hsv(h, 0.03, 0.45)
    else:
        glyph = [
            hsv(h - 6, min(1.0, s + 0.28), 0.90),
            hsv(h, min(1.0, s + 0.08), max(0.92, v)),
            hsv(h + 8, max(0.16, s - 0.38), 1.0),
        ]
        shadow = hsv(h, min(1.0, s + 0.1), 0.85)
    return glyph, shadow


def diagonal(size, stops):
    """Three-stop diagonal gradient, first stop at the bottom left."""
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
    """The glyph shape at 90% of the canvas height, centered."""
    glyph = Image.open(GLYPH).convert("L")
    target_h = int(size * 0.90)
    target_w = int(glyph.size[0] * target_h / glyph.size[1])
    glyph = glyph.resize((target_w, target_h), Image.LANCZOS)
    mask = Image.new("L", (size, size), 0)
    mask.paste(glyph, ((size - target_w) // 2, (size - target_h) // 2))
    return mask


def render(color, mask, dark=False):
    size = SIZE * SS
    glyph_stops, shadow = palette_for(color)
    # Pure-white plate for the light set; the dark set mirrors it in
    # near-black, a touch deeper toward the bottom left.
    plate_colors = ([(8, 8, 11), (18, 18, 23), (34, 34, 42)] if dark else
                    [(255, 255, 255), (255, 255, 255), (255, 255, 255)])
    plate = [np.array(c, dtype=np.float32) / 255 for c in plate_colors]
    img = diagonal(size, plate)
    # A whisper of the glyph's hue behind it on the dark set only, so the
    # light plate stays pure white; glass light top-left.
    ambient = radial(size, size * 0.5, size * 0.46, size * 0.72)[..., None]
    img = img + (shadow - img) * ambient * (0.16 if dark else 0.0)
    light = radial(size, size * 0.12, size * 0.02, size * 0.95)[..., None]
    img = img + (1 - img) * light * (0.10 if dark else 0.05)
    base = Image.fromarray((np.clip(img, 0, 1) * 255).astype(np.uint8))

    # Soft colored shadow under the glyph, offset down a little.
    shadow_mask = Image.new("L", (size, size), 0)
    shadow_mask.paste(mask, (0, int(size * 0.012)))
    shadow_mask = shadow_mask.filter(ImageFilter.GaussianBlur(size * 0.028))
    shadow_img = Image.new("RGB", (size, size), tuple((shadow * 255).astype(int)))
    base = Image.composite(shadow_img, base,
                           shadow_mask.point(lambda a: int(a * 0.38)))

    # Glyph body with its own gradient (bright at the top right).
    glyph_rgb = Image.fromarray(
        (np.clip(diagonal(size, glyph_stops), 0, 1) * 255).astype(np.uint8))
    base = Image.composite(glyph_rgb, base, mask)

    # Inner top light: the glyph less a downward-shifted copy of itself.
    shifted = Image.new("L", (size, size), 0)
    shifted.paste(mask, (0, int(size * 0.006)))
    rim = np.clip(
        np.asarray(mask, dtype=np.int16) - np.asarray(shifted, dtype=np.int16),
        0, 255).astype(np.uint8)
    rim_img = Image.fromarray(rim).filter(ImageFilter.GaussianBlur(size * 0.002))
    white = Image.new("RGB", (size, size), (255, 255, 255))
    base = Image.composite(white, base, rim_img.point(lambda a: int(a * 0.30)))

    return base.resize((SIZE, SIZE), Image.LANCZOS)


def save_icon(name, image, preview=False, dark_image=None):
    folder = os.path.join(ASSETS, f"{name}.appiconset")
    os.makedirs(folder, exist_ok=True)
    images = [{
        "filename": "Icon-1024.png",
        "idiom": "universal",
        "platform": "ios",
        "size": "1024x1024",
    }]
    if dark_image is not None:
        images.append({
            "appearances": [{"appearance": "luminosity", "value": "dark"}],
            "filename": "Icon-1024-Dark.png",
            "idiom": "universal",
            "platform": "ios",
            "size": "1024x1024",
        })
    contents = {"images": images, "info": {"author": "xcode", "version": 1}}
    with open(os.path.join(folder, "Contents.json"), "w") as f:
        json.dump(contents, f, separators=(",", ":"))
    quantized = image.quantize(
        colors=160, method=Image.Quantize.MEDIANCUT,
        dither=Image.Dither.FLOYDSTEINBERG)
    path = os.path.join(folder, "Icon-1024.png")
    quantized.save(path, "PNG", optimize=True)
    if dark_image is not None:
        dark_image.quantize(
            colors=160, method=Image.Quantize.MEDIANCUT,
            dither=Image.Dither.FLOYDSTEINBERG).save(
            os.path.join(folder, "Icon-1024-Dark.png"), "PNG", optimize=True)
    if preview:
        # The picker's in-app preview, at the size the other previews use.
        image.resize((216, 216), Image.LANCZOS).quantize(
            colors=160, method=Image.Quantize.MEDIANCUT,
            dither=Image.Dither.FLOYDSTEINBERG).save(
            os.path.join(PREVIEWS, f"{name}.png"), "PNG", optimize=True)
    return os.path.getsize(path)


def main(argv):
    if argv == ["--check"]:
        return 0 if sync_info_plist(check=True) else 1
    if argv == ["--plist-only"]:
        sync_info_plist()
        return 0
    if argv:
        print(__doc__, file=sys.stderr)
        return 2
    global np, Image, ImageFilter
    import numpy as np
    from PIL import Image, ImageFilter
    mask = glyph_mask(SIZE * SS)
    total = 0
    count = 0
    pink = THEME_COLORS["AppIconThemeLightPink"]
    size = save_icon("AppIcon", render(pink, mask), True,
                     dark_image=render(pink, mask, dark=True))
    total += size
    count += 1
    print(f"AppIcon (+dark): {size // 1024} KB")
    jobs = [(name, color, False) for name, color in NAMED_COLORS.items()]
    jobs += [(name, color, False) for name, color in THEME_COLORS.items()]
    jobs += [(f"{name}Dark", color, True)
             for name, color in THEME_COLORS.items()]
    for name, color, dark in jobs:
        size = save_icon(name, render(color, mask, dark=dark), True)
        total += size
        count += 1
        print(f"{name}: {size // 1024} KB")
    print(f"{count} icons, {total / 1024 / 1024:.2f} MB total")
    sync_info_plist()
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
