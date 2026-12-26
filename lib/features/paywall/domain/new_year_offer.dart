import 'package:duo/features/paywall/domain/paywall_product.dart';

/// The New Year offer on the one-time purchase runs until the end of January
/// 2027. It ends at the start of 1 February 2027 UTC.
final DateTime newYearOfferEnds = DateTime.utc(2027, 2);

/// Whether the New Year offer is running at [now].
bool isNewYearOfferActive(DateTime now) => now.isBefore(newYearOfferEnds);

/// Which products to show: the launch offer replaces the regular subscriptions
/// while it runs, and the New Year offer replaces the regular one-time price.
bool isProductShown({
  required PaywallCampaign campaign,
  required PaywallPeriod period,
  required bool launchActive,
  required bool newYearActive,
}) {
  if (period == PaywallPeriod.lifetime) {
    return campaign ==
        (newYearActive ? PaywallCampaign.newYear : PaywallCampaign.regular);
  }
  return campaign ==
      (launchActive ? PaywallCampaign.launch : PaywallCampaign.regular);
}
