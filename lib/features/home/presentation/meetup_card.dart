import 'dart:async';

import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/theme/duo_colors.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/features/auth/application/session_controller.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:duo/features/home/domain/countdown.dart';
import 'package:duo/features/home/domain/home_models.dart';
import 'package:duo/features/home/presentation/home_actions.dart';
import 'package:duo/features/home/presentation/home_formatting.dart';
import 'package:duo/features/home/presentation/home_skeleton.dart';
import 'package:duo/features/home/presentation/meetup_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The meetup card: suggest a time, agree to the partner's, or count down to
/// the agreed meetup (spec §2.3).
class MeetupCard extends ConsumerWidget {
  /// Creates the card.
  const MeetupCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final coupleId = ref.watch(coupleIdProvider);
    final selfUid = ref.watch(selfUidProvider);
    final couple = ref.watch(coupleProvider);
    return couple.when(
      loading: () => const HomeSkeletonCard(),
      error: (_, _) => HomeErrorCard(message: l10n.homeLoadError),
      data: (doc) {
        if (doc == null || coupleId == null || selfUid == null) {
          return const SizedBox.shrink();
        }
        return _MeetupContent(
          coupleId: coupleId,
          selfUid: selfUid,
          meetup: doc.meetup,
        );
      },
    );
  }
}

class _MeetupContent extends ConsumerWidget {
  const _MeetupContent({
    required this.coupleId,
    required this.selfUid,
    required this.meetup,
  });

  final String coupleId;
  final String selfUid;
  final Meetup meetup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final partnerName = partnerDisplayName(
      l10n,
      ref.watch(partnerProfileProvider).value,
    );
    final locale = Localizations.localeOf(context).toLanguageTag();
    final when = meetup.dateTime;
    final whenLine = when == null
        ? ''
        : l10n.homeMeetupWhen(
            formatMeetupTime(locale, when),
            meetup.locationLabel,
          );

    void openSheet() => unawaited(
      showMeetupSheet(context, coupleId: coupleId, selfUid: selfUid),
    );

    final now = ref.watch(clockProvider)();
    final isStale = when != null && isMeetupStale(at: when, now: now);

    final body = switch (meetup.status) {
      // A meetup long past is no longer "now": invite a new one instead.
      MeetupStatus.agreed when isStale => [
        Text(l10n.homeMeetupEmpty, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 16),
        DuoButton(label: l10n.homeMeetupSuggest, onPressed: openSheet),
      ],
      MeetupStatus.none => [
        Text(l10n.homeMeetupEmpty, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 16),
        DuoButton(label: l10n.homeMeetupSuggest, onPressed: openSheet),
      ],
      MeetupStatus.proposed when meetup.proposedBy == selfUid => [
        Text(
          l10n.homeMeetupWaiting(partnerName),
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 8),
        Text(whenLine, style: TextStyle(color: muted)),
        TextButton(onPressed: openSheet, child: Text(l10n.homeMeetupChange)),
      ],
      MeetupStatus.proposed => [
        Text(
          l10n.homeMeetupIncoming(partnerName),
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 8),
        Text(whenLine, style: TextStyle(color: muted)),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            DuoButton(
              label: l10n.homeMeetupAgree,
              onPressed: () => unawaited(
                runHomeAction(
                  context,
                  l10n,
                  () => ref
                      .read(duoBackendProvider)
                      .agreeMeetup(coupleId: coupleId, uid: selfUid),
                ),
              ),
            ),
            OutlinedButton(
              onPressed: openSheet,
              child: Text(l10n.homeMeetupSuggestAnother),
            ),
          ],
        ),
      ],
      MeetupStatus.agreed => [
        _CountdownView(target: when ?? DateTime.now()),
        const SizedBox(height: 12),
        Text(whenLine, style: TextStyle(color: muted)),
        TextButton(onPressed: openSheet, child: Text(l10n.homeMeetupChange)),
      ],
    };

    return DuoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.homeMeetupTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          ...body,
        ],
      ),
    );
  }
}

/// Live countdown to [target], refreshed every second (spec §2.3).
class _CountdownView extends StatefulWidget {
  const _CountdownView({required this.target});

  final DateTime target;

  @override
  State<_CountdownView> createState() => _CountdownViewState();
}

class _CountdownViewState extends State<_CountdownView> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (widget.target.isBefore(_now)) {
      return Text(l10n.homeMeetupNow, style: theme.textTheme.headlineSmall);
    }
    final parts = countdownParts(widget.target.difference(_now));
    final figures = TextStyle(
      fontFeatures: const [FontFeature.tabularFigures()],
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: theme.colorScheme.onSurface,
    );
    final labels = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _CountdownUnit(
          value: parts.days,
          label: l10n.countdownDays,
          figures: figures,
          labels: labels,
        ),
        _CountdownUnit(
          value: parts.hours,
          label: l10n.countdownHours,
          figures: figures,
          labels: labels,
        ),
        _CountdownUnit(
          value: parts.minutes,
          label: l10n.countdownMinutes,
          figures: figures,
          labels: labels,
        ),
        _CountdownUnit(
          value: parts.seconds,
          label: l10n.countdownSeconds,
          figures: figures,
          labels: labels,
        ),
        const Icon(Icons.favorite, color: DuoColors.secondary)
            .animate(onPlay: (controller) => controller.repeat(reverse: true))
            .scale(
              begin: const Offset(0.9, 0.9),
              end: const Offset(1.1, 1.1),
              duration: 800.ms,
            ),
      ],
    );
  }
}

class _CountdownUnit extends StatelessWidget {
  const _CountdownUnit({
    required this.value,
    required this.label,
    required this.figures,
    required this.labels,
  });

  final int value;
  final String label;
  final TextStyle figures;
  final TextStyle? labels;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value.toString().padLeft(2, '0'), style: figures),
        Text(label, style: labels),
      ],
    );
  }
}
