import 'package:duo/core/config/clock.dart';
import 'package:duo/core/localization/app_locale_controller.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/paywall/application/paywall_providers.dart';
import 'package:duo/features/paywall/data/in_memory_paywall_backend.dart';
import 'package:duo/features/paywall/data/paywall_backend.dart';
import 'package:duo/features/paywall/domain/paywall_product.dart';
import 'package:duo/features/paywall/domain/promo_window.dart';
import 'package:duo/features/paywall/presentation/paywall_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.utc(2026, 1, 10);

class _RecordingBackend implements PaywallBackend {
  _RecordingBackend({this.fail = false});

  final bool fail;
  String? bought;

  @override
  Future<List<PaywallProduct>> products() =>
      const InMemoryPaywallBackend().products();

  @override
  Future<void> purchase(String productId) async {
    if (fail) throw const PaywallUnavailable();
    bought = productId;
  }

  @override
  Future<void> restore() async {
    if (fail) throw const PaywallUnavailable();
  }
}

Future<void> _pump(
  WidgetTester tester, {
  required PaywallBackend backend,
  PromoWindow? promo,
}) async {
  await tester.binding.setSurfaceSize(const Size(400, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        paywallBackendProvider.overrideWithValue(backend),
        promoWindowProvider.overrideWithValue(promo),
        clockProvider.overrideWithValue(() => _now),
      ],
      child: const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocales.supported,
        locale: AppLocales.en,
        home: PaywallScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the regular products with savings when no promo runs', (
    tester,
  ) async {
    await _pump(tester, backend: _RecordingBackend());

    expect(find.text(r'$24.99 / month'), findsOneWidget);
    expect(find.text(r'$99.99 / year'), findsOneWidget);
    expect(find.text(r'$14.99 / month'), findsNothing);
    expect(find.text('Save 67%'), findsOneWidget);
    expect(find.textContaining('Launch offer ends'), findsNothing);
    expect(find.text(r'$19.99 once, covers you both'), findsOneWidget);
    expect(find.text(r'$39.99'), findsOneWidget);
    expect(find.text('50% off'), findsOneWidget);
    expect(
      find.text('New Year offer: 50% off until January 31, 2027'),
      findsOneWidget,
    );
  });

  testWidgets('shows promo products and countdown while the promo runs', (
    tester,
  ) async {
    await _pump(
      tester,
      backend: _RecordingBackend(),
      promo: PromoWindow(
        start: _now.subtract(const Duration(days: 1)),
        duration: const Duration(days: 30),
      ),
    );

    expect(find.text(r'$14.99 / month'), findsOneWidget);
    expect(find.text(r'$44.99 / year'), findsOneWidget);
    expect(find.text('Save 75%'), findsOneWidget);
    expect(find.textContaining('Launch offer ends in 29d'), findsOneWidget);
  });

  testWidgets('buys the selected product', (tester) async {
    final backend = _RecordingBackend();
    await _pump(tester, backend: backend);

    await tester.tap(find.text(r'$24.99 / month'));
    await tester.pump();
    await tester.tap(find.text('Go premium'));
    await tester.pumpAndSettle();

    expect(backend.bought, 'duo_premium_monthly');
    expect(find.text("You're premium. Enjoy every session."), findsOneWidget);
  });

  testWidgets('shows an error and buys nothing when the store fails', (
    tester,
  ) async {
    final backend = _RecordingBackend(fail: true);
    await _pump(tester, backend: backend);

    await tester.tap(find.text('Go premium'));
    await tester.pumpAndSettle();

    expect(backend.bought, isNull);
    expect(
      find.text(
        "Purchases aren't available right now. Please try again later.",
      ),
      findsOneWidget,
    );
  });

  testWidgets('buys the one-time New Year price', (tester) async {
    final backend = _RecordingBackend();
    await _pump(tester, backend: backend);

    await tester.tap(find.text('Lifetime'));
    await tester.pump();
    await tester.tap(find.text('Go premium'));
    await tester.pumpAndSettle();

    expect(backend.bought, 'duo_premium_lifetime_newyear');
  });
}
