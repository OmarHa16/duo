/// Shows a rewarded ad (spec §2.9). The result is true only when the user
/// watched the ad to the end and earned the reward.
abstract interface class RewardedAdService {
  /// Shows one rewarded ad and reports whether the reward was earned.
  Future<bool> showRewarded();
}
