import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visualschedule/schedule.dart';

/// Reads the app's own asset JSON from the package directory; `rootBundle`
/// does not answer inside a widget test.
class _FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Library library;

  setUpAll(() async {
    library = await Library.load(_FileBundle());
  });

  group('content depth', () {
    test('the library is the size the listing promises', () {
      expect(library.routines.length, greaterThanOrEqualTo(24));
      expect(library.cards.length, greaterThanOrEqualTo(363));
      expect(library.firstThen.length, greaterThanOrEqualTo(30));
    });

    test('every picture card is written in both languages', () {
      for (final card in library.cards) {
        expect(card.en.trim(), isNotEmpty, reason: card.id);
        expect(card.ar.trim(), isNotEmpty, reason: card.id);
      }
    });

    test('every routine is written in both languages', () {
      for (final r in library.routines) {
        expect(r.en.trim(), isNotEmpty, reason: r.id);
        expect(r.ar.trim(), isNotEmpty, reason: r.id);
        expect(r.noteEn.trim(), isNotEmpty, reason: r.id);
        expect(r.noteAr.trim(), isNotEmpty, reason: r.id);
      }
    });

    test('every routine step points at a real card', () {
      for (final r in library.routines) {
        for (final step in r.steps) {
          expect(library.card(step), isNotNull, reason: '${r.id} -> $step');
        }
      }
    });

    test('every routine is long enough to be worth playing', () {
      for (final r in library.routines) {
        expect(r.steps.length, greaterThanOrEqualTo(5), reason: r.id);
        expect(r.steps.toSet().length, r.steps.length, reason: r.id);
      }
    });

    test('every first-then pair points at two real cards', () {
      for (final pair in library.firstThen) {
        expect(library.card(pair.first), isNotNull, reason: pair.id);
        expect(library.card(pair.then), isNotNull, reason: pair.id);
        expect(pair.first, isNot(pair.then), reason: pair.id);
      }
    });

    test('no routine is a copy of another', () {
      final seen = <String>{};
      for (final r in library.routines) {
        expect(seen.add(r.steps.join(',')), isTrue, reason: r.id);
      }
    });
  });
}
