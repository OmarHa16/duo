import 'dart:async';
import 'dart:math';

import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:duo/features/games/application/games_providers.dart';
import 'package:duo/features/games/data/guess_round_backend.dart';
import 'package:duo/features/games/domain/game_content.dart';
import 'package:duo/features/games/domain/guess_round.dart';
import 'package:duo/features/games/presentation/guess_my_day_screen.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The long-distance Guess My Day page: loads the question bank, then shows
/// [GuessLongDistanceView]. The games router opens this for `?mode=long`.
class GuessLongDistanceScreen extends ConsumerWidget {
  /// Creates the page.
  const GuessLongDistanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final content = ref.watch(gamesContentProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.gamesGuessTitle)),
      body: content.when(
        data: (bank) => GuessLongDistanceView(pool: bank.guessQuestions),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.homeLoadError)),
      ),
    );
  }
}

/// Long-distance Guess My Day: each partner plays on their own phone. The
/// inviter answers five questions; the partner guesses them. Who does what,
/// and when, is decided by [guessPhaseFor] from the shared round.
class GuessLongDistanceView extends ConsumerStatefulWidget {
  /// Creates the view over the question [pool]. [random] picks the round's
  /// questions and can be injected in tests.
  const GuessLongDistanceView({required this.pool, this.random, super.key});

  /// Every Guess My Day question in the active language.
  final List<GuessQuestion> pool;

  /// Source of randomness for picking a round's questions.
  final Random? random;

  @override
  ConsumerState<GuessLongDistanceView> createState() =>
      _GuessLongDistanceViewState();
}

class _GuessLongDistanceViewState extends ConsumerState<GuessLongDistanceView> {
  /// Values entered so far for the current answer or guess set.
  final List<int> _entered = [];

  /// Whether a callable is in flight, so taps cannot send twice.
  bool _busy = false;

