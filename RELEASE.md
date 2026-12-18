# Release readiness

What a green CI job proves here, and what it does not. The distinction is the
point: a green job means the branches below marked proven actually ran. It does
not mean every branch of every guard has ever executed.

## Proven by a real run

- The android job: `flutter analyze` clean and 84 tests
  passing (run 49236312190). The capture suite now renders a phone set and a
  tablet set, so today's count is higher than that run's.
- The emulator job: the walk ran on a booted device and passed, and the
  frames were captured from it.
- The frame check passing on a genuine capture (run 49236312190):
  "app frames checked: 11, every one at or over 40960 bytes", and
  "whole-display frames checked: 49, 48 differ from the launch frame,
  1 identical to it".
- The Gradle cache saving at the end of a job, and restoring from its key on
  a later run ("Cache restored from key: gradle-Linux-3a5880db...", run
  49236312190).
- The icon-name guard, the font-source guard and the glyph-coverage guard all
  run as part of the suite, not only locally. The glyph-coverage guard is
  `test/glyph_coverage_test.dart`: it parses the `cmap` of every font the theme
  draws with and fails on any character in a shipped string, card title,
  routine name, store line or code literal that no font carries.
- The English face: NotoLatin is named as the family rather than left to the
  device, so a capture cannot stand in a system face.

## Only covered by a unit test, never run for real

- The walk's retry after a refused artifact mirror (a 429 from
  repo.maven.apache.org). The walk has passed on its first attempt in every
  dispatched run, so the retry has only ever executed against a stub, in
  test/walk_retry_test.dart.
- The walk's other branch: it ran and failed its own tests, so it is not
  retried.
- The frame check's four failure branches: a flat frame under the size floor,
  frames stuck on the splash screen, no app frames at all, and a single
  whole-display frame.
- The frame-check step's `if: always()` path, that is, what it does when the
  walk itself failed and left partial frames.
- The failure branches of the font-source guard, the icon-name guard and the
  glyph-coverage guard. All three were watched failing locally, and the glyph
  one names the file and the code point: planting U+2190 (the arrow that used to
  join the two cards of a saved first-then pair) in `lib/main.dart` made it fail
  with `lib/main.dart: U+2190`, and removing it made it pass. None has failed on
  a runner yet.

## Not proven by anything visual

- The English icon name. No frame we capture shows the launcher, so the name
  under the icon rests on the Android and iOS resource files and on
  test/app_name_test.dart holding them to the same words, not on a screenshot.
