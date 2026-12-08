import 'dart:async';

import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:duo/features/home/domain/home_models.dart';
import 'package:duo/features/home/presentation/home_formatting.dart';
import 'package:duo/features/home/presentation/home_skeleton.dart';
import 'package:duo/features/home/presentation/mood_sheet.dart';
import 'package:duo/features/home/presentation/mood_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shows the partner's current mood and lets the user update their own
/// (spec §2.3).
class MoodCard extends ConsumerWidget {
  /// Creates the card.
  const MoodCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final coupleId = ref.watch(coupleIdProvider);
    final selfUid = ref.watch(selfUidProvider);
    final partnerUid = ref.watch(partnerUidProvider);
    final partnerName = partnerDisplayName(
      l10n,
      ref.watch(partnerProfileProvider).value,
    );
    final moods = ref.watch(moodsProvider);
    if (coupleId == null || selfUid == null) return const SizedBox.shrink();

    return moods.when(
      loading: () => const HomeSkeletonCard(),
      error: (_, _) => HomeErrorCard(message: l10n.homeLoadError),
      data: (byUid) {
        final entry = partnerUid == null ? null : byUid[partnerUid];
        return DuoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.moodCardTitle(partnerName),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              if (entry == null)
                _MutedText(l10n.moodNotShared)
              else
                _MoodDisplay(entry: entry),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => unawaited(
                    showMoodSheet(
                      context,
                      coupleId: coupleId,
                      selfUid: selfUid,
                    ),
                  ),
                  child: Text(l10n.moodUpdateMine),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MoodDisplay extends StatelessWidget {
  const _MoodDisplay({required this.entry});

  final MoodEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = moodStyle(entry.mood);
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(style.emoji, style: const TextStyle(fontSize: 40)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: style.color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  moodLabel(l10n, entry.mood),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: style.color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              _MutedText(updatedText(l10n, entry.updatedAt, DateTime.now())),
            ],
          ),
        ),
      ],
    );
  }
}

class _MutedText extends StatelessWidget {
  const _MutedText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
  }
}
