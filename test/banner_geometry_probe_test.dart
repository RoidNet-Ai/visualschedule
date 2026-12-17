// Geometry proof: with the ads channel mocked so a 320x50 banner loads, where
// does the AdWidget actually end up in the shell? Prints the rect and the
// strip height, and fails if the ad is not laid out at 320x50 inside a strip
// above the navigation bar.
//
//   flutter test test/banner_geometry_probe_test.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:google_mobile_ads/src/ad_instance_manager.dart' show AdMessageCodec;
import 'package:visualschedule/ads/ad_config.dart';
import 'package:visualschedule/ads/ads_init.dart';
import 'package:visualschedule/ads/banner_ad_bar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final codec = StandardMethodCodec(AdMessageCodec());
  final channel = MethodChannel('plugins.flutter.io/google_mobile_ads', codec);
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
    AdsInit.adsReady.value = true;
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets('a loaded banner occupies a real strip above the nav bar',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2290);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: const Center(child: Text('body')),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BannerAdBar(),
              NavigationBar(
                selectedIndex: 0,
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.today), label: 'a'),
                  NavigationDestination(icon: Icon(Icons.list), label: 'b'),
                  NavigationDestination(icon: Icon(Icons.swap_horiz), label: 'c'),
                  NavigationDestination(icon: Icon(Icons.grid_view), label: 'd'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    final load = calls.firstWhere((c) => c.method == 'loadBannerAd');
    final adId = (load.arguments as Map<dynamic, dynamic>)['adId'] as int;
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
      channel.name,
      codec.encodeMethodCall(MethodCall('onAdEvent', <dynamic, dynamic>{
        'adId': adId,
        'eventName': 'onAdLoaded',
        'responseInfo': null,
      })),
      (_) {},
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    final widgets = find.byType(AdWidget);
    debugPrint('AdWidget present: ${widgets.evaluate().length}');
    expect(widgets, findsOneWidget);

    final rect = tester.getRect(widgets);
    final navRect = tester.getRect(find.byType(NavigationBar));
    final barRect = tester.getRect(find.byType(BannerAdBar));
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    debugPrint('screen=${screen.width}x${screen.height}');
    debugPrint('BannerAdBar rect: $barRect (height ${barRect.height})');
    debugPrint('AdWidget rect:    $rect (${rect.width}x${rect.height})');
    debugPrint('NavigationBar:    $navRect');
    debugPrint('gap between ad bottom and nav top: ${navRect.top - rect.bottom}');
    debugPrint('ad unit id requested: '
        '${(load.arguments as Map<dynamic, dynamic>)['adUnitId']}');

    expect(rect.width, 320);
    expect(rect.height, 50);
    expect(barRect.height, greaterThan(0));
    expect(rect.bottom, lessThanOrEqualTo(navRect.top + 0.5));
  });
}
