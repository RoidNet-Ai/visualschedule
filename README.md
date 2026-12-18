# Visual Schedule for Kids

Picture routines for children: mornings, bedtime, school, outings and visits.
Flutter, offline, English and Arabic, no account.

- 652 picture cards in 14 groups (`assets/cards.json`)
- 85 ready routines with ordered steps (`assets/routines.json`)
- 133 first-then pairs, plus saved boards
- Today board with now/next, ticking, streak and reset
- Free tier: 35% of every section - 30 of 85 routines, 228 of 652 cards (35% in each of the 14 groups), 47 of 133 first-then pairs, today's board.
  Pro: everything. Rewarded ad opens everything for 24 hours.

## Layout

- `lib/schedule.dart` - models, board rules, saved state (pure, tested)
- `lib/main.dart` - screens (today, routines, first-then, cards, settings)
- `lib/pro.dart` - paywall, offers, rewarded unlocks
- `lib/ads/` - AdMob wiring
- `docs/`, `store/`, `fastlane/` - study, listing copy and store art

## Checks

```
flutter analyze
flutter test
python3 tools/rules_guard.py
python3 tools/l10n_content_gate.py
```

## State

Source and store metadata only. Nothing uploaded, nothing submitted, no CI run.
AdMob ids are not created yet, so ads stay off until that record exists.

`test/glyph_coverage_test.dart` is part of `flutter test`: it reads the `cmap`
table of every font the theme draws with and fails on any character in a shipped
string, card title, routine name, store line or code literal that no font can
draw, so a missing glyph cannot ship as an empty box.

`store/make_art.py` draws every size through the shared store-sheet kit;
`store/make_tablet_art.py` then redraws the iPad set from this app's tablet
renders (`test/goldens-ipad`, written by `test/capture_test.dart`), because a
tablet shopper should see the tablet layout.
