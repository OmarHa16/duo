import 'package:duo/features/paywall/domain/paywall_product.dart';

/// Sells the premium products. The app talks to the store through this.
abstract interface class PaywallBackend {
  /// The four premium products, in any order.
  Future<List<PaywallProduct>> products();

  /// Buys [productId] for the couple. Throws [PaywallUnavailable] on failure.
  Future<void> purchase(String productId);

  /// Restores earlier purchases. Throws [PaywallUnavailable] on failure.
  Future<void> restore();
}
