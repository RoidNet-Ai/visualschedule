import 'package:flutter/foundation.dart';

/// The AdMob identifiers for this app's own AdMob records (Android + iOS),
/// verified live against the AdMob account on 2026-12-18: both app records
/// carry this app's package/bundle (com.roidnet.visualschedule) and the ten
/// units below belong to those records.
///
/// They are committed here rather than passed in at build time. The fleet's
/// silent failure was a build that fell back to Google's test publisher: it
/// looked wired, served nothing and earned nothing. There is no fallback here.
/// [isConfigured] is the one thing the rest of the app reads, and an id that is
/// missing, malformed or Google's test publisher turns ads off.
///
/// The user is an adult (18+ parent or caregiver), so requests are the
/// normal adult ones the other apps use (see AdsInit).
class AdConfig {
  AdConfig._();

  /// Google's test publisher. Nothing in this app may point at it.
  static const String testPublisher = 'ca-app-pub-3940256099942544';

  /// This app's own AdMob app ids (Android / iOS records).
  static const String androidAppId = 'ca-app-pub-1953373847953177~5500501315';
  static const String iosAppId = 'ca-app-pub-1953373847953177~2320959152';

  /// All five formats are wired (banner, native, interstitial, app-open,
  /// rewarded) to this app's own units on both platforms.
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

  /// Personalised on Android like the other apps; non-personalised on
  /// iOS, where no tracking permission is asked for, so the app needs no
  /// ATT prompt and no tracking declaration. AdsInit sets the live value.
  static bool nonPersonalized = true;

  /// Capture builds only: the store set is photographed on a device, and a
  /// live ad is not part of the app a buyer is looking at. The screenshot job
  /// passes --dart-define=CAPTURE_MODE=true; every other build leaves ads on.
  static const bool captureMode =
      bool.fromEnvironment('CAPTURE_MODE') && !kReleaseMode;

  static bool get isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static String get appId => isIos ? iosAppId : androidAppId;

  /// Proof builds (ADMOB_PROOF=true) serve Google's public test units so the
  /// Ads serve check can prove the ad path end to end: SDK ready, request made,
  /// creative drawn. A release build cannot take this path - both values are
  /// compile-time constants - so this is not an unused branch, it is compiled out.
  static const bool proofMode =
      bool.fromEnvironment('ADMOB_PROOF') && !kReleaseMode;

  static const String _proofBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _proofBannerIos =
      'ca-app-pub-3940256099942544/2934735716';

  static String get bannerUnitId => proofMode
      ? (isIos ? _proofBannerIos : _proofBannerAndroid)
      : (isIos ? iosBannerUnitId : androidBannerUnitId);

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
      _shape.hasMatch(id) && (proofMode || !id.startsWith(testPublisher));
}
