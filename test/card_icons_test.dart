import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:visualschedule/main.dart';

/// Regression guard: a card whose icon name has no arm in cardIcon() falls
/// through to the default, so the library picker draws one generic glyph for
/// it instead of its picture.
///
/// 112 of the 192 icon names the card library uses had no arm, so most cards
/// showed the same check circle in the picker, and nothing failed.
void main() {
  test('every icon name the card library uses has its own picture', () {
    final library =
        jsonDecode(File('assets/cards.json').readAsStringSync()) as Map<String, dynamic>;
    final cards = (library['cards'] as List).cast<Map<String, dynamic>>();
    final names = cards.map((card) => card['icon'] as String).toSet();

    expect(names, isNotEmpty, reason: 'the card library names no icons at all');

    // A name nothing can be called: whatever cardIcon() returns for it is the
    // default arm, so a real name that returns the same thing has no arm.
    const unmapped = '__no_card_is_named_this__';
    final fallback = cardIcon(unmapped);

    for (final name in names) {
      expect(cardIcon(name), isNot(fallback),
          reason: "card icon '$name' has no arm in cardIcon()");
    }
  });
}
