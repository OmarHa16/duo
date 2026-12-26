import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:duo/features/games/domain/game_state.dart';
import 'package:flutter/material.dart';

/// The rules of one game, read before playing. It never starts a round.
class HowToPlayScreen extends StatelessWidget {
  /// Creates the guide for [game].
  const HowToPlayScreen({required this.game, super.key});

  /// The game being explained.
  final GameId game;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final (title, goal, steps) = _contentFor(l10n, game);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: TimeGradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text(goal, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 20),
              for (var i = 0; i < steps.length; i++) ...[
                DuoCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: scheme.primaryContainer,
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(color: scheme.onPrimaryContainer),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          steps[i],
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 12),
              DuoButton(
                label: l10n.gamesBackToHub,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The title, goal and three steps for [game], in the active language.
(String, String, List<String>) _contentFor(AppLocalizations l10n, GameId game) {
  return switch (game) {
    GameId.guessMyDay => (
      l10n.gamesGuessTitle,
      l10n.howToGuessGoal,
      [l10n.howToGuessStep1, l10n.howToGuessStep2, l10n.howToGuessStep3],
    ),
    GameId.wouldYouRather => (
      l10n.gamesWyrTitle,
      l10n.howToWyrGoal,
      [l10n.howToWyrStep1, l10n.howToWyrStep2, l10n.howToWyrStep3],
    ),
    GameId.twoTruths => (
      l10n.twoTruthsTitle,
      l10n.howToTwoTruthsGoal,
      [
        l10n.howToTwoTruthsStep1,
        l10n.howToTwoTruthsStep2,
        l10n.howToTwoTruthsStep3,
      ],
    ),
    GameId.storyBuilder => (
      l10n.storyBuilderTitle,
      l10n.howToStoryGoal,
      [l10n.howToStoryStep1, l10n.howToStoryStep2, l10n.howToStoryStep3],
    ),
    GameId.sameBrain => (
      l10n.sameBrainTitle,
      l10n.howToSameGoal,
      [l10n.howToSameStep1, l10n.howToSameStep2, l10n.howToSameStep3],
    ),
  };
}
