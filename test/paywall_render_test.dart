// The offer page's failure mode, pinned: with a store price it shows the plan
// and its price, and with no price from the store it shows the error line
// instead. The second half is the control: it proves this test would have
// caught the dead paywall.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visualschedule/iap_config.dart';
import 'package:visualschedule/l10n/app_localizations.dart';
import 'package:visualschedule/pro.dart';
import 'package:visualschedule/ui_shared.dart';

StoreOffer _offer(String id, String price) => StoreOffer(
  id: id,
  price: price,
  benefits: const [
    StoreBenefit(en: 'All 24 routines, all 363 cards', ar: 'كل الروتينات وكل البطاقات'),
  ],
  openPurchase: () async {},
);

class _Host extends ConsumerWidget {
  const _Host();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: TextButton(
      onPressed: () => openProOffer(context, ref),
      child: const Text('open'),
    ),
  );
}

Future<void> _pump(WidgetTester tester, List<StoreOffer> offers) async {
  tester.view.physicalSize = const Size(1080, 4200);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [proOffersProvider.overrideWith((ref) async => offers)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildTheme(Brightness.light, arabic: false),
        home: const _Host(),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('with a store price the offer page sells, and shows no error', (
    tester,
  ) async {
    await _pump(tester, [
      _offer(IAPConfig.productId, r'$12.99'),
    ]);
    expect(find.textContaining('12.99'), findsOneWidget);
    expect(
      find.textContaining('The purchase did not go through'),
      findsNothing,
    );
  });

  testWidgets('a long price in a wide currency still fits the plan row', (
    tester,
  ) async {
    await _pump(tester, [_offer(IAPConfig.productId, 'SAR 1,234.00')]);
    expect(find.textContaining('1,234.00'), findsOneWidget);
    expect(
      find.textContaining('The purchase did not go through'),
      findsNothing,
    );
  });

  testWidgets('with no price from the store the offer page says so', (
    tester,
  ) async {
    await _pump(tester, const []);
    expect(
      find.textContaining('The purchase did not go through'),
      findsOneWidget,
    );
  });
}
