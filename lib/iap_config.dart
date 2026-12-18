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

  /// Free tier: 4 ready routines, 60 picture cards, today's board and one
  /// first-then board. Pro opens all 85 routines, all 652 cards, unlimited
  /// first-then boards and the printable list.
  static const int freeRoutines = 4;
  static const int freeCards = 60;
  static const int freeFirstThen = 1;
}
