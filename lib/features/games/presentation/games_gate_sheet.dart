import 'dart:async';

import 'package:duo/core/config/clock.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/router/app_router.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/features/ads/application/rewarded_ad_provider.dart';
import 'package:duo/features/games/application/games_providers.dart';
import 'package:duo/features/games/domain/game_state.dart';
import 'package:duo/features/games/domain/round_access.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Opens the sheet that unlocks today by watching ads. Resolves to true once
/// today is unlocked, or false if the user closes it first.
Future<bool> showGamesGate(BuildContext context) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const _GamesGateSheet(),
  );
  return result ?? false;
}

class _GamesGateSheet extends ConsumerWidget {
  const _GamesGateSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(gamesStateProvider).value ?? const GamesState();
    final done = state.adCountToday.clamp(0, adsToUnlockDay);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.gamesUnlockTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(l10n.gamesUnlockBody),
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.gamesAdsProgress(done, adsToUnlockDay),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: done / adsToUnlockDay),
          const SizedBox(height: 24),
          DuoButton(
            label: l10n.gamesWatchAd,
            onPressed: state.dayUnlocked ? null : () => _watchAd(context, ref),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(false);
              unawaited(context.push(AppRoutes.paywall));
            },
            child: Text(l10n.gamesUpgrade),
          ),
        ],
      ),
    );
  }

  Future<void> _watchAd(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final uid = ref.read(selfUidProvider);
    final coupleId = ref.read(coupleIdProvider);
    if (uid == null || coupleId == null) return;
    final day = dayKey(ref.read(clockProvider)());
    final before = ref.read(gamesStateProvider).value?.adCountToday ?? 0;
    final earned = await ref
        .read(rewardedAdServiceProvider)
        .showRewarded(userId: uid, day: day);
    if (!context.mounted) return;
    if (!earned) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(l10n.adRewardMissed)));
      return;
    }
    // The reward counts only when the server has verified AdMob's callback,
    // so the app waits for the count to rise rather than recording it itself.
    final confirmed = await waitForServerReward(
      states: ref.read(gamesBackendProvider).watchGamesState(coupleId),
      before: before,
    );
    if (!context.mounted) return;
    if (confirmed == null) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(l10n.adRewardPending)));
      return;
    }
    if (isDayUnlocked(confirmed.adCountToday)) {
      Navigator.of(context).pop(true);
    }
  }
}

/// How long the app waits for the server to confirm a watched ad.
const Duration rewardConfirmWait = Duration(seconds: 30);

/// The first state in [states] whose ad count has risen above [before], or null
/// if none arrives within [wait]. Used to wait for the server's verified count.
Future<GamesState?> waitForServerReward({
  required Stream<GamesState> states,
  required int before,
  Duration wait = rewardConfirmWait,
}) async {
  final matches = await states
      .where((state) => state.adCountToday > before)
      .take(1)
      .timeout(wait, onTimeout: (sink) => sink.close())
      .toList();
  return matches.isEmpty ? null : matches.first;
}
