import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visualschedule/ads/ads_init.dart';
import 'package:visualschedule/iap_config.dart';
import 'package:visualschedule/schedule.dart';

class _FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();
}

/// Muhammad, 2026-12-18: the free tier is 35% of every section. He tested
/// 1.0.0+3 on his phone and found almost nothing free (4 routines, 60 cards,
/// 1 first-then board) and no ads at all. These tests hold both fixes.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Library library;

  setUpAll(() async {
    library = await Library.load(_FileBundle());
  });

  group('free tier is 35% of every section', () {
    test('routines: 30 of 85 free, 55 locked', () {
      expect(library.routines.length, 85);
      expect(library.freeRoutines, 30);
      expect(IAPConfig.freeRoutines, 30);
      expect(library.routines.where(library.routineIsFree).length, 30);
      expect(library.routineIsFree(library.routines[29]), isTrue);
      expect(library.routineIsFree(library.routines[30]), isFalse);
    });

    test('cards: 35% inside each of the 14 groups, 228 of 652 free', () {
      expect(library.cards.length, 652);
      expect(library.freeCards, 228);
      expect(IAPConfig.freeCards, 228);
      expect(library.freeCardsByCategory, {
        'morning': 17,
        'hygiene': 19,
        'dressing': 20,
        'meals': 20,
        'school': 17,
        'homework': 14,
        'play': 16,
        'tidy': 15,
        'bedtime': 14,
        'outings': 19,
        'health': 14,
        'feelings': 13,
        'special': 19,
        'family': 11,
      });
      expect(library.cards.where(library.cardIsFree).length, 228);
      // No group is all-locked or all-free.
      for (final cat in library.freeCardsByCategory.keys) {
        final group = library.inCategory(cat);
        final free = group.where(library.cardIsFree).length;
        expect(free, greaterThan(0), reason: cat);
        expect(free, lessThan(group.length), reason: cat);
        expect(
          free,
          Library.freeCount(group.length),
          reason: '$cat free slice is 35% of its own group',
        );
      }
    });

    test('first-then pairs: 47 of 133 free, 86 locked', () {
      expect(library.firstThen.length, 133);
      expect(library.freeFirstThen, 47);
      expect(IAPConfig.freeFirstThen, 47);
      expect(library.firstThen.where(library.firstThenIsFree).length, 47);
      expect(library.firstThenIsFree(library.firstThen[46]), isTrue);
      expect(library.firstThenIsFree(library.firstThen[47]), isFalse);
    });

    test('no old free counts survive in user-facing text', () {
      const stale = [
        '4 ready routines',
        '60 picture cards',
        '4 routines, 60 cards',
        '1 first-then board',
        '4 روتينات جاهزة',
        '60 بطاقة مصورة',
        '4 جداول و60 بطاقة',
        'لوحة أولاً ثم واحدة',
      ];
      for (final root in ['lib', 'fastlane/metadata', 'docs/store', 'store']) {
        for (final entity in Directory(root).listSync(recursive: true)) {
          if (entity is! File) continue;
          if (!RegExp(r'\.(dart|arb|txt|md)$').hasMatch(entity.path)) {
            continue;
          }
          final text = entity.readAsStringSync();
          for (final phrase in stale) {
            expect(
              text.contains(phrase),
              isFalse,
              reason: '${entity.path} still says "$phrase"',
            );
          }
        }
      }
    });

    test('every entry point gates locked content', () {
      final main = File('lib/main.dart').readAsStringSync();
      // List, today board, routine page and player all check the free slice.
      expect('routineIsFree'.allMatches(main).length, greaterThanOrEqualTo(4));
      expect('cardIsFree'.allMatches(main).length, greaterThanOrEqualTo(3));
      expect(main, contains('firstThenIsFree'));
      // Rewarded entry is on the main tabs, before the free content ends.
      expect(
        'RewardedEntry()'.allMatches(main).length,
        greaterThanOrEqualTo(4),
      );
    });
  });

  group('ads on a real device before the UMP form exists', () {
    test('missing UMP form still initialises non-personalised ads', () async {
      var initialised = false;
      final state = await AdsInit.start(
        configured: true,
        askConsent: () async => throw StateError(
          'consent 3: no form(s) configured for the input app ID',
        ),
        // The real-device answer that used to kill every ad.
        canRequestAds: () async => false,
        initialize: () async => initialised = true,
      );
      expect(state, AdsState.ready);
      expect(initialised, isTrue);
      expect(AdsInit.consentFormMissing, isTrue);
      expect(AdsInit.adsReady.value, isTrue);
    });

    test('a shown form refused by the user is still respected', () async {
      var initialised = false;
      final state = await AdsInit.start(
        configured: true,
        askConsent: () async => false,
        canRequestAds: () async => false,
        initialize: () async => initialised = true,
      );
      expect(state, AdsState.consentDenied);
      expect(initialised, isFalse);
    });

    test('adult audience request configuration, no child treatment', () {
      final source = File('lib/ads/ads_init.dart').readAsStringSync();
      expect(source, contains('MaxAdContentRating.pg'));
      expect(source, isNot(contains('AgeRestrictedTreatment.child')));
      expect(source, isNot(contains('tagForUnderAgeOfConsent: true')));
      expect(source, contains('ConsentRequestParameters()'));
      final main = File('lib/main.dart').readAsStringSync();
      expect(main, isNot(contains('showParentGate')));
    });

    test('app-open and interstitial are wired, not only preloaded', () {
      final main = File('lib/main.dart').readAsStringSync();
      expect(main, contains('didChangeAppLifecycleState'));
      expect(main, contains('FullScreenAds.onPaused()'));
      expect(main, contains('FullScreenAds.onResumed('));
      expect(main, contains('FullScreenAds.maybeShowInterstitial()'));
      final pro = File('lib/pro.dart').readAsStringSync();
      // Rewarded button on the paywall renders (zone defaults to library).
      expect(pro, contains('zoneId = ProZones.library'));
    });
  });
}
