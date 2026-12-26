import 'package:duo/features/paywall/data/in_memory_paywall_backend.dart';
import 'package:duo/features/paywall/data/paywall_backend.dart';
import 'package:duo/features/paywall/domain/paywall_product.dart';
import 'package:duo/features/paywall/domain/promo_window.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Store backend. Bootstrap swaps in the store-connected backend once the
/// RevenueCat keys and store products exist.
final paywallBackendProvider = Provider<PaywallBackend>(
  (ref) => const InMemoryPaywallBackend(),
);

/// The launch-offer window. Null hides the promo. Bootstrap replaces this with
/// the Remote Config values; until then the promo stays off.
final promoWindowProvider = Provider<PromoWindow?>((ref) => null);

/// The premium products from the store, loaded once per open of the screen.
final FutureProvider<List<PaywallProduct>> paywallProductsProvider =
    FutureProvider.autoDispose<List<PaywallProduct>>(
      (ref) => ref.watch(paywallBackendProvider).products(),
    );
