import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/features/games/domain/same_brain.dart';
import 'package:duo/features/games/domain/same_brain_question.dart';
import 'package:flutter/material.dart';

/// Shows both partners' answers to one question and whether they matched.
class SameBrainRevealCard extends StatelessWidget {
  /// Creates the reveal for [question]. [myPick] and [partnerPick] are option
  /// indices, or null when that partner timed out.
  const SameBrainRevealCard({
    required this.question,
    required this.number,
    required this.total,
    required this.myPick,
    required this.partnerPick,
    required this.onNext,
    super.key,
  });

  /// The question that was answered.
  final SameBrainQuestion question;

  /// One-based position in the round.
  final int number;

  /// Questions in the round.
  final int total;

  /// This player's pick, or null for a timeout.
  final int? myPick;

  /// The partner's pick, or null for a timeout.
  final int? partnerPick;

  /// Moves on to the next question.
  final VoidCallback onNext;

  String _label(int? pick) => pick == null ? '—' : question.options[pick];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final matched = isSameBrainMatch(myPick, partnerPick);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.sameBrainQuestionOf(number, total),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        DuoCard(child: Text(question.question, textAlign: TextAlign.center)),
        const SizedBox(height: 16),
        DuoCard(child: Text(_label(myPick), textAlign: TextAlign.center)),
        const SizedBox(height: 8),
        DuoCard(child: Text(_label(partnerPick), textAlign: TextAlign.center)),
        const SizedBox(height: 16),
        Text(
          matched ? l10n.sameBrainMatch : l10n.sameBrainMismatch,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        DuoButton(label: l10n.sameBrainNext, onPressed: onNext),
      ],
    );
  }
}
