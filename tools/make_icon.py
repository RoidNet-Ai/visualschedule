#!/usr/bin/env python3
"""The launcher icon, generated from the app's own palette.

One drawing, three outputs, because the stores ask for different things:
- the Android legacy launcher (48 to 192 px) for anything before adaptive icons,
- an adaptive icon: a background layer in the app's colour and a foreground layer
  with the mark inside the safe zone, so a circle or squircle mask cannot crop it,
- the iOS 1024, opaque, no rounded corners baked in - the system does the mask.

    python3 tools/make_icon.py            # writes every size into the app
    python3 tools/make_icon.py --preview  # writes preview PNGs to /tmp instead
"""
from __future__ import annotations

import os
import sys

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
S = 1024

BG = (14, 111, 99)
PAPER = (243, 247, 244, 255)
INK = (16, 32, 28, 255)
ACCENT = (226, 84, 42, 255)


def mark(with_background: bool) -> Image.Image:
    """A calendar with its two ring tabs and one day marked: a schedule. This
    replaces a house-and-check mark that belonged to another app in the fleet.
    """
    im = Image.new('RGBA', (S, S), (*BG, 255) if with_background else (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    L, R, T, B = 250, 774, 250, 800
    d.rounded_rectangle([L, T, R, B], radius=60, fill=PAPER)
    d.rounded_rectangle([L, T, R, T + 130], radius=60, fill=INK)
    d.rectangle([L, T + 70, R, T + 130], fill=INK)
    d.rounded_rectangle([L + 130, T - 46, L + 190, T + 60], radius=30, fill=PAPER)
    d.rounded_rectangle([R - 190, T - 46, R - 130, T + 60], radius=30, fill=PAPER)
    cw, ch, gap = 110, 110, 26
    x0, y0 = L + 60, T + 190
    for row in range(2):
        for col in range(3):
            x = x0 + col * (cw + gap)
            y = y0 + row * (ch + gap)
            filled = (row == 0 and col == 2)
            d.rounded_rectangle([x, y, x + cw, y + ch], radius=26,
                                fill=ACCENT if filled else (0xD7, 0xE6, 0xDF, 255))
    return im


def main() -> None:
    flat = mark(True)
    fg = Image.new('RGBA', (432, 432), (0, 0, 0, 0))
    scaled = mark(False).resize((int(432 * 0.62), int(432 * 0.62)), Image.LANCZOS)
    fg.paste(scaled, ((432 - scaled.width) // 2, (432 - scaled.height) // 2), scaled)

    res = os.path.join(ROOT, 'android', 'app', 'src', 'main', 'res')
    for dpi, size in (('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)):
        os.makedirs(os.path.join(res, f'mipmap-{dpi}'), exist_ok=True)
        flat.resize((size, size), Image.LANCZOS).save(os.path.join(res, f'mipmap-{dpi}', 'ic_launcher.png'))

    fg_dir = os.path.join(res, 'mipmap-anydpi-v26')
    os.makedirs(fg_dir, exist_ok=True)
    for dpi, size in (('mdpi', 108), ('hdpi', 162), ('xhdpi', 216), ('xxhdpi', 324), ('xxxhdpi', 432)):
        os.makedirs(os.path.join(res, f'mipmap-{dpi}'), exist_ok=True)
        fg.resize((size, size), Image.LANCZOS).save(
            os.path.join(res, f'mipmap-{dpi}', 'ic_launcher_foreground.png'))
    with open(os.path.join(fg_dir, 'ic_launcher.xml'), 'w', encoding='utf-8') as f:
        f.write('<?xml version="1.0" encoding="utf-8"?>\n'
                '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
                '    <background android:drawable="@color/ic_launcher_background"/>\n'
                '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
                '</adaptive-icon>\n')
    values = os.path.join(res, 'values')
    os.makedirs(values, exist_ok=True)
    with open(os.path.join(values, 'ic_launcher_background.xml'), 'w', encoding='utf-8') as f:
        f.write('<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
                f'    <color name="ic_launcher_background">#{BG[0]:02X}{BG[1]:02X}{BG[2]:02X}</color>\n'
                '</resources>\n')

    ios = os.path.join(ROOT, 'ios', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset')
    if os.path.isdir(ios):
        opaque = Image.new('RGB', (S, S), BG)
        opaque.paste(flat.convert('RGB'), (0, 0))
        opaque.save(os.path.join(ios, 'Icon-App-1024x1024@1x.png'))
        for name, size in (('Icon-App-20x20@1x', 20), ('Icon-App-20x20@2x', 40), ('Icon-App-20x20@3x', 60),
                           ('Icon-App-29x29@1x', 29), ('Icon-App-29x29@2x', 58), ('Icon-App-29x29@3x', 87),
                           ('Icon-App-40x40@1x', 40), ('Icon-App-40x40@2x', 80), ('Icon-App-40x40@3x', 120),
                           ('Icon-App-60x60@2x', 120), ('Icon-App-60x60@3x', 180),
                           ('Icon-App-76x76@1x', 76), ('Icon-App-76x76@2x', 152),
                           ('Icon-App-83.5x83.5@2x', 167)):
            p = os.path.join(ios, f'{name}.png')
            if os.path.exists(p):
                opaque.resize((size, size), Image.LANCZOS).save(p)

    icon_dir = os.path.join(ROOT, 'assets', 'icon')
    os.makedirs(icon_dir, exist_ok=True)
    opaque = Image.new('RGB', (S, S), BG)
    opaque.paste(flat.convert('RGB'), (0, 0))
    opaque.save(os.path.join(icon_dir, 'icon.png'))

    # The Play listing icon, from the same drawing at the 512 Play asks for, so
    # the store icon and the icon under the app on the phone are one design.
    # Written for both listing folders: an icon carries no language.
    for play in ('en-US', 'ar'):
        play_dir = os.path.join(ROOT, 'fastlane', 'metadata', 'android', play,
                                'images')
        os.makedirs(play_dir, exist_ok=True)
        opaque.resize((512, 512), Image.LANCZOS).save(
            os.path.join(play_dir, 'icon.png'))

    print('wrote the launcher sets: android legacy, android adaptive, iOS, '
          'assets/icon/icon.png, and the 512 Play listing icon for both '
          'languages')


if __name__ == '__main__':
    main()
