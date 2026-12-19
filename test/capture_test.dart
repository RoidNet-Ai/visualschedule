import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visualschedule/l10n/app_localizations.dart';
import 'package:visualschedule/ads/ad_config.dart';
import 'package:visualschedule/main.dart';
import 'package:visualschedule/pro.dart';
import 'package:visualschedule/schedule.dart';
import 'package:visualschedule/ui_shared.dart';

/// Renders the app's own screens through its real widget tree and writes them
/// as PNGs. The store art places these files inside its frames, so a frame can
/// never show a picture of the app that the app does not actually draw.
///
/// Run with: flutter test --update-goldens test/capture_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Ads off for the golden run, pinned here rather than inherited from
    // whether an AdMob id happens to exist: the store frames must be the same
    // picture whether or not the app has a record.
    AdConfig.forceAdsOff = true;
    // Stepping through a routine writes today's board to preferences; in the
    // test there is no platform behind them, so the store is in memory.
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    await _loadFont('NotoLatin', ['NotoSans-Regular.ttf', 'NotoSans-Bold.ttf']);
    await _loadFont('Almarai', [
      'Almarai-Regular.ttf',
      'Almarai-Bold.ttf',
      'Almarai-ExtraBold.ttf',
    ]);
    await _loadFont('MaterialIcons', ['MaterialIcons-Regular.otf']);
  });

  // Two devices, because the two stores ask for both and a tablet is not a
  // big phone: the same widget tree is rendered at a tablet size, where the
  // page widens and the grids take more columns, and those renders are the
  // tablet store set. The phone set keeps its own golden folder.
  const devices = [
    (label: 'phone', size: Size(1320, 3000), ratio: 3.0, dir: 'goldens'),
    (label: 'tablet', size: Size(2064, 2752), ratio: 2.0, dir: 'goldens-ipad'),
  ];
  for (final device in devices) {
  for (final locale in ['en', 'ar']) {
    testWidgets('captures the app screens in $locale on the ${device.label}',
        (tester) async {
      tester.view.physicalSize = device.size;
      tester.view.devicePixelRatio = device.ratio;
      addTearDown(tester.view.reset);

      final library = await Library.load(_FileBundle());
      final seed = BoardState(
        childName: 'Adam',
        onboarded: true,
        routineId: library.routines.first.id,
        done: {
          0: {for (final step in library.routines.first.steps.take(3)) step},
        },
        favourites: {library.cards.first.id},
        boards: library.firstThen.take(6).toList(),
        streak: 5,
        lastDay: 0,
      );

      // The same board with the whole routine ticked, for the frame that shows
      // the payoff rather than the start.
      final seedDone = BoardState(
        childName: 'Adam',
        onboarded: true,
        routineId: library.routines.first.id,
        done: {
          // Today, not day zero: done is keyed by day number.
          dayNumber(DateTime.now()):
              {for (final step in library.routines.first.steps) step},
        },
        favourites: {library.cards.first.id},
        boards: library.firstThen.take(6).toList(),
        streak: 5,
        lastDay: dayNumber(DateTime.now()),
      );

      final shots = <(String, Widget)>[
        ('today', const Shell(tab: 0)),
        ('alldone', const Shell(tab: 0)),
        ('routines', const Shell(tab: 1)),
        ('firstthen', const Shell(tab: 2)),
        ('cards', const Shell(tab: 3)),
        ('settings', const Shell(tab: 4)),
        ('detail', RoutinePage(id: library.routines.first.id)),
        // Frame 5 sells bedtime, so the player it shows is a bedtime routine
        // that opens on a bedtime step (turning the light off), not whatever
        // routine happens to come first in the library.
        // Frame 5 sells bedtime, so the player it shows is the bedtime routine,
        // and it must be a free one: a locked routine renders the unlock
        // screen, and a frame may not show a paywall it is not selling. The
        // bedtime routine is second in the library, inside the free 30.
        ('play', RoutinePlayer(id: 'bedtime')),
        ('play2', RoutinePlayer(id: 'r25')),
        // A third player screen: the frames may not show Settings or the terms
        // page (the developer name lives there), so the privacy frame shows a
        // real routine instead.
        ('play3', RoutinePlayer(id: 'r29')),
        // A card search with results: a real screen state that carries no
        // price, so a frame can show the library without baking in a number
        // that is only right in one store and stale the next time a plan
        // changes.
        ('search', const Shell(tab: 3)),
        // The same screen with no query, so the filtered list can be compared
        // against the browse list instead of being taken on trust.
        ('searchclear', const Shell(tab: 3)),
        ('welcome', const Onboarding()),
        ('terms', const PolicyPage(terms: true)),
        ('pro', const _ProShot()),
      ];

      for (final (name, screen) in shots) {
        await tester.pumpWidget(
          ProviderScope(
            // A fresh container per shot. Without the key the scope is reused
            // from the previous screen, the new overrides never take effect,
            // and a shot silently renders the previous shot's seeded board.
            key: ValueKey('scope_${name}_$locale'),
            overrides: [
              boardProvider.overrideWith(
                  () => _Seeded(name == 'alldone' ? seedDone : seed)),
              languageProvider.overrideWith(() => _FixedLanguage(locale)),
              libraryProvider.overrideWith((ref) async => library),
              // The pro frame is the one that sells the app, so it must show the
              // plans and prices a buyer sees. With no offers the paywall renders
              // its unavailable branch, which reads as an app that cannot take
              // money. Seeded with the identifiers and prices the store serves.
              proOffersProvider.overrideWith((ref) async => <StoreOffer>[
                StoreOffer(
                  id: 'pro_yearly',
                  price: r'$19.99',
                  benefits: const [],
                  openPurchase: () async {},
                ),
                StoreOffer(
                  id: 'pro_lifetime',
                  price: r'$49.99',
                  benefits: const [],
                  openPurchase: () async {},
                ),
              ]),
              // The app overrides this with the real library, so the capture
              // must too or the paywall shows its no-count fallback.
              proLibraryCountsProvider.overrideWith(
                (ref) => (
                  routines: library.routines.length,
                  cards: library.cards.length,
                  firstThen: library.firstThen.length,
                ),
              ),
            ],
            // A fresh key per shot, so each screen builds its own State
            // instead of the previous shot's Shell being reused.
            child: _Frame(
              key: ValueKey('${name}_$locale'),
              locale: locale,
              child: screen,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        // One frame may show the rewarded-unlock card; the rest scroll past
        // it so the content leads rather than the offer. The scroll is
        // measured from the card itself, not a pixel count, because the two
        // languages wrap differently and a fixed drag left half a card
        // showing under the header in one language and a whole one in the
        // other.
        if (name == 'firstthen' || name == 'cards' || name == 'routines') {
          await _scrollPastPromo(tester);
        }

        if (name == 'search') {
          await tester.enterText(
              find.byType(TextField).first, locale == 'en' ? 'teeth' : 'أسنان');
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
        }
        // The bedtime routine opens on tidying the toys, which does not read
        // as bedtime in a picture; step three is pyjamas.
        if (name == 'play') {
          for (var i = 0; i < 2; i++) {
            await tester.tap(find.byType(FilledButton).last);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 200));
          }
        }
        if (name == 'pro') {
          await tester.tap(find.text('Pro'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
        }
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('${device.dir}/${name}_$locale.png'),
        );
      }

      // Tear the tree down and let the ads SDK's init timeout expire, so no
      // timer outlives the test.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 30));
    });
  }
  }
}

/// Scrolls the list until the rewarded-unlock card is just above the viewport,
/// so the frame opens on a whole element whatever the language does to the
/// layout. Measured from the card, not guessed: a fixed drag left half a card
/// showing under the header in one language and a whole one in the other.
Future<void> _scrollPastPromo(WidgetTester tester) async {
  final promo = find.byType(RewardedEntry);
  if (promo.evaluate().isEmpty) return;
  final list = find.byType(Scrollable).first;
  final gap = tester.getBottomLeft(promo).dy - tester.getTopLeft(list).dy;
  if (gap <= 0) return;
  await tester.drag(list, Offset(0, -(gap + 8)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

class _ProShot extends ConsumerWidget {
  const _ProShot();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: Center(
      child: Builder(
        builder: (inner) => FilledButton(
          onPressed: () => openProOffer(inner, ref),
          child: const Text('Pro'),
        ),
      ),
    ),
  );
}

class _Seeded extends BoardNotifier {
  _Seeded(this.seed);
  final BoardState seed;
  @override
  BoardState build() => seed;
}

class _FixedLanguage extends AppLanguage {
  _FixedLanguage(this.code);
  final String code;
  @override
  String build() => code;
}

class _Frame extends StatelessWidget {
  const _Frame({super.key, required this.locale, required this.child});
  final String locale;
  final Widget child;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: Locale(locale),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildTheme(Brightness.light, arabic: locale == 'ar'),
    home: child,
  );
}

/// Reads the app's own asset JSON from the package directory. `rootBundle`
/// never answers inside `flutter test`, and the data is the same file.
class _FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());

  // Overridden because the inherited loadString hands large assets to an
  // isolate, and an isolate's result never arrives inside the fake-async
  // zone a widget test runs in.
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();
}

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    final path = 'assets/fonts/$file';
    if (!File(path).existsSync()) continue;
    loader.addFont(
      Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
    );
  }
  await loader.load();
}
