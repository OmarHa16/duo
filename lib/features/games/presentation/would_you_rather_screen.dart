import 'dart:math';

import 'package:duo/core/config/clock.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:duo/features/games/application/games_providers.dart';
import 'package:duo/features/games/domain/daily_seed.dart';
import 'package:duo/features/games/domain/game_content.dart';
import 'package:duo/features/games/presentation/pass_phone_view.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cards per round.
const int wyrRoundLength = 10;

/// Would You Rather (spec §3): both partners pick A or B on each card, then
/// the reveal shows where they match. Played on one phone.
class WouldYouRatherScreen extends ConsumerWidget {
  /// Creates the screen. Pass [random] in tests to fix the card order.
  const WouldYouRatherScreen({this.random, super.key});

  /// Source of randomness for card picks. Null uses a fresh [Random].
  final Random? random;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final content = ref.watch(gamesContentProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.gamesWyrTitle)),
      body: TimeGradientBackground(
        child: content.when(
          data: (bank) => _WyrRound(
            pool: bank.prompts,
            random:
                random ??
                dailyRandom(
                  coupleId: ref.read(coupleIdProvider) ?? 'solo',
                  now: ref.read(clockProvider)(),
                ),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l10n.homeLoadError)),
        ),
      ),
    );
  }
}

enum _WyrPhase { handoffOne, answerOne, handoffTwo, answerTwo, reveal }

class _WyrRound extends StatefulWidget {
  const _WyrRound({required this.pool, this.random});

  final List<WyrPrompt> pool;
  final Random? random;

  @override
  State<_WyrRound> createState() => _WyrRoundState();
}

class _WyrRoundState extends State<_WyrRound> {
  late final List<WyrPrompt> _cards = pickRound(
    widget.pool,
    wyrRoundLength,
    widget.random ?? Random(),
  );
  _WyrPhase _phase = _WyrPhase.handoffOne;
  int _index = 0;

  /// true means option A.
  final List<bool> _first = [];
  final List<bool> _second = [];

  void _pick(bool optionA) {
    setState(() {
      final second = _phase == _WyrPhase.answerTwo;
      (second ? _second : _first).add(optionA);
      _index++;
      if (_index < _cards.length) return;
      _index = 0;
      _phase = switch (_phase) {
        _WyrPhase.answerOne => _WyrPhase.handoffTwo,
        _ => _WyrPhase.reveal,
      };
    });
  }

  void _start(_WyrPhase next) => setState(() {
    _index = 0;
    _phase = next;
  });

  @override
  Widget build(BuildContext context) {
    return switch (_phase) {
      _WyrPhase.handoffOne => PassPhoneView(
        onReady: () => _start(_WyrPhase.answerOne),
      ),
      _WyrPhase.answerOne => _card(context),
      _WyrPhase.handoffTwo => PassPhoneView(
        onReady: () => _start(_WyrPhase.answerTwo),
      ),
      _WyrPhase.answerTwo => _card(context),
      _WyrPhase.reveal => _Reveal(
        cards: _cards,
        first: _first,
        second: _second,
      ),
    };
  }

  Widget _card(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final card = _cards[_index];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.gamesQuestionCount(_index + 1, _cards.length),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragEnd: (details) {
                  final velocity = details.primaryVelocity ?? 0;
                  if (velocity > 300) _pick(true);
                  if (velocity < -300) _pick(false);
                },
                child: DuoCard(
                  child: Center(
                    child: Text(
                      card.a,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text('— ${l10n.gamesOptionA} / ${l10n.gamesOptionB} —'),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: DuoCard(
                child: Center(
                  child: Text(
                    card.b,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.gamesSwipeHint, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => _pick(true),
                    child: Text(l10n.gamesOptionA),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _pick(false),
                    child: Text(l10n.gamesOptionB),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.cards,
    required this.first,
    required this.second,
  });

  final List<WyrPrompt> cards;
  final List<bool> first;
  final List<bool> second;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    var same = 0;
    for (var i = 0; i < cards.length; i++) {
      if (first[i] == second[i]) same++;
    }
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          l10n.gamesWyrSame(same),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < cards.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DuoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cards[i].a),
                  Text(
                    cards[i].b,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    first[i] == second[i]
                        ? l10n.gamesMatch
                        : l10n.gamesMismatch,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: first[i] == second[i]
                          ? scheme.primary
                          : scheme.secondary,
                    ),
                  ),
                  if (first[i] != second[i]) ...[
                    const SizedBox(height: 8),
                    TextField(
                      maxLength: 120,
                      decoration: InputDecoration(
                        labelText: l10n.gamesWhyLabel,
                        hintText: l10n.gamesWhyHint,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
