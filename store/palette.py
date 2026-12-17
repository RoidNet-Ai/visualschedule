"""The store sheet's colours, read from the app's own theme.

The sheet is part of the app it sells, so its ground, pill, accent word and ink
come from the same constants the app's screens use - lib/app_config.dart. No
colour is typed here, and a name that no longer exists stops the render instead
of letting this app quietly wear another app's palette.
"""
from __future__ import annotations

import pathlib
import re

CONFIG = pathlib.Path(__file__).resolve().parent.parent / 'lib' / 'app_config.dart'
_COLOR = re.compile(r'static const (\w+) = Color\(0xFF([0-9A-Fa-f]{6})\);')


def colours() -> dict[str, tuple[int, int, int]]:
    src = CONFIG.read_text(encoding='utf-8')
    found = {m.group(1): tuple(int(m.group(2)[i:i + 2], 16) for i in (0, 2, 4))
             for m in _COLOR.finditer(src)}
    if not found:
        raise SystemExit(f'no colours found in {CONFIG}')
    return found


def store_palette(spec: tuple[str, str, str, str, str]) -> tuple:
    """(ground top, ground bottom, pill, accent word, ink) by constant name."""
    have = colours()
    missing = [name for name in spec if name not in have]
    if missing:
        raise SystemExit(
            f'{", ".join(missing)} missing from {CONFIG}: the store sheet must '
            f'take its colours from this app, not from another app\'s')
    return tuple(have[name] for name in spec)
