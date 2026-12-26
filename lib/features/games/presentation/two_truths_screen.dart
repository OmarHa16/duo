import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:duo/features/games/domain/two_truths.dart';
import 'package:duo/features/games/presentation/pass_phone_view.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Where the one-phone game is.
enum _Phase { write, handoff, guess, reveal }

/// Two Truths & a Lie, played on one phone. The writer hides the lie, the
/// phone is handed over, and the guesser picks it.
class TwoTruthsScreen extends StatefulWidget {
  /// Creates the screen.
  const TwoTruthsScreen({super.key});

  @override
  State<TwoTruthsScreen> createState() => _TwoTruthsScreenState();
}

class _TwoTruthsScreenState extends State<TwoTruthsScreen> {
  final List<TextEditingController> _controllers = List.generate(
    twoTruthsStatementCount,
    (_) => TextEditingController(),
  );

  _Phase _phase = _Phase.write;
  int? _lieIndex;
  bool _invalid = false;
  TwoTruthsSubmission? _submission;
  int? _guessIndex;

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final statements = [for (final c in _controllers) c.text.trim()];
    final error = validateTwoTruths(
      statements: statements,
      lieIndex: _lieIndex ?? -1,
    );
    if (error != null) {
      setState(() => _invalid = true);
      return;
    }
    setState(() {
      _submission = TwoTruthsSubmission(
        statements: statements,
        lieIndex: _lieIndex!,
      );
      _invalid = false;
      _phase = _Phase.handoff;
    });
  }

  void _guess(int index) {
    setState(() {
      _guessIndex = index;
      _phase = _Phase.reveal;
    });
  }

  void _playAgain() {
    for (final controller in _controllers) {
      controller.clear();
    }
    setState(() {
      _lieIndex = null;
      _submission = null;
      _guessIndex = null;
      _phase = _Phase.write;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.twoTruthsTitle)),
      body: TimeGradientBackground(
        child: switch (_phase) {
          _Phase.write => _WriteView(
            l10n: l10n,
            controllers: _controllers,
            lieIndex: _lieIndex,
            invalid: _invalid,
            onLieChanged: (index) => setState(() {
              _lieIndex = index;
              _invalid = false;
            }),
            onEdited: () {
              if (_invalid) setState(() => _invalid = false);
            },
            onSubmit: _submit,
          ),
          _Phase.handoff => PassPhoneView(
            onReady: () => setState(() => _phase = _Phase.guess),
          ),
          _Phase.guess => _GuessView(
            l10n: l10n,
            statements: _submission!.statements,
            onGuess: _guess,
          ),
          _Phase.reveal => _RevealView(
            l10n: l10n,
            submission: _submission!,
            guess: _guessIndex!,
            onPlayAgain: _playAgain,
            onBack: () => context.pop(),
          ),
        },
      ),
    );
  }
}

class _WriteView extends StatelessWidget {
  const _WriteView({
    required this.l10n,
    required this.controllers,
    required this.lieIndex,
    required this.invalid,
    required this.onLieChanged,
    required this.onEdited,
    required this.onSubmit,
  });

  final AppLocalizations l10n;
  final List<TextEditingController> controllers;
  final int? lieIndex;
  final bool invalid;
  final ValueChanged<int> onLieChanged;

  /// Called when a statement changes, so a stale error can clear.
  final VoidCallback onEdited;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          l10n.twoTruthsWriteTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < controllers.length; i++) ...[
          TextField(
            controller: controllers[i],
            onChanged: (_) => onEdited(),
            decoration: InputDecoration(
              labelText: l10n.twoTruthsStatementLabel(i + 1),
            ),
            maxLength: twoTruthsStoryMaxLength,
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 8),
        Text(l10n.twoTruthsLieLabel),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          children: [
            for (var i = 0; i < controllers.length; i++)
              ChoiceChip(
                label: Text('${i + 1}'),
                selected: lieIndex == i,
                onSelected: (_) => onLieChanged(i),
              ),
          ],
        ),
        if (invalid) ...[
          const SizedBox(height: 16),
          Text(
            l10n.twoTruthsError,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 24),
        DuoButton(label: l10n.twoTruthsSubmit, onPressed: onSubmit),
      ],
    );
  }
}

class _GuessView extends StatelessWidget {
  const _GuessView({
    required this.l10n,
    required this.statements,
    required this.onGuess,
  });

  final AppLocalizations l10n;
  final List<String> statements;
  final ValueChanged<int> onGuess;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          l10n.twoTruthsGuessTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < statements.length; i++) ...[
          DuoCard(
            semanticLabel: statements[i],
            onTap: () => onGuess(i),
            child: Text(statements[i]),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _RevealView extends StatelessWidget {
  const _RevealView({
    required this.l10n,
    required this.submission,
    required this.guess,
    required this.onPlayAgain,
    required this.onBack,
  });

  final AppLocalizations l10n;
  final TwoTruthsSubmission submission;
  final int guess;
  final VoidCallback onPlayAgain;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final correct = isTwoTruthsGuessCorrect(submission, guess);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          correct ? l10n.twoTruthsRightGuess : l10n.twoTruthsWrongGuess,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        Text(l10n.twoTruthsRevealLie(submission.lieIndex + 1)),
        const SizedBox(height: 16),
        for (final statement in submission.statements) ...[
          DuoCard(child: Text(statement)),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 16),
        DuoButton(label: l10n.gamesPlayAgain, onPressed: onPlayAgain),
        TextButton(onPressed: onBack, child: Text(l10n.gamesBackToHub)),
      ],
    );
  }
}
