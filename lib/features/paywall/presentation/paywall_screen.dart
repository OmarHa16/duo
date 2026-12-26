import 'dart:async';

import 'package:duo/core/config/clock.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/features/paywall/application/paywall_providers.dart';
import 'package:duo/features/paywall/domain/new_year_offer.dart';
import 'package:duo/features/paywall/domain/paywall_product.dart';
import 'package:duo/features/paywall/domain/promo_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The premium offer (spec §2.9): benefits, product cards, the launch and New
/// Year offers, and restore. Purchase sits in a fixed bottom bar.
class PaywallScreen extends ConsumerStatefulWidget {
  /// Creates the paywall.
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  String? _selectedId;
  bool _busy = false;
  Timer? _ticker;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  /// Ticks once a second while the launch offer runs, so the countdown moves.
  void _syncTicker(bool launchActive) {
    if (launchActive && _ticker == null) {
      _ticker = Timer.periodic(
        const Duration(seconds: 1),
        (_) => setState(() {}),
      );
    } else if (!launchActive && _ticker != null) {
      _ticker!.cancel();
      _ticker = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = ref.read(clockProvider)();
    final promo = ref.watch(promoWindowProvider);
    final launchPromo = promo != null && promo.isActiveAt(now) ? promo : null;
    _syncTicker(launchPromo != null);

    final products = ref.watch(paywallProductsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.paywallTitle)),
      body: products.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.paywallUnavailable)),
        data: (all) {
          final view = _PaywallView(
            all: all,
            launchPromo: launchPromo,
            newYearActive: isNewYearOfferActive(now),
            now: now,
          );
          return _ProductList(
            view: view,
            selectedId: _selectedId,
            onSelect: (id) => setState(() => _selectedId = id),
          );
        },
      ),
      bottomNavigationBar: products.hasValue
          ? _PurchaseBar(
              selectedId: _selectedId,
              busy: _busy,
              onPurchase: _purchase,
              onRestore: _restore,
            )
          : null,
    );
  }

  Future<void> _purchase(String id) async {
    await _run(
      () => ref.read(paywallBackendProvider).purchase(id),
      successMessage: (l10n) => l10n.paywallPurchased,
    );
  }

  Future<void> _restore() async {
    await _run(
      () => ref.read(paywallBackendProvider).restore(),
      successMessage: (l10n) => l10n.paywallRestored,
    );
  }

  Future<void> _run(
    Future<void> Function() action, {
    required String Function(AppLocalizations) successMessage,
  }) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    String message;
    try {
      await action();
      message = successMessage(l10n);
    } on PaywallUnavailable {
      message = l10n.paywallUnavailable;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }
}

/// What the screen shows, worked out from the store products and the clock.
class _PaywallView {
  const _PaywallView({
    required this.all,
    required this.launchPromo,
    required this.newYearActive,
    required this.now,
  });

  final List<PaywallProduct> all;
  final PromoWindow? launchPromo;
  final bool newYearActive;
  final DateTime now;

  /// The products on sale right now, in a fixed order.
  List<PaywallProduct> get products {
    final shown = all.where(
      (p) => isProductShown(
        campaign: p.campaign,
        period: p.period,
        launchActive: launchPromo != null,
        newYearActive: newYearActive,
      ),
    );
    return shown.toList()
      ..sort((a, b) => a.period.index.compareTo(b.period.index));
  }

  /// The standard one-time price, shown struck through during the offer.
  PaywallProduct? get regularLifetime {
    for (final product in all) {
      if (product.period == PaywallPeriod.lifetime &&
          product.campaign == PaywallCampaign.regular) {
        return product;
      }
    }
    return null;
  }

  /// Yearly savings from the shown monthly and yearly products.
  int? get yearlySavings {
    final shown = products;
    final monthly = shown.where((p) => p.period == PaywallPeriod.monthly);
    final yearly = shown.where((p) => p.period == PaywallPeriod.yearly);
    if (monthly.isEmpty || yearly.isEmpty) return null;
    return yearlySavingsPercent(
      monthlyAmount: monthly.first.priceAmount,
      yearlyAmount: yearly.first.priceAmount,
    );
  }

  /// The product selected by default: yearly, or the first product shown.
  String? get defaultSelection {
    final shown = products;
    for (final product in shown) {
      if (product.period == PaywallPeriod.yearly) return product.id;
    }
    return shown.isEmpty ? null : shown.first.id;
  }

