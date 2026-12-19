import 'package:duo/features/ads/domain/rewarded_ad_service.dart';

/// Stands in for AdMob in tests: the reward is earned or not, as set.
class FakeRewardedAdService implements RewardedAdService {
  /// Creates the fake. [earn] decides whether each ad pays out.
  const FakeRewardedAdService({this.earn = true});

  /// Whether each shown ad earns its reward.
  final bool earn;

  @override
  Future<bool> showRewarded() async => earn;
}
