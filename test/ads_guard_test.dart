import 'package:flutter_test/flutter_test.dart';
import 'package:visualschedule/ads/ads_init.dart';
import 'package:visualschedule/ads/fullscreen_ads.dart';

/// Navigation must never wait on an ad.
///
/// This helper is shared code: the same file runs in several apps. The
/// finish-day button in one of them awaited the interstitial before popping,
/// and with no ad SDK key the app sat on the celebration screen doing nothing,
/// because an unconfigured ads stack waited out a timeout for something that
/// could never arrive. These hold the class of that bug shut, whatever calls it.
void main() {
  test('whenReady answers at once before anything has started', () async {
    expect(AdsInit.state, AdsState.unconfigured);
    final clock = Stopwatch()..start();
    final ready = await AdsInit.whenReady(timeout: const Duration(seconds: 5));
    clock.stop();
    expect(ready, isFalse);
    expect(
      clock.elapsedMilliseconds,
      lessThan(200),
      reason: 'unconfigured ads are terminal, so this must not wait: took '
          '${clock.elapsedMilliseconds}ms',
    );
  });

  test('the interstitial call returns at once when it cannot show', () async {
    final clock = Stopwatch()..start();
    await FullScreenAds.maybeShowInterstitial();
    clock.stop();
    expect(
      clock.elapsedMilliseconds,
      lessThan(200),
      reason: 'a call that cannot show an ad must not hold the caller: took '
          '${clock.elapsedMilliseconds}ms',
    );
  });
}