  /// The selection if it is still shown, otherwise the default.
  String? selectionFor(String? selectedId) {
    return products.any((p) => p.id == selectedId)
        ? selectedId
        : defaultSelection;
  }
}

class _ProductList extends StatelessWidget {
  const _ProductList({
    required this.view,
    required this.selectedId,
    required this.onSelect,
  });

  final _PaywallView view;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final products = view.products;
    final selected = view.selectionFor(selectedId);
    final lifetimeRegular = view.regularLifetime;
    final savings = view.yearlySavings;
    final promo = view.launchPromo;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(l10n.paywallBody, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          _Benefit(text: l10n.paywallBenefitAi),
          _Benefit(text: l10n.paywallBenefitGames),
          _Benefit(text: l10n.paywallBenefitBoth),
          const SizedBox(height: 16),
          if (view.newYearActive)
            _NewYearBanner(text: l10n.paywallNewYearBanner),
          if (promo != null)
            _PromoBanner(remaining: promo.remainingAt(view.now)),
          for (final product in products)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ProductCard(
                product: product,
                selected: product.id == selected,
                savingsPercent: product.period == PaywallPeriod.yearly
                    ? savings
                    : null,
                regularPriceLabel: product.campaign == PaywallCampaign.newYear
                    ? lifetimeRegular?.priceLabel
                    : null,
                offPercent:
                    product.campaign == PaywallCampaign.newYear &&
                        lifetimeRegular != null
                    ? discountPercent(
                        regularAmount: lifetimeRegular.priceAmount,
                        priceAmount: product.priceAmount,
                      )
                    : null,
                onTap: () => onSelect(product.id),
              ),
            ),
        ],
      ),
    );
  }
}

class _PurchaseBar extends ConsumerWidget {
  const _PurchaseBar({
    required this.selectedId,
    required this.busy,
    required this.onPurchase,
    required this.onRestore,
  });

  final String? selectedId;
  final bool busy;
  final Future<void> Function(String productId) onPurchase;
  final Future<void> Function() onRestore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final all = ref.watch(paywallProductsProvider).value ?? const [];
    final now = ref.read(clockProvider)();
    final promo = ref.watch(promoWindowProvider);
    final view = _PaywallView(
      all: all,
      launchPromo: promo != null && promo.isActiveAt(now) ? promo : null,
      newYearActive: isNewYearOfferActive(now),
      now: now,
    );
    final selected = view.selectionFor(selectedId);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DuoButton(
              label: l10n.paywallPurchase,
              onPressed: busy || selected == null
                  ? null
                  : () => onPurchase(selected),
            ),
            TextButton(
              onPressed: busy ? null : onRestore,
              child: Text(l10n.paywallRestore),
            ),
          ],
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _NewYearBanner extends StatelessWidget {
  const _NewYearBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DuoCard(
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.remaining});

  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: DuoCard(
          child: Text(
            l10n.paywallPromoEnds(
              remaining.inDays,
              remaining.inHours.remainder(24),
              remaining.inMinutes.remainder(60),
            ),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.selected,
    required this.savingsPercent,
    required this.regularPriceLabel,
    required this.offPercent,
    required this.onTap,
  });

  final PaywallProduct product;
  final bool selected;
  final int? savingsPercent;
  final String? regularPriceLabel;
  final int? offPercent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final (title, subtitle) = switch (product.period) {
      PaywallPeriod.monthly => (
        l10n.paywallMonthly,
        l10n.paywallPriceMonth(product.priceLabel),
      ),
      PaywallPeriod.yearly => (
        l10n.paywallYearly,
        l10n.paywallPriceYear(product.priceLabel),
      ),
      PaywallPeriod.lifetime => (
        l10n.paywallLifetime,
        l10n.paywallPriceOnce(product.priceLabel),
      ),
    };
    final badge = offPercent != null
        ? l10n.paywallOff(offPercent!)
        : savingsPercent != null && product.period == PaywallPeriod.yearly
        ? l10n.paywallSave(savingsPercent!)
        : null;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: DuoCard(
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: scheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    Text(subtitle),
                    if (regularPriceLabel != null)
                      Text(
                        regularPriceLabel!,
                        style: const TextStyle(
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
              ),
              if (badge != null) Chip(label: Text(badge)),
            ],
          ),
        ),
      ),
    );
  }
}
