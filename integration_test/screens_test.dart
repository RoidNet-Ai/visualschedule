import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:visualschedule/ads/ad_config.dart';
import 'package:visualschedule/main.dart' as app;
import 'package:visualschedule/ui_shared.dart';

import 'wait.dart';

/// The on-device walk: boots the real app, drives the screens a parent actually
/// taps, and photographs each one.
///
/// A golden harness renders widgets; it never proves the app starts on a phone.
/// This does: it runs `main()`, waits for the first screen the app itself shows,
/// and then walks the navigation the app really has, so a first-launch crash or
/// a tab that cannot be reached fails here rather than in a store review.
///
/// Ads are pinned off the same way the capture harness pins them, so the frames
/// are the same picture whether or not this app has an AdMob record, and no ad
/// timer can keep a frame from settling.
///
/// Run by the Android QA workflow through tools/walk_emulator.sh:
///   flutter drive --driver=test_driver/integration_test.dart \
///     --target=integration_test/screens_test.dart -d emulator-5554
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('boots and walks every screen in both languages', (tester) async {
    AdConfig.forceAdsOff = true;

    // 1. The real app, the real entry point, the real providers.
    await app.main();
    await until(tester, find.byType(TextField));
    await binding.convertFlutterSurfaceToImage();
    await shot(binding, tester, 'onboarding');

    // 2. Into the app the way a parent who wants to look first gets in. The
    //    onboarding screen has one text button and one filled button, so the
    //    skip path is found by widget, not by copy that may be reworded.
    await tester.tap(find.byType(TextButton));
    await until(tester, find.byType(NavigationBar));
    await pumpFrames(tester);

    // 3. Both languages, whatever the device happened to start in.
    await setLanguage(tester, 'en');
    await walk(tester, binding, 'en');
    await setLanguage(tester, 'ar');
    await walk(tester, binding, 'ar');
  });
}

/// Walks the four destinations the bar carries and the settings tab behind the
/// app bar, photographing each.
Future<void> walk(
  WidgetTester tester,
  IntegrationTestWidgetsFlutterBinding binding,
  String locale,
) async {
  await destination(tester, binding, Icons.today_outlined, 0, '$locale-today');
  await destination(
    tester,
    binding,
    Icons.list_alt_outlined,
    1,
    '$locale-routines',
  );
  await destination(tester, binding, Icons.swap_horiz, 2, '$locale-first-then');
  await destination(
    tester,
    binding,
    Icons.grid_view_outlined,
    3,
    '$locale-cards',
  );

  // Settings has no destination of its own: it opens from the app bar.
  await tester.tap(
    find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(Icons.settings_outlined),
    ),
  );
  await pumpFrames(tester);
  await shot(binding, tester, '$locale-settings');
}

/// Taps one destination and holds the app to having actually selected it: the
/// bar keeps every tab alive in an IndexedStack, so "the tab is in the tree"
/// proves nothing, and the selected index is what the screen shows.
Future<void> destination(
  WidgetTester tester,
  IntegrationTestWidgetsFlutterBinding binding,
  IconData icon,
  int index,
  String name,
) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.byIcon(icon)),
  );
  await pumpFrames(tester);
  final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
  expect(
    bar.selectedIndex,
    index,
    reason: 'tapping $icon should select destination $index',
  );
  await shot(binding, tester, name);
}

/// Puts the app in [want], through the app's own language switch, and leaves it
/// on the first tab. Reading the provider first is what makes the walk cover
/// both languages from any device locale instead of assuming English.
Future<void> setLanguage(WidgetTester tester, String want) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(NavigationBar)),
    listen: false,
  );
  if (container.read(languageProvider) == want) return;

  await tester.tap(
    find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(Icons.settings_outlined),
    ),
  );
  await pumpFrames(tester);
  await tester.tap(find.byIcon(Icons.translate).first);
  await pumpFrames(tester);
  expect(container.read(languageProvider), want);

  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byIcon(Icons.today_outlined),
    ),
  );
  await pumpFrames(tester);
}

/// Pumps a fixed number of frames instead of pumpAndSettle: a settling helper
/// that waits for "no frame pending" hangs on any repeating animation, and on a
/// device it also waits on real network work that has nothing to do with the
/// screen being ready.
Future<void> pumpFrames(
  WidgetTester tester, {
  int frames = 30,
  Duration step = const Duration(milliseconds: 60),
}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(step);
  }
}

/// Lets the last layout land, then hands the frame to the driver, which writes
/// it to screenshots/ for the workflow to upload.
Future<void> shot(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  String name,
) async {
  await pumpFrames(tester, frames: 6);
  await binding.takeScreenshot(name);
}
