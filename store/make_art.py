#!/usr/bin/env python3
"""Store art for Visual Schedule.

The screens in the frames are the app's own: test/capture_test.dart pumps the
real pages at a phone viewport and writes test/goldens/*.png. This script only
composes them on the approved template: brand gradient, two soft glows, the
uppercase keyword pill, an ExtraBold headline with one accent word, a bold
subline, and the app's own screen bleeding off the bottom edge.

Every count in a frame comes from store/counts.json, written by
test/counts_test.dart from the app's own content, so a number cannot drift from
the app. EN + AR, iPhone, iPad and Play sets. Nothing is uploaded.
"""
from __future__ import annotations

import json
import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import artkit as K  # noqa: E402
import palette as P  # noqa: E402
import palette as P  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
COUNTS = json.load(open(f"{ROOT}/store/counts.json", encoding="utf-8"))


def fill(text):
    return text.format(**COUNTS) if isinstance(text, str) else text


# Every colour below is a constant in lib/app_config.dart: the app's own surface,
# its teal for the pill, its coral for the accent word, its ink. Nothing typed
# here, so this sheet cannot wear another app's palette.
STORE = P.store_palette(('surfaceLight', 'containerHighLight',
                         'primaryLight', 'artCoralLight', 'onSurfaceLight'))

# (golden, pill, headline lines, subline)
FRAMES = {
    'en': [
        ('today_en', "TODAY'S ROUTINE",
         [[('A day your child can', False)], [('see', True)]],
         'Picture routines for the morning, bedtime and everything between.'),
        ('routines_en', '{r} ROUTINES',
         [[('Ready routines,', False)], [('tonight', True)]],
         'Morning, school, bath, bedtime, outings, doctor.'),
        ('firstthen_en', 'FIRST, THEN',
         [[('Two cards to', False), (' point at', True)]],
         'The hard thing first, the good thing after.'),
        ('cards_en', '{c} CARDS',
         [[('Every step has a', False)], [('picture', True)]],
         '{g} groups, from waking up to saying goodnight.'),
        ('play_en', 'BEDTIME',
         [[('Bedtime without the', False)], [('fight', True)]],
         'The same steps, in the same order, every night.'),
        ('play2_en', 'NOW AND NEXT',
         [[('One', False), (' step at a time', True)]],
         'Full screen, one card, big enough to point at.'),
        ('settings_en', 'YOUR CHILD',
         [[('Set up', False), (' once', True)]],
         'Name, cards, reminder and language in one place.'),
        ('welcome_en', 'START HERE',
         [[('Ready in a', False), (' minute', True)]],
         'Pick a routine, show it, and the day gets calmer.'),
        ('terms_en', 'PRIVATE',
         [[('Nothing leaves the', False)], [('phone', True)]],
         'No account, no cloud, terms in plain words.'),
        ('pro_en', 'PRO',
         [[('Unlock the whole', False)], [('library', True)]],
         'Every routine, every card, no ads. Lifetime is one payment.'),
    ],
    'ar': [
        ('today_ar', 'جدول اليوم',
         [[('يوم يرى', False), (' طفلك', True)]],
         'جداول مصورة للصباح والنوم وكل ما بينهما.'),
        ('routines_ar', '{r} جدولًا',
         [[('جداول جاهزة', False), (' الليلة', True)]],
         'الصباح والمدرسة والحمام والنوم والخروج والطبيب.'),
        ('firstthen_ar', 'أولًا، ثم',
         [[('بطاقتان', False), (' للإشارة', True)]],
         'الصعب أولًا والمحبب بعده.'),
        ('cards_ar', '{c} بطاقة',
         [[('كل خطوة لها', False), (' صورة', True)]],
         '{g} مجموعة، من الاستيقاظ إلى تصبح على خير.'),
        ('play_ar', 'وقت النوم',
         [[('نوم بلا', False), (' معركة', True)]],
         'الخطوات نفسها بالترتيب نفسه كل ليلة.'),
        ('play2_ar', 'الآن وبعدها',
         [[('خطوة واحدة', False), (' في المرة', True)]],
         'ملء الشاشة، بطاقة واحدة كبيرة تكفي للإشارة.'),
        ('settings_ar', 'طفلك',
         [[('إعداد', False), (' لمرة واحدة', True)]],
         'الاسم والبطاقات والتذكير واللغة في مكان واحد.'),
        ('welcome_ar', 'ابدأ هنا',
         [[('جاهز في', False), (' دقيقة', True)]],
         'اختر جدولًا واعرضه، فيهدأ اليوم.'),
        ('terms_ar', 'خاص',
         [[('لا شيء يخرج من', False), (' الهاتف', True)]],
         'بلا حساب وبلا سحابة، وشروط بكلمات واضحة.'),
        ('pro_ar', 'برو',
         [[('افتح المكتبة', False), (' كلها', True)]],
         'كل الجداول والبطاقات بلا إعلانات. والشراء الدائم دفعة واحدة.'),
    ],
}

