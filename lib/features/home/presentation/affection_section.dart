import 'dart:async';

import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/features/auth/application/session_controller.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:duo/features/home/domain/home_models.dart';
import 'package:duo/features/home/presentation/affection_sheet.dart';
import 'package:duo/features/home/presentation/home_actions.dart';
import 'package:duo/features/home/presentation/home_formatting.dart';
import 'package:duo/features/home/presentation/home_skeleton.dart';
import 'package:duo/features/home/presentation/mood_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The affection card, or a banner when either partner has hidden it. The
/// setting is mutual: hidden for both when either one hides it (spec §2.3).
class AffectionSection extends ConsumerWidget {
  /// Creates the section.
  const AffectionSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selfUid = ref.watch(selfUidProvider);
    final selfHidden =
        ref.watch(selfProfileProvider).value?.hideAffectionCard ?? false;
    final partner = ref.watch(partnerProfileProvider).value;
    final partnerHidden = partner?.hideAffectionCard ?? false;
    if (selfUid == null) return const SizedBox.shrink();
    if (selfHidden || partnerHidden) {
      return _HiddenBanner(
        selfUid: selfUid,
        hiddenByMe: selfHidden,
        partnerName: partnerDisplayName(AppLocalizations.of(context), partner),
      );
    }
    return const AffectionCard();
  }
}

class _HiddenBanner extends ConsumerWidget {
  const _HiddenBanner({
    required this.selfUid,
    required this.hiddenByMe,
    required this.partnerName,
  });

  final String selfUid;
  final bool hiddenByMe;
  final String partnerName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return DuoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hiddenByMe
                ? l10n.affectionHiddenByMe
                : l10n.affectionHiddenByPartner(partnerName),
          ),
          if (hiddenByMe)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => unawaited(
                  runHomeAction(
                    context,
                    l10n,
                    () => ref
                        .read(duoBackendProvider)
                        .setAffectionCardHidden(uid: selfUid, hidden: false),
                  ),
                ),
                child: Text(l10n.affectionShow),
              ),
            ),
        ],
      ),
    );
  }
}

/// The partner's current affection level, with a control to change ours.
class AffectionCard extends ConsumerWidget {
  /// Creates the card.
  const AffectionCard({super.key});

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
    final levels = ref.watch(affectionProvider);
    if (coupleId == null || selfUid == null) return const SizedBox.shrink();

    return levels.when(
      loading: () => const HomeSkeletonCard(),
      error: (_, _) => HomeErrorCard(message: l10n.homeLoadError),
      data: (byUid) {
        final partnerEntry = partnerUid == null ? null : byUid[partnerUid];
        final mine = byUid[selfUid];
        return DuoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.affectionCardTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.affectionHide,
                    icon: const Icon(Icons.visibility_off_outlined),
                    onPressed: () => unawaited(
                      runHomeAction(
                        context,
                        l10n,
                        () => ref
                            .read(duoBackendProvider)
                            .setAffectionCardHidden(uid: selfUid, hidden: true),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (partnerEntry == null)
                Text(
                  l10n.moodNotShared,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                )
              else
                _PartnerLevel(name: partnerName, entry: partnerEntry),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => unawaited(
                    showAffectionSheet(
                      context,
                      coupleId: coupleId,
                      selfUid: selfUid,
                      current: mine?.level,
                    ),
                  ),
                  child: Text(l10n.affectionUpdateMine),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PartnerLevel extends StatelessWidget {
  const _PartnerLevel({required this.name, required this.entry});

  final String name;
  final AffectionEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = affectionColor(entry.level);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.affectionCardPartner(name), style: theme.textTheme.bodyLarge),
        // Read-only: the partner sets this, so the slider shows it without
        // letting the user move it.
        Slider(
          value: entry.level.toDouble(),
          min: affectionMinLevel.toDouble(),
          max: affectionMaxLevel.toDouble(),
          divisions: affectionMaxLevel - affectionMinLevel,
          activeColor: color,
          onChanged: null,
        ),
        Text(
          affectionLabel(l10n, entry.level),
          style: theme.textTheme.titleSmall?.copyWith(color: color),
        ),
        Text(
          updatedText(l10n, entry.updatedAt, DateTime.now()),
          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
