import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:flutter/material.dart';

/// Shown where a feature needs a partner, such as the games, the map and the
/// AI helper, until the user has paired. One clear action leads to pairing.
class PairRequiredView extends StatelessWidget {
  /// Creates the view. [title] names what is locked, [onPair] opens pairing.
  const PairRequiredView({
    required this.title,
    required this.onPair,
    super.key,
  });

  /// Short heading, for example "Pair first to play together".
  final String title;

  /// Opens the pairing screen.
  final VoidCallback onPair;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return TimeGradientBackground(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.favorite_outline,
                size: 56,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.pairCardBody,
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              DuoButton(label: l10n.pairCardAction, onPressed: onPair),
            ],
          ),
        ),
      ),
    );
  }
}
