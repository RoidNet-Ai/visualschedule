#!/usr/bin/env python3
"""The tablet store set, drawn from the app rendered at tablet size.

The shared kit in RoidNet-Ai/roidnet-workflows/store-sheet draws every size of
a sheet from one capture per frame, so its iPad output is a phone screen sitting
in a tablet canvas. A shopper on an iPad should see the tablet layout, so this
app renders its screens a second time at 2064x2752 (`test/goldens-ipad`, written
by `test/capture_test.dart`) and draws the iPad set from those.

Same template, same copy, same palette and the same four gates as the phone set:
this file only swaps which capture each frame shows and the canvas size.

    STORE_SHEET_PATH=/path/to/roidnet-workflows/store-sheet \
        python3 store/make_tablet_art.py
"""
from __future__ import annotations

import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

sys.path.insert(0, os.environ.get(
    'STORE_SHEET_PATH',
    os.path.join(ROOT, '..', 'roidnet-workflows', 'store-sheet')))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from PIL import Image  # noqa: E402

from sheet import artkit as K  # noqa: E402
from sheet import counts as C  # noqa: E402
from sheet import gates as G  # noqa: E402
from sheet import palette as P  # noqa: E402

# Apple's Arabic folder is ar-SA; the captures carry the short locale.
SHOT = {'en': 'en-US', 'ar': 'ar-SA'}
TABLET = (2064, 2752)
CAPTURES = '{root}/test/goldens-ipad/{capture}.png'


def _frames_for(config, lang):
    frames = config['frames']
    return frames[lang] if isinstance(frames, dict) else frames


def run(app_root, config, dry_run=False):
    palette = P.store_palette(app_root, tuple(config['palette']))
    K.FONTS = os.path.join(app_root, 'assets', 'fonts')
    template = config.get('template', {})
    K.FONT_LAYOUT = template.get('fonts', 'flat')
    K.SUB_GAP_U = template.get('sub_gap', 74)
    K.PHONE_MODE = template.get('phone', 'fixed')
    K.DISPLAY = template.get('display', 'noto')
    K.HEADER = template.get('header', {})
    K.LEAD = template.get('lead', {'en': 1.16, 'ar': 1.33})
    nums = C.load(app_root)

    # The same gates the phone set passes: a frame count either store would
    # refuse, a capture that is not a shippable screen, or a price with no
    # provenance stops the tablet set too.
    for lang in SHOT:
        frames = _frames_for(config, lang)
        G.store_limits(frames)
        G.captures_are_showable(app_root, [f['capture'] for f in frames])
        G.prices_are_traceable(app_root, frames)

    shots = {}
    for lang, loc in SHOT.items():
        for frame in _frames_for(config, lang):
            if frame.get('kind') == 'zoom':
                raise SystemExit(
                    'frame %r is a zoom frame: its boxes are measured against '
                    'the phone capture, so it cannot be cropped from a tablet '
                    'render. Give it a plain capture for the tablet set.'
                    % frame.get('capture'))
            path = CAPTURES.format(root=app_root, capture=frame['capture'])
            if not os.path.exists(path):
                raise SystemExit(
                    'missing tablet capture %s: run flutter test '
                    '--update-goldens test/capture_test.dart' % path)
            shots[(lang, frame['capture'])] = Image.open(path).convert('RGB')

    if dry_run:
        print('tablet set: palette from the app, all gates passed, '
              f'{ {lang: len(_frames_for(config, lang)) for lang in SHOT} } frames')
        return

    for lang, loc in SHOT.items():
        for i, frame in enumerate(_frames_for(config, lang), start=1):
            frame = dict(frame)
            frame['pill'] = C.fill(frame['pill'], nums)
            frame['sub'] = C.fill(frame['sub'], nums)
            frame['lines'] = [[(C.fill(t, nums), a) for t, a in line]
                              for line in frame['lines']]
            img = K.compose(shots[(lang, frame['capture'])], TABLET[0],
                            TABLET[1], palette, frame['pill'], frame['lines'],
                            frame['sub'], lang, bleed=0.72)
            path = (f'{app_root}/fastlane/screenshots/{loc}/ipad13/{i:02d}.png')
            os.makedirs(os.path.dirname(path), exist_ok=True)
            img.convert('RGB').save(path, 'PNG', compress_level=3)
            print(f'{path}  {img.width}x{img.height}')


if __name__ == '__main__':
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from sheet_config import CONFIG
    run(ROOT, CONFIG)
