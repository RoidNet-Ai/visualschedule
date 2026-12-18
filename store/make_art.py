#!/usr/bin/env python3
"""Store art for Visual Schedule.

The kit that draws this lives in RoidNet-Ai/roidnet-workflows under store-sheet:
the template, the sizes, the per-store frame limits and the four gates are shared
so that a new app inherits them instead of copying them. This repo supplies only
its own palette names, its copy and its captures, in store/sheet_config.py.

The kit draws every size from one capture per frame, which leaves the iPad set
showing a phone screen in a tablet canvas. So after the kit's pass,
store/make_tablet_art.py redraws the iPad set from this app's tablet renders.

    STORE_SHEET_PATH=/path/to/roidnet-workflows/store-sheet \
        python3 store/make_art.py
"""
from __future__ import annotations

import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

sys.path.insert(0, os.environ.get(
    'STORE_SHEET_PATH',
    os.path.join(ROOT, '..', 'roidnet-workflows', 'store-sheet')))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from sheet import render  # noqa: E402
from sheet_config import CONFIG  # noqa: E402
import make_tablet_art  # noqa: E402

if __name__ == '__main__':
    render.run(ROOT, CONFIG)
    make_tablet_art.run(ROOT, CONFIG)
