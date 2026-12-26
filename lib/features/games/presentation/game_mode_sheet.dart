import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/features/games/domain/game_mode.dart';
import 'package:duo/features/games/domain/game_state.dart';
import 'package:flutter/material.dart';

/// Asks how the couple is playing [game]. Resolves to the chosen mode, or null
/// if the sheet is closed.
Future<GameMode?> showGameModeSheet(BuildContext context, GameId game) {
  return showModalBottomSheet<GameMode>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _GameModeSheet(game: game),
  );
}

class _GameModeSheet extends StatelessWidget {
  const _GameModeSheet({required this.game});

  final GameId game;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final modes = gameModesFor(game);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.gamesModeTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          for (final mode in modes) ...[
            _ModeOption(game: game, mode: mode),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({required this.game, required this.mode});

  final GameId game;
  final GameMode mode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ready = isGameModeReady(game, mode);
    final (label, body) = switch (mode) {
      GameMode.together => (l10n.gamesModeTogether, l10n.gamesModeTogetherBody),
      GameMode.longDistance => (
        l10n.gamesModeLongDistance,
        l10n.gamesModeLongBody,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(body),
        const SizedBox(height: 8),
        DuoButton(
          label: ready ? label : '$label · ${l10n.gamesModeComingSoon}',
          onPressed: ready ? () => Navigator.of(context).pop(mode) : null,
        ),
      ],
    );
  }
}
