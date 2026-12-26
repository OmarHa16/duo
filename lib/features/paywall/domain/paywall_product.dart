/// Billing period or kind of a premium product (spec §2.9).
enum PaywallPeriod {
  /// Billed every month.
  monthly,

  /// Billed every year.
  yearly,

  /// One payment that covers the couple for good.
  lifetime,
}

/// The campaign a product belongs to, which decides when it is shown.
enum PaywallCampaign {
  /// Standard price, always available.
  regular,

  /// Subscription launch offer, shown while the launch window runs.
  launch,

  /// New Year offer on the one-time purchase, shown until the offer ends.
  newYear,
}

/// One premium product as the store sells it (spec §2.9).
class PaywallProduct {
  /// Creates a product from the store's data.
  const PaywallProduct({
    required this.id,
    required this.period,
    required this.campaign,
    required this.priceLabel,
    required this.priceAmount,
  });

  /// Store product id, such as `duo_premium_yearly`.
  final String id;

  /// Monthly, yearly or one-time billing.
  final PaywallPeriod period;

  /// Which campaign the product belongs to.
  final PaywallCampaign campaign;

  /// Price text as the store formats it, for example `$44.99`.
  final String priceLabel;

  /// Numeric price, used to compute savings from real prices.
  final double priceAmount;
}

/// Product ids for the premium offer (spec §2.9 and the New Year offer).
abstract final class PaywallProductIds {
  /// Launch-offer monthly product.
  static const String monthlyPromo = 'duo_premium_monthly_promo';

  /// Launch-offer yearly product.
  static const String yearlyPromo = 'duo_premium_yearly_promo';

  /// Regular monthly product.
  static const String monthly = 'duo_premium_monthly';

  /// Regular yearly product.
  static const String yearly = 'duo_premium_yearly';

  /// Regular one-time purchase.
  static const String lifetime = 'duo_premium_lifetime';

  /// New Year offer price for the one-time purchase.
  static const String lifetimeNewYear = 'duo_premium_lifetime_newyear';
}

/// Percentage the yearly plan saves against twelve monthly payments, from
/// real prices. Returns null when either price is missing or not positive.
int? yearlySavingsPercent({
  required double monthlyAmount,
  required double yearlyAmount,
}) {
  if (monthlyAmount <= 0 || yearlyAmount <= 0) return null;
  return discountPercent(
    regularAmount: monthlyAmount * 12,
    priceAmount: yearlyAmount,
  );
}

/// Percentage off [regularAmount] when the price is [priceAmount]. Returns
/// null when there is no discount or the amounts are not positive.
int? discountPercent({
  required double regularAmount,
  required double priceAmount,
}) {
  if (regularAmount <= 0 || priceAmount <= 0) return null;
  final off = (1 - priceAmount / regularAmount) * 100;
  return off <= 0 ? null : off.round();
}

/// Raised when purchases cannot be completed (not set up, or store failure).
class PaywallUnavailable implements Exception {
  /// Creates the exception.
  const PaywallUnavailable();

  @override
  String toString() => 'PaywallUnavailable';
}
