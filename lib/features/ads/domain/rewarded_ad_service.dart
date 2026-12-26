/// Shows a rewarded ad (spec §2.9). The result is true only when the user
/// watched the ad to the end and earned the reward.
abstract interface class RewardedAdService {
  /// Shows one rewarded ad and reports whether the user finished it. The
  /// reward itself is counted by the server from AdMob's signed callback,
  /// which carries [userId] and [day] so the server knows what to credit.
  Future<bool> showRewarded({required String userId, required String day});
}