SUBS = {
    'en': ('Visual Schedule', 'A day your child can see',
           f"{COUNTS['r']} routines · {COUNTS['c']} cards"),
    'ar': ('جدول مصور', 'يوم يرى طفلك',
           f"{COUNTS['r']} جدولًا · {COUNTS['c']} بطاقة"),
}


def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.convert('RGB').save(path, 'PNG', compress_level=3)
    print(f'{os.path.relpath(path, ROOT)}  {img.width}x{img.height}')


def main():
    for lang in ('en', 'ar'):
        loc = 'en-US' if lang == 'en' else 'ar-SA'
        play = 'en-US' if lang == 'en' else 'ar'
        shots = []
        for name, *_ in FRAMES[lang]:
            path = f'{ROOT}/test/goldens/{name}.png'
            if not os.path.exists(path):
                raise SystemExit(f'missing capture {path}: run flutter test test/capture_test.dart')
            shots.append(Image.open(path).convert('RGB'))

        for i, (shot, (_, pill, lines, sub)) in enumerate(zip(shots, FRAMES[lang]), start=1):
            pill, sub = fill(pill), fill(sub)
            runs = [[(fill(t), a) for t, a in line] for line in lines]
            save(K.compose(shot, 1320, 2868, STORE, pill, runs, sub, lang),
                 f'{ROOT}/fastlane/screenshots/{loc}/designed/{i:02d}.png')
            save(K.compose(shot, 1179, 2556, STORE, pill, runs, sub, lang),
                 f'{ROOT}/fastlane/screenshots/{loc}/designed-1179x2556/{i:02d}.png')
            save(K.compose(shot, 2064, 2752, STORE, pill, runs, sub, lang, bleed=0.72),
                 f'{ROOT}/fastlane/screenshots/{loc}/ipad13/{i:02d}.png')
            if i <= 8:
                save(K.compose(shot, 1080, 1920, STORE, pill, runs, sub, lang, bleed=0.78),
                     f'{ROOT}/fastlane/metadata/android/{play}/images/phoneScreenshots/{i:02d}.png')

        brand, tagline, chips = SUBS[lang]
        save(K.header_img(3840, 1646, STORE, lang, [brand], tagline,
                          [f"{COUNTS['r']} routines", f"{COUNTS['c']} cards", 'Both languages']
                          if lang == 'en' else
                          [f"{COUNTS['r']} جدولًا", f"{COUNTS['c']} بطاقة", 'لغتان'],
                          shots),
             f'{ROOT}/fastlane/screenshots/{loc}/designed/header-3840x1646.png')
        save(K.search_img(3840, 2560, STORE, lang, tagline,
                          f"{COUNTS['r']} routines · {COUNTS['c']} cards · offline"
                          if lang == 'en' else
                          f"{COUNTS['r']} جدولًا · {COUNTS['c']} بطاقة · بلا إنترنت",
                          brand, shots),
             f'{ROOT}/fastlane/screenshots/{loc}/designed/search-3840x2560.png')
        save(K.feature_img(1024, 500, STORE, lang, [brand, 'Visual Schedule' if lang == 'en' else 'جدول مصور'],
                           f"{COUNTS['r']} routines · {COUNTS['c']} cards" if lang == 'en'
                           else f"{COUNTS['r']} جدولًا · {COUNTS['c']} بطاقة", shots[0]),
             f'{ROOT}/fastlane/metadata/android/{play}/images/featureGraphic.png')


def seeded_notice():
    """Say out loud which frames carry values that are not the app's own."""
    path = os.path.join(ROOT, 'store', 'seeded.json')
    if not os.path.exists(path):
        return
    for index, why in sorted(json.load(open(path))['frames'].items()):
        print(f'SEEDED frame {index}: {why["reason"]}')
        print(f'  {why["must_reverify"]}')


if __name__ == '__main__':
    main()
    seeded_notice()
