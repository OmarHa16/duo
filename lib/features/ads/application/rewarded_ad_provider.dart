import 'package:duo/features/ads/data/admob_rewarded_service.dart';
import 'package:duo/features/ads/domain/rewarded_ad_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The rewarded ad service. Tests override it with a fake.
final rewardedAdServiceProvider = Provider<RewardedAdService>(
  (ref) => AdmobRewardedService(),
);
