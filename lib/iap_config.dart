abstract final class IAPConfig {
  /// Fleet product set, matched in code, Google Play, Apple and RevenueCat.
  /// Prices from the competitor study (docs/competitor-study.md):
  /// weekly 1.99, monthly 3.99, yearly 19.99, yearly_discount 12.99,
  /// lifetime 49.99, lifetime_discount 29.99 USD.
  static const productIds = <String>[
    'pro_weekly',
    'pro_monthly',
    'pro_yearly',
    'pro_yearly_discount',
    'pro_lifetime',
    'pro_lifetime_discount',
  ];
  static const productId = 'pro_yearly_discount';
  static const entitlementId = 'pro';

  /// Free tier (Muhammad, 2026-12-18): 35% of every section, rounded to the
  /// nearest whole item per section - 30 of 85 routines, 228 of 652 cards
  /// (35% inside each of the 14 card groups, see Library.freeCardsByCategory),
  /// 47 of 133 first-then pairs, plus the today board. The other 65% stays
  /// locked until Pro or a rewarded unlock. Library computes these from the
  /// shipped content; test/free_tier_test.dart holds the two in step.
  static const int freeRoutines = 30;
  static const int freeCards = 228;
  static const int freeFirstThen = 47;
}