  Random get _random => widget.random ?? Random();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final round = ref.watch(guessRoundProvider);
    return TimeGradientBackground(
      child: round.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.gamesLdError)),
        data: (current) => _body(l10n, current),
      ),
    );
  }

  Widget _body(AppLocalizations l10n, GuessRound? round) {
    final uid = ref.watch(selfUidProvider);
    final coupleId = ref.watch(coupleIdProvider);
    if (uid == null || coupleId == null) return const SizedBox.shrink();

    final phase = guessPhaseFor(round: round, uid: uid);
    final children = switch (phase) {
      GuessPhase.idle => _inviteChildren(l10n),
      GuessPhase.waitingForJoin => _note(l10n.gamesLdWaitJoin),
      GuessPhase.joinInvite => _joinChildren(l10n),
      GuessPhase.answering => _questionChildren(l10n, round!, guessing: false),
      GuessPhase.waitingForGuesses => _note(l10n.gamesLdWaitGuess),
      GuessPhase.waitingForAnswers => _note(l10n.gamesLdWaitAnswers),
      GuessPhase.guessing => _questionChildren(l10n, round!, guessing: true),
      GuessPhase.result => _resultChildren(l10n, round!),
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: children,
    );
  }

  /// Runs a backend action, showing a refusal as a message.
  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on GuessRoundException catch (error) {
      if (mounted) _report(error.key);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _report(String key) {
    final l10n = AppLocalizations.of(context);
    final message = key == 'roundInProgress'
        ? l10n.gamesLdBusy
        : l10n.gamesLdError;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String? get _coupleId => ref.read(coupleIdProvider);
  String? get _uid => ref.read(selfUidProvider);

  Future<void> _invite() async {
    final coupleId = _coupleId;
    final uid = _uid;
    if (coupleId == null || uid == null) return;
    final indices = List<int>.generate(widget.pool.length, (i) => i)
      ..shuffle(_random);
    await _run(
      () => ref
          .read(guessRoundBackendProvider)
          .invite(
            coupleId: coupleId,
            uid: uid,
            questionIds: indices.take(guessRoundLength).toList(),
          ),
    );
  }

  Future<void> _join() async {
    final coupleId = _coupleId;
    final uid = _uid;
    if (coupleId == null || uid == null) return;
    await _run(
      () => ref
          .read(guessRoundBackendProvider)
          .join(coupleId: coupleId, uid: uid),
    );
  }

  /// Adds one value; when the set is complete, sends it with [send].
  void _enter(int value, int total, Future<void> Function(List<int>) send) {
    setState(() => _entered.add(value));
    if (_entered.length < total) return;
    final values = List<int>.of(_entered);
    _entered.clear();
    unawaited(_run(() => send(values)));
  }

  Future<void> _sendAnswers(List<int> values) async {
    final coupleId = _coupleId;
    final uid = _uid;
    if (coupleId == null || uid == null) return;
    await ref
        .read(guessRoundBackendProvider)
        .submitAnswers(coupleId: coupleId, uid: uid, values: values);
  }

  Future<void> _sendGuesses(List<int> values) async {
    final coupleId = _coupleId;
    final uid = _uid;
    if (coupleId == null || uid == null) return;
    await ref
        .read(guessRoundBackendProvider)
        .submitGuesses(coupleId: coupleId, uid: uid, values: values);
  }

  List<Widget> _note(String text) => [
    const SizedBox(height: 24),
    DuoCard(child: Text(text, textAlign: TextAlign.center)),
  ];

  List<Widget> _inviteChildren(AppLocalizations l10n) => [
    const SizedBox(height: 24),
    DuoButton(
      label: l10n.gamesLdInvite,
      onPressed: _busy || widget.pool.length < guessRoundLength
          ? null
          : () => unawaited(_invite()),
    ),
  ];

  List<Widget> _joinChildren(AppLocalizations l10n) => [
    const SizedBox(height: 24),
    DuoCard(child: Text(l10n.gamesLdJoinBody, textAlign: TextAlign.center)),
    const SizedBox(height: 24),
    DuoButton(
      label: l10n.gamesLdJoin,
      onPressed: _busy ? null : () => unawaited(_join()),
    ),
  ];

  /// One question at a time, with the answer or guess control.
  List<Widget> _questionChildren(
    AppLocalizations l10n,
    GuessRound round, {
    required bool guessing,
  }) {
    final index = _entered.length;
    final question = widget.pool[round.questionIds[index]];
    final total = round.questionIds.length;
    return [
      Text(
        l10n.gamesQuestionCount(index + 1, total),
        style: Theme.of(context).textTheme.labelLarge,
      ),
      const SizedBox(height: 8),
      Text(
        guessing ? l10n.gamesLdGuessIntro : l10n.gamesLdAnswerIntro,
        style: Theme.of(context).textTheme.labelLarge,
      ),
      const SizedBox(height: 16),
      Text(question.prompt, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 24),
      SizedBox(
        height: 380,
        child: GuessAnswerControl(
          key: ValueKey('${question.id}-$guessing-$index'),
          question: question,
          onAnswer: (value) =>
              _enter(value, total, guessing ? _sendGuesses : _sendAnswers),
        ),
      ),
    ];
  }

  List<Widget> _resultChildren(AppLocalizations l10n, GuessRound round) {
    final answersAsync = ref.watch(guessAnswersProvider(round.invitedBy));
    final answers = answersAsync.value;
    final guesses = round.guesses;
    final scheme = Theme.of(context).colorScheme;
    final score = answers == null || guesses == null
        ? 0
        : guessRoundScore(answers, guesses);
    return [
      Text(
        l10n.gamesScore(score, round.questionIds.length),
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 16),
      if (answers != null && guesses != null)
        for (var i = 0; i < round.questionIds.length; i++)
          ListTile(
            leading: Icon(
              answers[i] == guesses[i] ? Icons.check_circle : Icons.cancel,
              color: answers[i] == guesses[i] ? scheme.primary : scheme.error,
            ),
            title: Text(widget.pool[round.questionIds[i]].prompt),
          ),
      const SizedBox(height: 24),
      DuoButton(
        label: l10n.gamesLdPlayAgain,
        onPressed: _busy || widget.pool.length < guessRoundLength
            ? null
            : () => unawaited(_invite()),
      ),
    ];
  }
}
