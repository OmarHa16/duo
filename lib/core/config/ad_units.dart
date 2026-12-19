/// AdMob rewarded unit IDs (spec §2.9). These defaults are Google's public
/// test units, which are not secrets, so dev builds show test ads. A release
/// build must pass the production units with --dart-define, for example
/// `--dart-define=ADMOB_REWARDED_ANDROID=ca-app-pub-...`.
abstract final class AdUnits {
  /// Rewarded unit for Android.
  static const String rewardedAndroid = String.fromEnvironment(
    'ADMOB_REWARDED_ANDROID',
    defaultValue: 'ca-app-pub-3940256099942544/5224354917',
  );

  /// Rewarded unit for iOS.
  static const String rewardedIos = String.fromEnvironment(
    'ADMOB_REWARDED_IOS',
    defaultValue: 'ca-app-pub-3940256099942544/1712485313',
  );
}
