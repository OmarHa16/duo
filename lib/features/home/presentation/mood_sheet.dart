import 'dart:async';

import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/auth/application/session_controller.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:duo/features/home/domain/home_models.dart';
import 'package:duo/features/home/presentation/home_actions.dart';
import 'package:duo/features/home/presentation/mood_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens the sheet where the user picks their mood.
Future<void> showMoodSheet(
  BuildContext context, {
  required String coupleId,
  required String selfUid,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _MoodSheet(coupleId: coupleId, selfUid: selfUid),
  );
}

class _MoodSheet extends ConsumerWidget {
  const _MoodSheet({required this.coupleId, required this.selfUid});

  final String coupleId;
  final String selfUid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(moodsProvider).value?[selfUid]?.mood;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.moodSheetTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final mood in Mood.values)
                _MoodChip(
                  mood: mood,
                  selected: mood == current,
                  onChosen: () => unawaited(_choose(context, ref, mood)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _choose(BuildContext context, WidgetRef ref, Mood mood) async {
    final l10n = AppLocalizations.of(context);
    final saved = await runHomeAction(
      context,
      l10n,
      () => ref
          .read(duoBackendProvider)
          .setMood(coupleId: coupleId, uid: selfUid, mood: mood),
    );
    if (saved && context.mounted) Navigator.of(context).pop();
  }
}

class _MoodChip extends StatelessWidget {
  const _MoodChip({
    required this.mood,
    required this.selected,
    required this.onChosen,
  });

  final Mood mood;
  final bool selected;
  final VoidCallback onChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = moodStyle(mood);
    return ChoiceChip(
      label: Text('${style.emoji} ${moodLabel(l10n, mood)}'),
      selected: selected,
      selectedColor: style.color.withValues(alpha: 0.3),
      onSelected: (_) => onChosen(),
    );
  }
}
