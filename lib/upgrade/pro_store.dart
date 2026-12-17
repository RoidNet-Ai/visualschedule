import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// The RevenueCat public SDK key. A public key is made to ship inside the
/// app: it can only read this project's offerings, never the account, so the
/// app's own key is built in and `--dart-define` overrides it for a
/// test-store build.
///
/// A build with no key for its own platform keeps billing off. Nothing is
/// locked and no paywall opens in that build, so a key that was never set
/// cannot leave a buyer looking at a price the app cannot charge.
abstract final class BillingConfig {
  /// This app's own RevenueCat project (RoidNet, read 2026-12-17). A public
  /// SDK key is made to ship inside the app: it can only read this project's
  /// offerings, never the account. So a build needs no extra input and no
  /// secret, and `--dart-define` still overrides it for a test-store build.
  static const String _androidDefine = String.fromEnvironment('RC_ANDROID_KEY');
  static const String _iosDefine = String.fromEnvironment('RC_IOS_KEY');
  static const String _androidBuiltIn = 'goog_JAXBeQBVyQcSldTCtzHXfNcUmLM';
  static const String _iosBuiltIn = 'appl_fLzZKPFhvDQBVzTRPRYcTmupbIx';

  /// An empty `--dart-define` (a workflow passing an unset secret) must not
  /// blank the key: it falls back to the built-in one.
  static const String androidKey =
      _androidDefine == '' ? _androidBuiltIn : _androidDefine;
  static const String iosKey = _iosDefine == '' ? _iosBuiltIn : _iosDefine;
  static const String entitlement = 'pro';

  static String get apiKey {
    if (kIsWeb) return '';
    return defaultTargetPlatform == TargetPlatform.iOS ? iosKey : androidKey;
  }
}

enum PurchaseOutcome { success, cancelled, failed, unavailable }

/// The one store the app talks to, so a purchase made on the paywall is seen
/// by every screen that holds content back. A [ChangeNotifier] rather than a
/// framework: the apps in this fleet keep different state layers and this has
/// to work the same in all of them.
class ProStore extends ChangeNotifier {
  ProStore._();

  static final ProStore instance = ProStore._();

  bool _configured = false;
  bool _pro = false;
  bool _busy = false;
  bool _started = false;
  String? _error;
  final Map<String, String> _prices = <String, String>{};

  bool get configured => _configured;
  bool get pro => _pro;
  bool get busy => _busy;
  String? get error => _error;

  /// True when a store is reachable and this user has not bought yet: the only
  /// state in which holding content back is honest.
  bool get gating => _configured && !_pro;

  bool _isPro(CustomerInfo info) =>
      info.entitlements.active.containsKey(BillingConfig.entitlement);

  void _setPro(bool pro) {
    if (_pro == pro) return;
    _pro = pro;
    notifyListeners();
  }

  /// Test hook: pretend the store resolved an entitlement, so a widget test can
  /// walk the paid screens without a store, a device or an account.
  @visibleForTesting
  void debugSetPro(bool value) => _setPro(value);

  /// Reads the entitlement the store holds, not the app's own cache.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    final key = BillingConfig.apiKey;
    if (key.isEmpty) {
      debugPrint('billing: no SDK key for this platform, store is off');
      return;
    }
    try {
      await Purchases.configure(PurchasesConfiguration(key));
      _configured = true;
      Purchases.addCustomerInfoUpdateListener((info) => _setPro(_isPro(info)));
      _setPro(_isPro(await Purchases.getCustomerInfo()));
    } catch (e) {
      _configured = false;
      debugPrint('billing: could not reach the store: $e');
    }
    notifyListeners();
  }

  Package? _packageFor(Offerings all, String productId) {
    for (final offering in all.all.values) {
      for (final package in offering.availablePackages) {
        final id = package.storeProduct.identifier;
        // Google appends the base plan to subscription ids, so a lifetime
        // product matches exactly while a subscription matches by prefix.
        if (id == productId ||
            id.startsWith('$productId:') ||
            id.endsWith('.$productId')) {
          return package;
        }
      }
    }
    return null;
  }

  /// The store's own formatted price, or null when the store has no such
  /// product. The app never invents a price.
  Future<String?> priceFor(String productId) async {
    if (!_configured) return null;
    final cached = _prices[productId];
    if (cached != null) return cached;
    try {
      final package = _packageFor(await Purchases.getOfferings(), productId);
      final price = package?.storeProduct.priceString;
      if (price == null || price.trim().isEmpty) return null;
      _prices[productId] = price;
      return price;
    } catch (e) {
      debugPrint('billing: offerings failed: $e');
      return null;
    }
  }

  Future<PurchaseOutcome> buy(String productId) async {
    if (!_configured) return PurchaseOutcome.unavailable;
    if (_busy) return PurchaseOutcome.failed;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final package = _packageFor(await Purchases.getOfferings(), productId);
      if (package == null) return PurchaseOutcome.unavailable;
      final result = await Purchases.purchase(PurchaseParams.package(package));
      _setPro(_isPro(result.customerInfo));
      return _pro ? PurchaseOutcome.success : PurchaseOutcome.failed;
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        return PurchaseOutcome.cancelled;
      }
      _error = 'purchase';
      debugPrint('billing: purchase failed: $code');
      return PurchaseOutcome.failed;
    } catch (e) {
      _error = 'purchase';
      debugPrint('billing: purchase failed: $e');
      return PurchaseOutcome.failed;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> restore() async {
    if (!_configured) return false;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      _setPro(_isPro(await Purchases.restorePurchases()));
      return _pro;
    } catch (e) {
      _error = 'restore';
      debugPrint('billing: restore failed: $e');
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
