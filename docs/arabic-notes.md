# Arabic notes

This app carries its Arabic in two data files, not in a string table:

- `assets/cards.json` - 652 card strings (the picture cards a child points at)
- `l10n_content.json` - 84 routine titles and 2 source lines

This file records what was read and what was not, so the next person does not redo it.

## Changed

- The card for "Take vitamins" read `آخذ الفيتاماءن`. That is not a word: the
  letters are right up to the end and then a hamza lands in the middle of the
  plural ending. It is now `آخذ الفيتامينات`. The correct form appeared zero
  times in the file before this, so nothing else was carrying the right spelling
  for a reader to compare against.

## Checked, not changed

- Every Arabic string in both files was scanned for Latin letters inside Arabic
  text (a card that says `Vitamins` in an Arabic sentence) and for the kind of
  corruption above. No others.
- The 84 routine titles were read against their English. They hold up. One adds
  rather than drifts: "Getting dressed" is `ألبس لوحدي`, "I dress by myself".
  In an app a child uses, that addition is the product working, so it stays.

## Not read

The 652 card strings were scanned mechanically, not read one by one. A card that
is grammatical, correctly spelled, and says the wrong thing would survive that
scan. Treat the absence of further findings here as an absence of reading, not
as a clean bill.

## For whoever changes these files next

`cards.json` is data the app ships, so a wrong word here reaches children
without a test failing. Read the card you are changing, not just the key.

## How much was looked at

738 pairs were extracted into the review set, out of 1145 Arabic strings
in this repo - about 64%. The 84 routine titles were read against their
English. The 652 card strings were scanned mechanically for garbled words and
for Latin letters inside Arabic, not read one by one, so a card that is spelled
correctly and says the wrong thing would survive this pass.
