import 'dart:async';

import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/features/games/domain/same_brain.dart';
import 'package:duo/features/games/domain/same_brain_question.dart';
import 'package:flutter/material.dart';

/// One rapid-fire question: two options and a countdown. Reports a pick, or a
/// timeout once the countdown reaches zero.
class SameBrainQuestionCard extends StatefulWidget {
  /// Creates the card for [question], shown as question [number] of [total].
  const SameBrainQuestionCard({
    required this.question,
    required this.number,
    required this.total,
    required this.onPick,
    required this.onTimeout,
    super.key,
  });

  /// The question and its two options.
  final SameBrainQuestion question;

  /// One-based position in the round, for display.
  final int number;

  /// Questions in the round, for display.
  final int total;

  /// Called with 0 or 1 when the player taps an option.
  final ValueChanged<int> onPick;

  /// Called once when the countdown runs out.
  final VoidCallback onTimeout;

  @override
  State<SameBrainQuestionCard> createState() => _SameBrainQuestionCardState();
}

class _SameBrainQuestionCardState extends State<SameBrainQuestionCard> {
  Timer? _timer;
  int _secondsLeft = sameBrainSecondsPerQuestion;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick(Timer timer) {
    if (!mounted) return;
    if (_secondsLeft <= 1) {
      timer.cancel();
      setState(() => _secondsLeft = 0);
      widget.onTimeout();
      return;
    }
    setState(() => _secondsLeft--);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final options = widget.question.options;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.sameBrainQuestionOf(widget.number, widget.total),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: _secondsLeft / sameBrainSecondsPerQuestion,
        ),
        const SizedBox(height: 4),
        Text(
          l10n.sameBrainSecondsLeft(_secondsLeft),
          textAlign: TextAlign.end,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        DuoCard(
          child: Text(widget.question.question, textAlign: TextAlign.center),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < options.length; i++) ...[
          DuoCard(
            semanticLabel: options[i],
            onTap: () => widget.onPick(i),
            child: Text(options[i], textAlign: TextAlign.center),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
