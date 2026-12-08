import 'dart:async';

import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/features/auth/application/session_controller.dart';
import 'package:duo/features/home/domain/home_models.dart';
import 'package:duo/features/home/presentation/home_actions.dart';
import 'package:duo/features/home/presentation/mood_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens the sheet where the user sets their own affection level.
Future<void> showAffectionSheet(
  BuildContext context, {
  required String coupleId,
  required String selfUid,
  int? current,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) =>
        _AffectionSheet(coupleId: coupleId, selfUid: selfUid, current: current),
  );
}

class _AffectionSheet extends ConsumerStatefulWidget {
  const _AffectionSheet({
    required this.coupleId,
    required this.selfUid,
    this.current,
  });

  final String coupleId;
  final String selfUid;
  final int? current;

  @override
  ConsumerState<_AffectionSheet> createState() => _AffectionSheetState();
}

class _AffectionSheetState extends ConsumerState<_AffectionSheet> {
  static const int _defaultLevel = 3;

  late double _level = (widget.current ?? _defaultLevel).toDouble();

  Future<void> _save(AppLocalizations l10n) async {
    final saved = await runHomeAction(
      context,
      l10n,
      () => ref
          .read(duoBackendProvider)
          .setAffection(
            coupleId: widget.coupleId,
            uid: widget.selfUid,
            level: _level.round(),
          ),
    );
    if (saved && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final level = _level.round();
    final color = affectionColor(level);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.affectionSheetTitle, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 16),
          Slider(
            value: _level,
            min: affectionMinLevel.toDouble(),
            max: affectionMaxLevel.toDouble(),
            divisions: affectionMaxLevel - affectionMinLevel,
            activeColor: color,
            onChanged: (value) => setState(() => _level = value),
          ),
          Text(
            affectionLabel(l10n, level),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(color: color),
          ),
          const SizedBox(height: 20),
          DuoButton(
            label: l10n.affectionSave,
            onPressed: () => unawaited(_save(l10n)),
          ),
        ],
      ),
    );
  }
}
