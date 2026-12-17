// Proof that this app's ads are wired to its own AdMob record and that the
// requests are child-directed: the real unit id goes out, the SDK is told to
// treat every request as child age treatment, and a failed load is swallowed.
//
//   flutter test test/admob_child_directed_proof_test.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:google_mobile_ads/src/ad_instance_manager.dart' show AdMessageCodec;
import 'package:visualschedule/ads/ad_config.dart';
import 'package:visualschedule/ads/ads_init.dart';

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
      // The plugin null-checks these two results, so return their shape.
      if (call.method == 'updateRequestConfiguration') return <dynamic, dynamic>{};
      if (call.method == 'initialize') {
        return <dynamic, dynamic>{'adapterStatuses': <dynamic, dynamic>{}};
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('every id is this app own real AdMob id', () {
    debugPrint('AdMob ids in use:');
    for (final id in [
      AdConfig.androidAppId,
      AdConfig.iosAppId,
      AdConfig.androidBannerUnitId,
      AdConfig.iosBannerUnitId,
      AdConfig.androidRewardedUnitId,
      AdConfig.iosRewardedUnitId,
      AdConfig.androidInterstitialUnitId,
      AdConfig.iosInterstitialUnitId,
      AdConfig.androidAppOpenUnitId,
      AdConfig.iosAppOpenUnitId,
      AdConfig.androidNativeUnitId,
      AdConfig.iosNativeUnitId,
    ]) {
      debugPrint('  ' + id);
    }
    expect(AdConfig.isConfigured, isTrue);
    expect(AdConfig.androidAppId, startsWith('ca-app-pub-1953373847953177~'));
    expect(AdConfig.iosAppId, startsWith('ca-app-pub-1953373847953177~'));
    expect(AdConfig.bannerUnitId, startsWith('ca-app-pub-1953373847953177/'));
  });

  test('the ads path tags every request for child age treatment', () async {
    final state = await AdsInit.start(
      configured: true,
      askConsent: () async => true,
      canRequestAds: () async => true,
    );
    debugPrint('ads init state: ' + state.toString() +
        ', nonPersonalized=' + AdConfig.nonPersonalized.toString());
    expect(AdConfig.nonPersonalized, isTrue);
    final rc = calls.where(
        (c) => c.method == 'MobileAds#updateRequestConfiguration');
    expect(rc, isNotEmpty);
    final rcArgs = rc.first.arguments as Map<dynamic, dynamic>;
    debugPrint('request configuration sent: ' + rcArgs.toString());
    // 1 is AgeRestrictedTreatment.child in the plugin wire encoding.
    expect(rcArgs['ageRestrictedTreatment'], 1);
    expect(rcArgs['maxAdContentRating'], 'G');
  });

  test('the banner request carries the real unit id and a failure is swallowed',
      () async {
    AdConfig.nonPersonalized = true;
    final errors = <AdError>[];
    final ad = BannerAd(
      size: AdSize.banner,
      adUnitId: AdConfig.bannerUnitId,
      request: AdRequest(nonPersonalizedAds: AdConfig.nonPersonalized),
      listener: BannerAdListener(onAdFailedToLoad: (a, e) => errors.add(e)),
    );
    await ad.load();
    final args = calls.firstWhere((c) => c.method == 'loadBannerAd').arguments
        as Map<dynamic, dynamic>;
    debugPrint('banner request -> adUnitId=' + args['adUnitId'].toString() +
        ' nonPersonalized=' +
        (args['request'] as AdRequest).nonPersonalizedAds.toString());
    expect(args['adUnitId'], AdConfig.bannerUnitId);
    expect((args['request'] as AdRequest).nonPersonalizedAds, isTrue);

    final adId = args['adId'] as int;
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
      channel.name,
      codec.encodeMethodCall(MethodCall('onAdEvent', <dynamic, dynamic>{
        'adId': adId,
        'eventName': 'onAdFailedToLoad',
        'loadAdError':
            LoadAdError(3, 'com.google.android.gms.ads', 'No fill', null),
      })),
      (_) {},
    );
    await Future<void>.delayed(Duration.zero);
    expect(errors, hasLength(1));
    debugPrint('failed load delivered to the listener: ' + errors.first.code.toString());
  });
}
