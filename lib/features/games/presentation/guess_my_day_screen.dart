import 'dart:math';

import 'package:duo/core/config/clock.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:duo/features/games/application/games_providers.dart';
import 'package:duo/features/games/domain/daily_seed.dart';
import 'package:duo/features/games/domain/game_content.dart';
import 'package:duo/features/games/presentation/pass_phone_view.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Questions per round.
const int guessRoundLength = 5;

/// Guess My Day (spec §3): the answerer answers five questions, the phone
/// passes to the partner, who guesses each answer. Played on one phone.
class GuessMyDayScreen extends ConsumerWidget {
  /// Creates the screen. Pass [random] in tests to fix the question order.
  const GuessMyDayScreen({this.random, super.key});

  /// Source of randomness for question picks. Null uses a fresh [Random].
  final Random? random;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final content = ref.watch(gamesContentProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.gamesGuessTitle)),
      body: TimeGradientBackground(
        child: content.when(
          data: (bank) => _GuessRound(
            pool: bank.guessQuestions,
            random: random ?? _dailyRandom(ref),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l10n.homeLoadError)),
        ),
      ),
    );
  }
}

/// Today's question set for this couple. Changes daily, same for both phones.
Random _dailyRandom(WidgetRef ref) => dailyRandom(
  coupleId: ref.read(coupleIdProvider) ?? 'solo',
  now: ref.read(clockProvider)(),
);

enum _Phase { handoffAnswer, answering, handoffGuess, guessing, result }

class _GuessRound extends StatefulWidget {
  const _GuessRound({required this.pool, this.random});

  final List<GuessQuestion> pool;
  final Random? random;

  @override
  State<_GuessRound> createState() => _GuessRoundState();
}

class _GuessRoundState extends State<_GuessRound> {
  late final List<GuessQuestion> _questions = pickRound(
    widget.pool,
    guessRoundLength,
    widget.random ?? Random(),
  );
  _Phase _phase = _Phase.handoffAnswer;
  int _index = 0;
  final List<int> _answers = [];
  final List<int> _guesses = [];

  void _submit(int value) {
    setState(() {
      final guessing = _phase == _Phase.guessing;
      (guessing ? _guesses : _answers).add(value);
      _index++;
      if (_index < _questions.length) return;
      _index = 0;
      _phase = guessing ? _Phase.result : _Phase.handoffGuess;
    });
  }

  void _start(_Phase next) => setState(() {
    _index = 0;
    _phase = next;
  });

  @override
  Widget build(BuildContext context) {
    return switch (_phase) {
      _Phase.handoffAnswer => PassPhoneView(
        onReady: () => _start(_Phase.answering),
      ),
      _Phase.answering => _question(context, guessing: false),
      _Phase.handoffGuess => PassPhoneView(
        onReady: () => _start(_Phase.guessing),
      ),
      _Phase.guessing => _question(context, guessing: true),
      _Phase.result => _Result(
        questions: _questions,
        answers: _answers,
        guesses: _guesses,
      ),
    };
  }

  Widget _question(BuildContext context, {required bool guessing}) {
    final l10n = AppLocalizations.of(context);
    final question = _questions[_index];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.gamesQuestionCount(_index + 1, _questions.length),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Text(
              guessing ? l10n.gamesGuessPrompt : l10n.gamesAnswerPrompt,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 16),
            Text(
              question.prompt,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GuessAnswerControl(
                key: ValueKey('${question.id}-$guessing'),
                question: question,
                onAnswer: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Input for one question: option buttons, or a 1 to 5 slider.
class GuessAnswerControl extends StatefulWidget {
  /// Creates the control for [question]. [onAnswer] receives the chosen value.
  const GuessAnswerControl({
    required this.question,
    required this.onAnswer,
    super.key,
  });

  /// The question being answered.
  final GuessQuestion question;

  /// Called with the chosen option index, or the slider value.
  final ValueChanged<int> onAnswer;

  @override
  State<GuessAnswerControl> createState() => _GuessAnswerControlState();
}

class _GuessAnswerControlState extends State<GuessAnswerControl> {
  double _slider = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final question = widget.question;
    if (question.type == GuessType.slider) {
      final value = _slider.round();
      return Column(
        children: [
          Text(l10n.gamesSliderValue(value)),
          Slider(
            min: 1,
            max: 5,
            divisions: 4,
            value: _slider,
            label: '$value',
            onChanged: (v) => setState(() => _slider = v),
          ),
          const Spacer(),
          FilledButton(
            onPressed: () => widget.onAnswer(value),
            child: Text(l10n.gamesNext),
          ),
        ],
      );
    }
    final isEmoji = question.type == GuessType.emoji;
    return ListView(
      children: [
        for (var i = 0; i < question.options.length; i++) ...[
          OutlinedButton(
            onPressed: () => widget.onAnswer(i),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            child: Text(
              question.options[i],
              style: isEmoji ? const TextStyle(fontSize: 32) : null,
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({
    required this.questions,
    required this.answers,
    required this.guesses,
  });

  final List<GuessQuestion> questions;
  final List<int> answers;
  final List<int> guesses;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    var score = 0;
    for (var i = 0; i < questions.length; i++) {
      if (answers[i] == guesses[i]) score++;
    }
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          l10n.gamesScore(score, questions.length),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < questions.length; i++)
          ListTile(
            leading: Icon(
              answers[i] == guesses[i] ? Icons.check_circle : Icons.cancel,
              color: answers[i] == guesses[i] ? scheme.primary : scheme.error,
            ),
            title: Text(questions[i].prompt),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: Text(l10n.gamesBackToHub),
        ),
      ],
    );
  }
}
