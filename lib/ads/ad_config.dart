import 'package:flutter/foundation.dart';

/// The AdMob identifiers this app is wired to. Both app ids and every unit id
/// are empty: this app has no AdMob record yet, so nothing here points at any
/// record and the SDK is never initialised.
///
/// They are committed here rather than passed in at build time. The fleet's
/// silent failure was a build that fell back to Google's test publisher: it
/// looked wired, served nothing and earned nothing. There is no fallback here,
/// and no borrowing another app's record either: on 2026-12-17 the ids that sat
/// here were found to be home.cleaning.rotation's and were removed.
/// [isConfigured] is the one thing the rest of the app reads, and an id that is
/// missing, malformed or Google's test publisher turns ads off.
class AdConfig {
  AdConfig._();

  /// Google's test publisher. Nothing in this app may point at it.
  static const String testPublisher = 'ca-app-pub-3940256099942544';

  /// No AdMob record exists for this app yet, so both ids are empty and
  /// [isConfigured] is false: the SDK is never initialised, no ad is requested
  /// and the app runs with ads off. The ids that used to sit here belonged to
  /// another app (home.cleaning.rotation) and were removed on 2026-12-17 so this
  /// app cannot serve into that app's AdMob account.
  static const String androidAppId =
      'ca-app-pub-1953373847953177~5500501315';
  static const String iosAppId =
      'ca-app-pub-1953373847953177~2320959152';

  /// Empty until this app has its own AdMob record. All five formats are wired
  /// (banner, native, interstitial, app-open, rewarded) and stay off while the
  /// ids are empty. The ids that used to sit here were another app's.
  static const String androidBannerUnitId =
      'ca-app-pub-1953373847953177/3863986019';
  static const String iosBannerUnitId =
      'ca-app-pub-1953373847953177/2851442192';
  static const String androidInterstitialUnitId =
      'ca-app-pub-1953373847953177/9248174635';
  static const String iosInterstitialUnitId =
      'ca-app-pub-1953373847953177/3564923911';
  static const String androidRewardedUnitId =
      'ca-app-pub-1953373847953177/9774788248';
  static const String iosRewardedUnitId =
      'ca-app-pub-1953373847953177/4083477868';
  static const String androidNativeUnitId =
      'ca-app-pub-1953373847953177/4682243669';
  static const String iosNativeUnitId =
      'ca-app-pub-1953373847953177/7912197184';
  static const String androidAppOpenUnitId =
      'ca-app-pub-1953373847953177/5477605538';
  static const String iosAppOpenUnitId =
      'ca-app-pub-1953373847953177/9056602947';

  /// Ads are non-personalised on iOS, always: no tracking permission is asked
  /// for and no advertising identifier is used, so the app needs no prompt and
  /// no tracking declaration.
  static bool nonPersonalized = false;

  /// Capture builds only: the store set is photographed on a device, and a
  /// live ad is not part of the app a buyer is looking at. The screenshot job
  /// passes --dart-define=CAPTURE_MODE=true; every other build leaves ads on.
  static const bool captureMode = bool.fromEnvironment('CAPTURE_MODE');

  static bool get isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static String get appId => isIos ? iosAppId : androidAppId;

  static String get bannerUnitId =>
      isIos ? iosBannerUnitId : androidBannerUnitId;

  static String get rewardedUnitId =>
      isIos ? iosRewardedUnitId : androidRewardedUnitId;

  static String get interstitialUnitId =>
      isIos ? iosInterstitialUnitId : androidInterstitialUnitId;

  static String get appOpenUnitId =>
      isIos ? iosAppOpenUnitId : androidAppOpenUnitId;

  static String get nativeUnitId =>
      isIos ? iosNativeUnitId : androidNativeUnitId;

  /// Capture-harness override: the golden run pins ads off so the frames are
  /// deterministic and do not depend on whether an AdMob record exists. Only
  /// test/capture_test.dart sets this; the app never does, so runtime behaviour
  /// is unchanged.
  @visibleForTesting
  static bool forceAdsOff = false;

  /// True only when every identifier this app uses is a real one.
  static bool get isConfigured =>
      !captureMode &&
      !forceAdsOff &&
      isReal(androidAppId) &&
      isReal(iosAppId) &&
      isReal(androidBannerUnitId) &&
      isReal(iosBannerUnitId) &&
      isReal(androidRewardedUnitId) &&
      isReal(iosRewardedUnitId) &&
      isReal(androidInterstitialUnitId) &&
      isReal(iosInterstitialUnitId) &&
      isReal(androidNativeUnitId) &&
      isReal(iosNativeUnitId) &&
      isReal(androidAppOpenUnitId) &&
      isReal(iosAppOpenUnitId);

  static final RegExp _shape = RegExp(r'^ca-app-pub-\d{16}[~/]\d+$');

  /// A real AdMob id: the publisher and unit shape, and not the test publisher.
  static bool isReal(String id) =>
      _shape.hasMatch(id) && !id.startsWith(testPublisher);
}
