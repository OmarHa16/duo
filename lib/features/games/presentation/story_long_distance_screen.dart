import 'dart:async';
import 'dart:math';

import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:duo/features/games/application/games_providers.dart';
import 'package:duo/features/games/data/story_backend.dart';
import 'package:duo/features/games/data/story_bank.dart';
import 'package:duo/features/games/domain/story_builder.dart';
import 'package:duo/features/games/domain/story_ld_phase.dart';
import 'package:duo/features/games/domain/story_round.dart';
import 'package:duo/features/games/presentation/story_builder_screen.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Long-distance Story Builder. The partner whose turn it is writes a line or
/// picks one of three branches; the other sees the story update on their own
/// phone.
class StoryLongDistanceScreen extends ConsumerStatefulWidget {
  /// Creates the screen. Pass [random] in tests to fix the seed and branches.
  const StoryLongDistanceScreen({this.random, super.key});

  /// Source of randomness for seeds and branches. Null uses [Random].
  final Random? random;

  @override
  ConsumerState<StoryLongDistanceScreen> createState() =>
      _StoryLongDistanceScreenState();
}

class _StoryLongDistanceScreenState
    extends ConsumerState<StoryLongDistanceScreen> {
  final TextEditingController _sentence = TextEditingController();
  late final Random _random = widget.random ?? Random();
  StoryBank? _bank;
  bool _bankRequested = false;
  bool _busy = false;
  bool _emptyError = false;

  @override
  void dispose() {
    _sentence.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bankRequested) return;
    _bankRequested = true;
    unawaited(_loadBank(Localizations.localeOf(context).languageCode));
  }

  Future<void> _loadBank(String languageCode) async {
    final source = await rootBundle.loadString(storyBankAssetFor(languageCode));
    if (!mounted) return;
    setState(() => _bank = parseStoryBank(source));
  }

  /// Three options for a turn. Only branches with exactly three choices are
  /// used, because the server requires three.
  List<String> _pickOptions(StoryBank bank) {
    final usable = bank.branches.where((b) => b.length == 3).toList();
    return usable[_random.nextInt(usable.length)];
  }

  /// Runs a backend action, showing a refusal as a message instead of throwing.
  Future<void> _act(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await action();
    } on StoryException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_errorText(l10n, error.key))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _errorText(AppLocalizations l10n, String key) => switch (key) {
    'roundInProgress' => l10n.sbLdErrorBusy,
    _ => l10n.sbLdErrorGeneric,
  };

  Future<void> _startStory(StoryBank bank) => _act(() async {
    final coupleId = ref.read(coupleIdProvider);
    final uid = ref.read(selfUidProvider);
    if (coupleId == null || uid == null) return;
    final seed = bank.seeds[_random.nextInt(bank.seeds.length)];
    await ref
        .read(storyBackendProvider)
        .startRound(
          coupleId: coupleId,
          uid: uid,
          seedText: seed.text,
          genre: seed.genre.key,
          options: _pickOptions(bank),
        );
  });

  Future<void> _play(
    StoryBank bank,
    StoryRound round, {
    String? sentence,
    int? branchIndex,
  }) => _act(() async {
    final coupleId = ref.read(coupleIdProvider);
    final uid = ref.read(selfUidProvider);
    if (coupleId == null || uid == null) return;
    final isLastTurn = round.turns.length + 1 >= storyBuilderTurnCount;
    await ref
        .read(storyBackendProvider)
        .playTurn(
          coupleId: coupleId,
          uid: uid,
          sentence: sentence,
          branchIndex: branchIndex,
          nextOptions: isLastTurn ? const [] : _pickOptions(bank),
        );
    if (mounted) _sentence.clear();
  });

  void _submitSentence(StoryBank bank, StoryRound round) {
    final text = _sentence.text.trim();
    if (text.isEmpty || text.length > storySentenceMaxLength) {
      setState(() => _emptyError = true);
      return;
    }
    setState(() => _emptyError = false);
    unawaited(_play(bank, round, sentence: text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final round = ref.watch(storyRoundProvider).value;
    final uid = ref.watch(selfUidProvider) ?? '';
    final bank = _bank;
    final phase = storyLdPhaseFor(round: round, uid: uid);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.storyBuilderTitle)),
      body: TimeGradientBackground(
        child: bank == null
            ? const Center(child: CircularProgressIndicator())
            : _bodyFor(l10n, phase, round, bank, uid),
      ),
    );
  }

  Widget _bodyFor(
    AppLocalizations l10n,
    StoryLdPhase phase,
    StoryRound? round,
    StoryBank bank,
    String uid,
  ) {
    return switch (phase) {
      StoryLdPhase.start => _StartView(
        label: l10n.sbLdStart,
        busy: _busy,
        onStart: () => _startStory(bank),
      ),
      StoryLdPhase.waiting => _CenteredMessage(text: l10n.sbLdWaiting),
      StoryLdPhase.myTurn => _turnView(l10n, round!, bank),
      StoryLdPhase.reveal => _revealView(l10n, round!, bank, uid),
    };
  }

  Widget _turnView(AppLocalizations l10n, StoryRound round, StoryBank bank) {
    final turn = round.turns.length + 1;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          l10n.storyBuilderTurnOf(turn, storyBuilderTurnCount),
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 12),
        DuoCard(child: Text(round.seedText)),
        const SizedBox(height: 16),
        for (final line in round.turns) ...[
          Text(line.text),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 16),
        TextField(
          controller: _sentence,
          maxLength: storySentenceMaxLength,
          onChanged: (_) {
            if (_emptyError) setState(() => _emptyError = false);
          },
          decoration: InputDecoration(hintText: l10n.storyBuilderSentenceHint),
        ),
        if (_emptyError)
          Text(
            l10n.storyBuilderEmpty,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 8),
        DuoButton(
          label: l10n.storyBuilderAdd,
          onPressed: _busy ? null : () => _submitSentence(bank, round),
        ),
        const SizedBox(height: 16),
        Text(l10n.storyBuilderOrPick),
        const SizedBox(height: 8),
        for (var i = 0; i < round.options.length; i++) ...[
          DuoCard(
            semanticLabel: round.options[i],
            onTap: _busy ? null : () => _play(bank, round, branchIndex: i),
            child: Text(round.options[i]),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _revealView(
    AppLocalizations l10n,
    StoryRound round,
    StoryBank bank,
    String uid,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        DuoCard(child: Text(round.seedText)),
        const SizedBox(height: 16),
        for (final line in round.turns) ...[
          DuoCard(
            semanticLabel: line.text,
            child: Text(
              '${line.uid == uid ? l10n.sbLdYou : l10n.sbLdPartner}: '
              '${line.text}',
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(l10n.storyBuilderEnd, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        DuoButton(
          label: l10n.gamesPlayAgain,
          onPressed: _busy ? null : () => _startStory(bank),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: Text(l10n.gamesBackToHub),
        ),
      ],
    );
  }
}

class _StartView extends StatelessWidget {
  const _StartView({
    required this.label,
    required this.busy,
    required this.onStart,
  });

  final String label;
  final bool busy;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [DuoButton(label: label, onPressed: busy ? null : onStart)],
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.text});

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
