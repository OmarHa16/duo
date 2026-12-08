import 'dart:async';
import 'dart:math';

import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:duo/features/games/data/content_repository.dart';
import 'package:duo/features/games/data/story_bank.dart';
import 'package:duo/features/games/domain/story_builder.dart';
import 'package:duo/features/games/presentation/pass_phone_view.dart';
import 'package:duo/features/games/presentation/share_card_export.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// Story bank asset for [languageCode]. Unknown languages fall back to English.
String storyBankAssetFor(String languageCode) {
  final folder = contentLanguages.contains(languageCode) ? languageCode : 'en';
  return 'assets/content/$folder/story_builder.json';
}

/// Local labels for the two partners. Both play on one phone, so these are
/// not real uids and are never stored.
const List<String> _players = ['player_one', 'player_two'];

enum _Phase { play, handoff, end }

/// Co-op Story Builder, played on one phone. Partners alternate turns, each
/// adding a sentence or picking one of three branch options.
class StoryBuilderScreen extends StatefulWidget {
  /// Creates the screen. [random] and [bank] are injectable so tests are
  /// deterministic and do not depend on asset loading. Without [bank], the
  /// screen loads the bank for the app locale.
  const StoryBuilderScreen({this.random, this.bank, super.key});

  /// Source of randomness for the seed and branch choices.
  final Random? random;

  /// A story bank to use instead of loading the asset.
  final StoryBank? bank;

  @override
  State<StoryBuilderScreen> createState() => _StoryBuilderScreenState();
}

class _StoryBuilderScreenState extends State<StoryBuilderScreen> {
  late final Random _random = widget.random ?? Random();
  final TextEditingController _sentence = TextEditingController();
  final GlobalKey _cardKey = GlobalKey();

  StoryBank? _bank;
  StorySeed? _seed;
  StoryBuilder? _story;
  List<String> _branches = const [];
  _Phase _phase = _Phase.play;
  bool _emptyError = false;
  bool _bankRequested = false;

  @override
  void initState() {
    super.initState();
    final injected = widget.bank;
    if (injected != null) _begin(injected);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bankRequested || widget.bank != null) return;
    _bankRequested = true;
    unawaited(_loadBank(Localizations.localeOf(context).languageCode));
  }

  @override
  void dispose() {
    _sentence.dispose();
    super.dispose();
  }

  Future<void> _loadBank(String languageCode) async {
    final source = await rootBundle.loadString(storyBankAssetFor(languageCode));
    if (!mounted) return;
    final bank = parseStoryBank(source);
    setState(() => _begin(bank));
  }

  /// Picks the opening seed and the first turn's branches. Does nothing for
  /// an empty bank, which leaves the loading indicator up.
  void _begin(StoryBank bank) {
    if (bank.seeds.isEmpty) return;
    final seed = bank.seeds[_random.nextInt(bank.seeds.length)];
    _bank = bank;
    _seed = seed;
    _story = StoryBuilder(players: _players, genre: seed.genre);
    _branches = _pickBranches(bank);
  }

  List<String> _pickBranches(StoryBank bank) {
    return bank.branches[_random.nextInt(bank.branches.length)];
  }

  void _playTurn({int? branchIndex}) {
    final story = _story;
    final uid = story?.currentTurnUid;
    if (story == null || uid == null) return;
    final (next, error) = story.play(
      uid: uid,
      sentence: _sentence.text,
      branchIndex: branchIndex,
      branchOptions: _branches,
    );
    if (error != null) {
      setState(() => _emptyError = true);
      return;
    }
    final played = next!;
    setState(() {
      _story = played;
      _emptyError = false;
      _sentence.clear();
      _phase = played.isComplete ? _Phase.end : _Phase.handoff;
    });
  }

  void _onHandoffReady() {
    final bank = _bank;
    if (bank == null) return;
    setState(() {
      _branches = _pickBranches(bank);
      _phase = _Phase.play;
    });
  }

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final png = await captureShareCardPng(_cardKey);
      await shareCardPng(
        png: png,
        fileName: 'duo-story.png',
        text: l10n.storyBuilderCardCaption,
      );
    } on ShareCardException {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.storyBuilderShareFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.storyBuilderTitle)),
      body: TimeGradientBackground(
        child: _story == null || _seed == null
            ? const Center(child: CircularProgressIndicator())
            : switch (_phase) {
                _Phase.play => _PlayView(
                  l10n: l10n,
                  seedText: _seed!.text,
                  story: _story!,
                  branches: _branches,
                  sentence: _sentence,
                  emptyError: _emptyError,
                  onAdd: _playTurn,
                  onPick: (index) => _playTurn(branchIndex: index),
                ),
                _Phase.handoff => PassPhoneView(onReady: _onHandoffReady),
                _Phase.end => _EndView(
                  l10n: l10n,
                  cardKey: _cardKey,
                  seedText: _seed!.text,
                  story: _story!,
                  onShare: _share,
                  onBack: context.pop,
                ),
              },
      ),
    );
  }
}

class _PlayView extends StatelessWidget {
  const _PlayView({
    required this.l10n,
    required this.seedText,
    required this.story,
    required this.branches,
    required this.sentence,
    required this.emptyError,
    required this.onAdd,
    required this.onPick,
  });

  final AppLocalizations l10n;
  final String seedText;
  final StoryBuilder story;
  final List<String> branches;
  final TextEditingController sentence;
  final bool emptyError;
  final VoidCallback onAdd;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final turn = story.turns.length + 1;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          l10n.storyBuilderTurnOf(turn, storyBuilderTurnCount),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        DuoCard(child: Text(seedText)),
        for (final played in story.turns) ...[
          const SizedBox(height: 8),
          DuoCard(child: Text(played.text)),
        ],
        const SizedBox(height: 16),
        TextField(
          controller: sentence,
          maxLength: storySentenceMaxLength,
          decoration: InputDecoration(hintText: l10n.storyBuilderSentenceHint),
        ),
        if (emptyError)
          Text(
            l10n.storyBuilderEmpty,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 8),
        DuoButton(label: l10n.storyBuilderAdd, onPressed: onAdd),
        const SizedBox(height: 16),
        Text(l10n.storyBuilderOrPick),
        const SizedBox(height: 8),
        for (var i = 0; i < branches.length; i++) ...[
          DuoCard(
            semanticLabel: branches[i],
            onTap: () => onPick(i),
            child: Text(branches[i]),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _EndView extends StatelessWidget {
  const _EndView({
    required this.l10n,
    required this.cardKey,
    required this.seedText,
    required this.story,
    required this.onShare,
    required this.onBack,
  });

  final AppLocalizations l10n;
  final GlobalKey cardKey;
  final String seedText;
  final StoryBuilder story;
  final VoidCallback onShare;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        RepaintBoundary(
          key: cardKey,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [scheme.primary, scheme.secondary],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    seedText,
                    style: TextStyle(color: scheme.onPrimary, fontSize: 18),
                  ),
                  for (final played in story.turns) ...[
                    const SizedBox(height: 10),
                    Text(
                      played.text,
                      style: TextStyle(color: scheme.onPrimary, fontSize: 18),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text(
                    l10n.storyBuilderCardCaption,
                    style: TextStyle(color: scheme.onPrimary, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(l10n.storyBuilderEnd, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        DuoButton(label: l10n.storyBuilderShare, onPressed: onShare),
        TextButton(onPressed: onBack, child: Text(l10n.gamesBackToHub)),
      ],
    );
  }
}
