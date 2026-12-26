import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:duo/features/games/application/games_providers.dart';
import 'package:duo/features/games/data/tnl_backend.dart';
import 'package:duo/features/games/domain/tnl_phase.dart';
import 'package:duo/features/games/domain/tnl_round.dart';
import 'package:duo/features/games/domain/two_truths.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Long-distance Two Truths & a Lie. One partner writes three statements and
/// the lie, the other picks it on their own phone, and the reveal shows which
/// one was the lie.
class TnlLongDistanceScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const TnlLongDistanceScreen({super.key});

  @override
  ConsumerState<TnlLongDistanceScreen> createState() =>
      _TnlLongDistanceScreenState();
}

class _TnlLongDistanceScreenState extends ConsumerState<TnlLongDistanceScreen> {
  final List<TextEditingController> _controllers = List.generate(
    twoTruthsStatementCount,
    (_) => TextEditingController(),
  );

  int? _lieIndex;
  bool _invalid = false;
  bool _busy = false;

  /// Set by "Play again" so the write form shows over a finished round.
  bool _writing = false;

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Runs a backend action, showing a refusal as a message instead of throwing.
  Future<void> _act(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await action();
    } on TnlException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_errorText(l10n, error.key))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _errorText(AppLocalizations l10n, String key) => switch (key) {
    'roundInProgress' => l10n.tnlLdErrorBusy,
    _ => l10n.tnlLdErrorGeneric,
  };

  Future<void> _submit() async {
    final statements = [for (final c in _controllers) c.text.trim()];
    final lie = _lieIndex;
    final error = validateTwoTruths(
      statements: statements,
      lieIndex: lie ?? -1,
    );
    if (error != null || lie == null) {
      setState(() => _invalid = true);
      return;
    }
    await _act(() async {
      final coupleId = ref.read(coupleIdProvider);
      final uid = ref.read(selfUidProvider);
      if (coupleId == null || uid == null) return;
      await ref
          .read(tnlBackendProvider)
          .submit(
            coupleId: coupleId,
            uid: uid,
            statements: statements,
            lieIndex: lie,
          );
      if (!mounted) return;
      for (final controller in _controllers) {
        controller.clear();
      }
      setState(() {
        _lieIndex = null;
        _invalid = false;
        _writing = false;
      });
    });
  }

  Future<void> _guess(int index) => _act(() async {
    final coupleId = ref.read(coupleIdProvider);
    final uid = ref.read(selfUidProvider);
    if (coupleId == null || uid == null) return;
    await ref
        .read(tnlBackendProvider)
        .guess(coupleId: coupleId, uid: uid, index: index);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final round = ref.watch(tnlRoundProvider).value;
    final uid = ref.watch(selfUidProvider) ?? '';
    final phase = _writing
        ? TnlPhase.write
        : tnlPhaseFor(round: round, uid: uid);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.twoTruthsTitle)),
      body: TimeGradientBackground(child: _bodyFor(l10n, phase, round, uid)),
    );
  }

  Widget _bodyFor(
    AppLocalizations l10n,
    TnlPhase phase,
    TnlRound? round,
    String uid,
  ) {
    if (round == null) return _writeView(l10n);
    return switch (phase) {
      TnlPhase.write => _writeView(l10n),
      TnlPhase.waitingForGuess => _Message(text: l10n.tnlLdWaitingGuess),
      TnlPhase.guess => _guessView(l10n, round),
      TnlPhase.reveal => _revealView(
        l10n,
        round,
        isWriter: round.writerUid == uid,
      ),
    };
  }

  Widget _writeView(AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          l10n.twoTruthsWriteTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < _controllers.length; i++) ...[
          TextField(
            controller: _controllers[i],
            onChanged: (_) {
              if (_invalid) setState(() => _invalid = false);
            },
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
            for (var i = 0; i < _controllers.length; i++)
              ChoiceChip(
                label: Text('${i + 1}'),
                selected: _lieIndex == i,
                onSelected: (_) => setState(() {
                  _lieIndex = i;
                  _invalid = false;
                }),
              ),
          ],
        ),
        if (_invalid) ...[
          const SizedBox(height: 16),
          Text(
            l10n.twoTruthsError,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 24),
        DuoButton(
          label: l10n.twoTruthsSubmit,
          onPressed: _busy ? null : _submit,
        ),
      ],
    );
  }

  Widget _guessView(AppLocalizations l10n, TnlRound round) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          l10n.twoTruthsGuessTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < round.statements.length; i++) ...[
          DuoCard(
            semanticLabel: round.statements[i],
            onTap: _busy ? null : () => _guess(i),
            child: Text(round.statements[i]),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _revealView(
    AppLocalizations l10n,
    TnlRound round, {
    required bool isWriter,
  }) {
    final lie = round.lieIndex;
    final headline = isWriter
        ? (round.isCorrect ? l10n.tnlLdWriterCaught : l10n.tnlLdWriterMissed)
        : (round.isCorrect
              ? l10n.twoTruthsRightGuess
              : l10n.twoTruthsWrongGuess);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(headline, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        if (lie != null) Text(l10n.twoTruthsRevealLie(lie + 1)),
        const SizedBox(height: 16),
        for (final statement in round.statements) ...[
          DuoCard(child: Text(statement)),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 16),
        DuoButton(
          label: l10n.gamesPlayAgain,
          onPressed: () => setState(() => _writing = true),
        ),
        TextButton(
          onPressed: () => context.pop(),
          child: Text(l10n.gamesBackToHub),
        ),
      ],
    );
  }
}

/// A single centered message, used while the partner takes their turn.
class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: DuoCard(child: Text(text, textAlign: TextAlign.center)),
      ),
    );
  }
}
