import 'package:duo/features/ads/domain/rewarded_ad_service.dart';

/// Stands in for AdMob in tests. When an ad is earned, [onServerReward] plays
/// the part of AdMob's signed callback reaching the server.
class FakeRewardedAdService implements RewardedAdService {
  /// Creates the fake. [earn] decides whether each ad pays out.
  const FakeRewardedAdService({this.earn = true, this.onServerReward});

  /// Whether each shown ad earns its reward.
  final bool earn;

  /// Called with the user and day the ad was shown for, when it is earned.
  final Future<void> Function(String userId, String day)? onServerReward;

  @override
  Future<bool> showRewarded({
    required String userId,
    required String day,
  }) async {
    if (!earn) return false;
    await onServerReward?.call(userId, day);
    return true;
  }
}
