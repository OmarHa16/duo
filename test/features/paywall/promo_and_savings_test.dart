import 'package:duo/features/paywall/domain/new_year_offer.dart';
import 'package:duo/features/paywall/domain/paywall_product.dart';
import 'package:duo/features/paywall/domain/promo_window.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('yearlySavingsPercent', () {
    test('uses real prices: regular yearly saves about 67%', () {
      expect(
        yearlySavingsPercent(monthlyAmount: 24.99, yearlyAmount: 99.99),
        67,
      );
    });

    test('launch offer yearly saves 75%', () {
      expect(
        yearlySavingsPercent(monthlyAmount: 14.99, yearlyAmount: 44.99),
        75,
      );
    });

    test('no saving when yearly is not cheaper than twelve months', () {
      expect(
        yearlySavingsPercent(monthlyAmount: 10, yearlyAmount: 120),
        isNull,
      );
    });

    test('missing or zero prices give no saving', () {
      expect(yearlySavingsPercent(monthlyAmount: 0, yearlyAmount: 50), isNull);
    });
  });

  group('promoWindowFrom', () {
    test('no start epoch means no promo', () {
      expect(
        promoWindowFrom(startEpochSeconds: null, durationDays: 30),
        isNull,
      );
      expect(promoWindowFrom(startEpochSeconds: 0, durationDays: 30), isNull);
    });

    test('zero duration means no promo', () {
      expect(promoWindowFrom(startEpochSeconds: 1, durationDays: 0), isNull);
    });

    test('is active between start and end only', () {
      final window = promoWindowFrom(
        startEpochSeconds: 1767225600, // 2026-01-01T00:00:00Z
        durationDays: 30,
      )!;
      expect(window.isActiveAt(window.start), isTrue);
      expect(window.isActiveAt(window.end), isFalse);
      expect(
        window.isActiveAt(window.start.subtract(const Duration(seconds: 1))),
        isFalse,
      );
    });

    test('remaining time counts down and stops at zero', () {
      final window = PromoWindow(
        start: DateTime.utc(2026),
        duration: const Duration(days: 30),
      );
      expect(
        window.remainingAt(DateTime.utc(2026, 1, 27, 12)),
        const Duration(days: 3, hours: 12),
      );
      expect(window.remainingAt(DateTime.utc(2027)), Duration.zero);
    });
  });

  group('New Year offer', () {
    test('runs until the end of January 2027', () {
      expect(isNewYearOfferActive(DateTime.utc(2027, 1, 31, 23, 59)), isTrue);
      expect(isNewYearOfferActive(DateTime.utc(2027, 2)), isFalse);
    });

    test('is 50% off the one-time price from real amounts', () {
      expect(discountPercent(regularAmount: 39.99, priceAmount: 19.99), 50);
    });

    test('shows the New Year one-time product only while it runs', () {
      expect(
        isProductShown(
          campaign: PaywallCampaign.newYear,
          period: PaywallPeriod.lifetime,
          launchActive: false,
          newYearActive: true,
        ),
        isTrue,
      );
      expect(
        isProductShown(
          campaign: PaywallCampaign.regular,
          period: PaywallPeriod.lifetime,
          launchActive: false,
          newYearActive: true,
        ),
        isFalse,
      );
      expect(
        isProductShown(
          campaign: PaywallCampaign.regular,
          period: PaywallPeriod.lifetime,
          launchActive: false,
          newYearActive: false,
        ),
        isTrue,
      );
    });
  });
}
