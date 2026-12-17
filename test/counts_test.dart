import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Writes store/counts.json from the app's own content.
///
/// Every number a store frame prints is read from this file, so a frame cannot
/// say 23 routines while the app ships 82. Run it before store/make_art.py:
///   flutter test test/counts_test.dart
void main() {
  test('counts.json matches the content the app ships', () {
    final routines = jsonDecode(File('assets/routines.json').readAsStringSync())
        as Map<String, dynamic>;
    final cards = jsonDecode(File('assets/cards.json').readAsStringSync())
        as Map<String, dynamic>;

    final r = (routines['routines'] as List).length;
    final c = (cards['cards'] as List).length;
    final g = (cards['categories'] as List).length;

    expect(r, greaterThan(0));
    expect(c, greaterThan(0));
    expect(g, greaterThan(0));

    File('store/counts.json').writeAsStringSync(
        '${const JsonEncoder.withIndent(' ').convert({'r': r, 'c': c, 'g': g})}\n');
  });
}
