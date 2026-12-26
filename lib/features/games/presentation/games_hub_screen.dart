import 'dart:async';

import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/router/app_router.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:duo/features/games/application/games_providers.dart';
import 'package:duo/features/games/domain/game_mode.dart';
import 'package:duo/features/games/domain/game_state.dart';
import 'package:duo/features/games/domain/round_access.dart';
import 'package:duo/features/games/presentation/game_mode_sheet.dart';
import 'package:duo/features/games/presentation/play_request.dart';
import 'package:duo/features/settings/presentation/profile_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The games hub (spec §2.5): all five games, each with its own card.
class GamesHubScreen extends ConsumerWidget {
  /// Creates the hub.
  const GamesHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(gamesStateProvider).value ?? const GamesState();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.gamesTitle),
        actions: const [ProfileAvatarAction()],
      ),
      body: TimeGradientBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _PlayableGameCard(
              game: GameId.guessMyDay,
              title: l10n.gamesGuessTitle,
              blurb: l10n.gamesGuessBlurb,
              icon: Icons.quiz_outlined,
              access: state.accessFor(GameId.guessMyDay),
              route: AppRoutes.guessMyDay,
            ),
            const SizedBox(height: 16),
            _PlayableGameCard(
              game: GameId.wouldYouRather,
              title: l10n.gamesWyrTitle,
              blurb: l10n.gamesWyrBlurb,
              icon: Icons.compare_arrows,
              access: state.accessFor(GameId.wouldYouRather),
              route: AppRoutes.wouldYouRather,
            ),
            const SizedBox(height: 16),
            _PlayableGameCard(
              game: GameId.twoTruths,
              title: l10n.twoTruthsTitle,
              blurb: l10n.twoTruthsBlurb,
              icon: Icons.psychology_alt_outlined,
              access: state.accessFor(GameId.twoTruths),
              route: AppRoutes.twoTruths,
            ),
            const SizedBox(height: 16),
            _PlayableGameCard(
              game: GameId.storyBuilder,
              title: l10n.storyBuilderTitle,
              blurb: l10n.storyBuilderBlurb,
              icon: Icons.auto_stories_outlined,
              access: state.accessFor(GameId.storyBuilder),
              route: AppRoutes.storyBuilder,
            ),
            const SizedBox(height: 16),
            _PlayableGameCard(
              game: GameId.sameBrain,
              title: l10n.sameBrainTitle,
              blurb: l10n.sameBrainBlurb,
              icon: Icons.sync_alt,
              access: state.accessFor(GameId.sameBrain),
              route: AppRoutes.sameBrain,
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayableGameCard extends ConsumerWidget {
  const _PlayableGameCard({
    required this.game,
    required this.title,
    required this.blurb,
    required this.icon,
    required this.access,
    required this.route,
  });

  final GameId game;
  final String title;
  final String blurb;
  final IconData icon;
  final RoundAccess access;
  final String route;

  Future<void> _play(BuildContext context, WidgetRef ref) async {
    final mode = await showGameModeSheet(context, game);
    if (mode == null || !context.mounted) return;
    final ready = await requestGameRound(context, ref, game);
    if (!ready || !context.mounted) return;
    final path = mode == GameMode.longDistance ? '$route?mode=long' : route;
    await context.push(path);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = switch (access) {
      RoundAccess.free => l10n.gamesFreeRoundLeft,
      RoundAccess.needsUnlock => l10n.gamesLocked,
      RoundAccess.unlockedToday || RoundAccess.premium => l10n.gamesPlay,
    };
    final scheme = Theme.of(context).colorScheme;

    return DuoCard(
      semanticLabel: title,
      onTap: () => unawaited(_play(context, ref)),
      child: Row(
        children: [
          Icon(icon, size: 36, color: scheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(blurb),
                const SizedBox(height: 8),
                Text(
                  status,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: scheme.secondary),
                ),
              ],
            ),
          ),
          // Separate from the card's tap target, so reading the rules never
          // starts a round.
          IconButton(
            tooltip: l10n.gamesHowTo,
            icon: const Icon(Icons.help_outline),
            onPressed: () => context.push(AppRoutes.howToPlayFor(game)),
          ),
        ],
      ),
    );
  }
}
