import 'package:duo/core/config/clock.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/features/ads/application/rewarded_ad_provider.dart';
import 'package:duo/features/games/application/games_providers.dart';
import 'package:duo/features/games/domain/game_state.dart';
import 'package:duo/features/games/domain/round_access.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:duo/features/home/presentation/home_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    final scheme = Theme.of(context).colorScheme;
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
          const SizedBox(height: 12),
          Text(
            l10n.gamesAdDevNote,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          OutlinedButton(onPressed: null, child: Text(l10n.gamesUpgrade)),
          const SizedBox(height: 4),
          Text(
            l10n.gamesUpgradeSoon,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Future<void> _watchAd(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final coupleId = ref.read(coupleIdProvider);
    if (coupleId == null) return;
    final day = dayKey(ref.read(clockProvider)());
    final earned = await ref.read(rewardedAdServiceProvider).showRewarded();
    if (!context.mounted) return;
    if (!earned) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(l10n.adRewardMissed)));
      return;
    }
    final count = await _recordAd(context, l10n, ref, coupleId, day);
    if (count != null && isDayUnlocked(count) && context.mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<int?> _recordAd(
    BuildContext context,
    AppLocalizations l10n,
    WidgetRef ref,
    String coupleId,
    String day,
  ) async {
    int? count;
    final saved = await runHomeAction(context, l10n, () async {
      count = await ref
          .read(gamesBackendProvider)
          .recordRewardedAd(coupleId: coupleId, day: day);
    });
    return saved ? count : null;
  }
}
