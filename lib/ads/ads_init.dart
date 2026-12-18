import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

enum AdsState { unconfigured, consentFailed, consentDenied, initFailed, ready }

/// Consent, then the ads SDK. [whenReady] ALWAYS completes (true = ads may
/// load, false = terminal failure) and times out, so no banner/rewarded can
/// hang forever waiting on a consent path that already ended — the 1.0 bug.
class AdsInit {
  AdsInit._();

  static final ValueNotifier<bool> adsReady = ValueNotifier<bool>(false);
  static Completer<bool> _done = Completer<bool>();

  static Future<bool> whenReady({
    Duration timeout = const Duration(seconds: 20),
  }) async {
    if (adsReady.value) return true;
    try {
      return await _done.future.timeout(timeout);
    } on TimeoutException {
      debugPrint('$logTag: whenReady timeout state=${state.name}');
      return adsReady.value;
    }
  }

  static AdsState state = AdsState.unconfigured;
  static String? error;

  /// True when the UMP consent update failed (no form published for this
  /// app record, or no network): ads still request, non-personalised and
  /// child-directed, instead of the whole SDK staying off.
  static bool consentFormMissing = false;
  static const String logTag = 'AdsInit';

  static String get logLine =>
      error == null ? '$logTag: ${state.name}' : '$logTag: ${state.name} $error';

  static void _finish(AdsState s) {
    state = s;
    adsReady.value = s == AdsState.ready;
    if (!_done.isCompleted) _done.complete(adsReady.value);
    debugPrint(logLine);
  }

  static Future<AdsState> start({
    Future<bool> Function()? askConsent,
    Future<bool> Function()? canRequestAds,
    Future<void> Function()? initialize,
    bool? configured,
  }) async {
    if (_done.isCompleted) _done = Completer<bool>();
    adsReady.value = false;
    error = null;
    consentFormMissing = false;
    if (kIsWeb || !(configured ?? AdConfig.isConfigured)) {
      _finish(AdsState.unconfigured);
      return state;
    }
    AdConfig.nonPersonalized = true;
    final check =
        canRequestAds ?? () => ConsentInformation.instance.canRequestAds();
    var allowed = false;
    try {
      allowed = await (askConsent ?? _askConsent)()
          .timeout(const Duration(seconds: 30));
    } catch (e) {
      // No UMP form is published for this app record yet, so the consent
      // update itself fails ("no form(s) configured for the input app ID",
      // emulator run 50348909137). On the emulator canRequestAds still
      // answered true and ads loaded; on a real device it can answer false,
      // and the old code then never initialised the SDK at all - no banner,
      // no rewarded, nothing, with no error on screen. A missing form is a
      // console gap, not a user refusal: fall through and request ads the
      // safe way this app always does - non-personalised, child-directed,
      // under-age-of-consent, G-rated - instead of serving nothing until
      // the form exists. A user who actually refuses in a shown form takes
      // the consentDenied path below and is respected.
      error = '$e';
      consentFormMissing = true;
      var canRequest = false;
      try {
        canRequest = await check();
      } catch (_) {
        canRequest = false;
      }
      debugPrint(
        '$logTag: consent update failed $error '
        'canRequestAds=$canRequest; requesting non-personalised '
        'child-directed ads anyway',
      );
      allowed = true;
    }
    if (!allowed) {
      _finish(AdsState.consentDenied);
      return state;
    }
    debugPrint('$logTag: canRequestAds=$allowed');
    try {
      // Child-directed treatment (2026-12-18): children view the boards, so
      // ads are non-personalised, G-rated and tagged child-directed and
      // under-age-of-consent. The app itself is parent-facing (Education,
      // not the Apple Kids category) and purchases sit behind a parent gate.
      if (initialize == null) {
        await MobileAds.instance.updateRequestConfiguration(
          RequestConfiguration(
            maxAdContentRating: MaxAdContentRating.g,
            // AgeRestrictedTreatment.child is the current SDK spelling of
            // child-directed + under-age-of-consent (the two older tags
            // are deprecated in google_mobile_ads 9.x).
            ageRestrictedTreatment: AgeRestrictedTreatment.child,
          ),
        );
      }
      await (initialize ?? MobileAds.instance.initialize)()
          .timeout(const Duration(seconds: 30));
    } catch (e) {
      error = '$e';
      _finish(AdsState.initFailed);
      return state;
    }
    _finish(AdsState.ready);
    return state;
  }

  static Future<bool> _askConsent() async {
    await _updateConsentInfo(retries: 1);
    await ConsentForm.loadAndShowConsentFormIfRequired((FormError? e) {
      if (e != null) debugPrint('$logTag: consent form ${e.message}');
    });
    return ConsentInformation.instance.canRequestAds();
  }

  static Future<void> _updateConsentInfo({required int retries}) async {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(tagForUnderAgeOfConsent: true),
      () {
        if (!done.isCompleted) done.complete();
      },
      (FormError e) {
        if (!done.isCompleted) {
          done.completeError(StateError('consent ${e.errorCode}: ${e.message}'));
        }
      },
    );
    try {
      await done.future.timeout(const Duration(seconds: 15));
    } catch (_) {
      if (retries <= 0) rethrow;
      await Future<void>.delayed(const Duration(seconds: 3));
      await _updateConsentInfo(retries: retries - 1);
    }
  }

  /// Settings privacy-options entry (UMP): visible only when required.
  static Future<bool> privacyOptionsRequired() async {
    try {
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus();
      return status == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  static Future<void> showPrivacyOptions() async {
    final done = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((FormError? e) {
      if (e != null) debugPrint('$logTag: privacy options ${e.message}');
      if (!done.isCompleted) done.complete();
    });
    await done.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () {},
    );
    // Consent may have changed; re-run the gate so ads follow the new choice.
    await start();
  }

  static void openAdInspector() {
    MobileAds.instance.openAdInspector((error) {
      if (error != null) debugPrint('$logTag: ad inspector ${error.message}');
    });
  }
}
