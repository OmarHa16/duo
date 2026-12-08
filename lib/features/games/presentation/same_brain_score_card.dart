import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// The shareable Same Brain score card. Wrapped in a [RepaintBoundary] keyed
/// by [cardKey] so the share helper can capture it as a PNG.
class SameBrainScoreCard extends StatelessWidget {
  /// Creates the card showing [percent] under [cardKey].
  const SameBrainScoreCard({
    required this.percent,
    required this.cardKey,
    super.key,
  });

  /// The Same Brain percent, 0 to 100.
  final int percent;

  /// Key for the capture boundary.
  final GlobalKey cardKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return RepaintBoundary(
      key: cardKey,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [scheme.primary, scheme.secondary]),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.sameBrainTitle,
                style: TextStyle(color: scheme.onPrimary, fontSize: 18),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.sameBrainScorePercent(percent),
                style: TextStyle(
                  color: scheme.onPrimary,
                  fontSize: 40,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.sameBrainCardCaption,
                style: TextStyle(color: scheme.onPrimary, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
