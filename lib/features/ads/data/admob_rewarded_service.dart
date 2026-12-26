import 'dart:async';

import 'package:duo/core/config/ad_units.dart';
import 'package:duo/features/ads/domain/rewarded_ad_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Shows AdMob rewarded ads. The reward counts only after the SDK reports
/// that the user finished the ad; closing it early earns nothing.
class AdmobRewardedService implements RewardedAdService {
  /// Creates the service. [adUnitId] defaults to the rewarded unit for the
  /// current platform.
  AdmobRewardedService({String? adUnitId})
    : _adUnitId = adUnitId ?? _defaultUnitId();

  final String _adUnitId;

  static Future<void>? _sdkReady;

  static String _defaultUnitId() {
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => AdUnits.rewardedIos,
      _ => AdUnits.rewardedAndroid,
    };
  }

  /// Starts the Mobile Ads SDK once, before the first ad is loaded.
  static Future<void> _ensureSdk() {
    return _sdkReady ??= MobileAds.instance.initialize().then((_) {});
  }

  @override
  Future<bool> showRewarded({
    required String userId,
    required String day,
  }) async {
    await _ensureSdk();
    final ad = await _load();
    if (ad == null) return false;
    // AdMob sends this to our server with the reward, signed by Google.
    await ad.setServerSideOptions(
      ServerSideVerificationOptions(userId: userId, customData: day),
    );

    final outcome = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: (ad) {
        unawaited(ad.dispose());
        if (!outcome.isCompleted) outcome.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        unawaited(ad.dispose());
        if (!outcome.isCompleted) outcome.complete(false);
      },
    );
    try {
      await ad.show(
        onUserEarnedReward: (ad, reward) {
          earned = true;
        },
      );
    } on PlatformException {
      if (!outcome.isCompleted) outcome.complete(false);
    }
    return await outcome.future;
  }

  /// Loads one rewarded ad, or returns null when none is available.
  Future<RewardedAd?> _load() {
    final loaded = Completer<RewardedAd?>();
    unawaited(
      RewardedAd.load(
        adUnitId: _adUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            if (!loaded.isCompleted) loaded.complete(ad);
          },
          onAdFailedToLoad: (error) {
            if (!loaded.isCompleted) loaded.complete(null);
          },
        ),
      ),
    );
    return loaded.future;
  }
}
