import 'package:duo/features/paywall/data/paywall_backend.dart';
import 'package:duo/features/paywall/domain/paywall_product.dart';

/// Development stand-in. It lists the premium products at their list prices
/// but cannot complete a purchase until the store is connected, so it never
/// grants premium by accident.
class InMemoryPaywallBackend implements PaywallBackend {
  /// Creates the stand-in.
  const InMemoryPaywallBackend();

  @override
  Future<List<PaywallProduct>> products() async => const [
    PaywallProduct(
      id: PaywallProductIds.monthlyPromo,
      period: PaywallPeriod.monthly,
      campaign: PaywallCampaign.launch,
      priceLabel: r'$14.99',
      priceAmount: 14.99,
    ),
    PaywallProduct(
      id: PaywallProductIds.yearlyPromo,
      period: PaywallPeriod.yearly,
      campaign: PaywallCampaign.launch,
      priceLabel: r'$44.99',
      priceAmount: 44.99,
    ),
    PaywallProduct(
      id: PaywallProductIds.monthly,
      period: PaywallPeriod.monthly,
      campaign: PaywallCampaign.regular,
      priceLabel: r'$24.99',
      priceAmount: 24.99,
    ),
    PaywallProduct(
      id: PaywallProductIds.yearly,
      period: PaywallPeriod.yearly,
      campaign: PaywallCampaign.regular,
      priceLabel: r'$99.99',
      priceAmount: 99.99,
    ),
    PaywallProduct(
      id: PaywallProductIds.lifetime,
      period: PaywallPeriod.lifetime,
      campaign: PaywallCampaign.regular,
      priceLabel: r'$39.99',
      priceAmount: 39.99,
    ),
    PaywallProduct(
      id: PaywallProductIds.lifetimeNewYear,
      period: PaywallPeriod.lifetime,
      campaign: PaywallCampaign.newYear,
      priceLabel: r'$19.99',
      priceAmount: 19.99,
    ),
  ];

  @override
  Future<void> purchase(String productId) async {
    throw const PaywallUnavailable();
  }

  @override
  Future<void> restore() async {
    throw const PaywallUnavailable();
  }
}
