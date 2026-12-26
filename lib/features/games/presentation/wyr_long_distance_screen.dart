import 'dart:math';

import 'package:duo/core/config/clock.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:duo/features/games/application/games_providers.dart';
import 'package:duo/features/games/data/wyr_backend.dart';
import 'package:duo/features/games/domain/game_content.dart';
import 'package:duo/features/games/domain/wyr_phase.dart';
import 'package:duo/features/games/domain/wyr_round.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Long-distance Would You Rather: each partner picks on their own phone, then
/// the reveal shows where they matched.
class WyrLongDistanceScreen extends ConsumerStatefulWidget {
  /// Creates the screen. Pass [random] in tests to fix the card order.
  const WyrLongDistanceScreen({this.random, super.key});

  /// Source of randomness for the cards of a new invite. Null uses [Random].
  final Random? random;

  @override
  ConsumerState<WyrLongDistanceScreen> createState() =>
      _WyrLongDistanceScreenState();
}

class _WyrLongDistanceScreenState extends ConsumerState<WyrLongDistanceScreen> {
  bool _busy = false;

  /// Runs a backend action, showing a refusal as a message instead of throwing.
  Future<void> _act(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await action();
    } on WyrException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_errorText(l10n, error.key))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _errorText(AppLocalizations l10n, String key) => switch (key) {
    'roundInProgress' => l10n.wyrLdErrorBusy,
    'lobbyExpired' || 'noInvite' => l10n.wyrLdErrorExpired,
    _ => l10n.wyrLdErrorGeneric,
  };

  Future<void> _invite(List<WyrPrompt> prompts) => _act(() async {
    final coupleId = ref.read(coupleIdProvider);
    final uid = ref.read(selfUidProvider);
    if (coupleId == null || uid == null) return;
    final cards = pickRound(
      prompts,
      wyrCardCount,
      widget.random ?? Random(),
    ).map((card) => card.id).toList(growable: false);
    await ref
        .read(wyrBackendProvider)
        .invite(coupleId: coupleId, uid: uid, cardIds: cards);
  });

  Future<void> _join() => _act(() async {
    final coupleId = ref.read(coupleIdProvider);
    final uid = ref.read(selfUidProvider);
    if (coupleId == null || uid == null) return;
    await ref.read(wyrBackendProvider).join(coupleId: coupleId, uid: uid);
  });

  Future<void> _pick(int index, int choice) => _act(() async {
    final coupleId = ref.read(coupleIdProvider);
    final uid = ref.read(selfUidProvider);
    if (coupleId == null || uid == null) return;
    await ref
        .read(wyrBackendProvider)
        .submitPick(coupleId: coupleId, uid: uid, index: index, choice: choice);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final content = ref.watch(gamesContentProvider);
    final round = ref.watch(wyrRoundProvider);
    final myPicks = ref.watch(wyrMyPicksProvider).value ?? const <int, int>{};
    return Scaffold(
      appBar: AppBar(title: Text(l10n.gamesWyrTitle)),
      body: TimeGradientBackground(
        child: content.when(
          data: (bank) => round.when(
            data: (value) => _buildRound(bank.prompts, value, myPicks),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(child: Text(l10n.homeLoadError)),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l10n.homeLoadError)),
        ),
      ),
    );
  }

  Widget _buildRound(
    List<WyrPrompt> prompts,
    WyrRound? round,
    Map<int, int> myPicks,
  ) {
    final l10n = AppLocalizations.of(context);
    final uid = ref.read(selfUidProvider) ?? '';
    final phase = wyrPhaseFor(
      round: round,
      uid: uid,
      now: ref.read(clockProvider)(),
      myPickCount: myPicks.length,
    );
    final byId = {for (final card in prompts) card.id: card};
    return switch ((phase, round)) {
      (WyrPhase.playing, final WyrRound r) => _CardView(
        round: r,
        byId: byId,
        myPicks: myPicks,
        busy: _busy,
        onPick: _pick,
      ),
      (WyrPhase.finished, final WyrRound r) => _Reveal(
        round: r,
        byId: byId,
        uid: uid,
        busy: _busy,
        onAgain: () => _invite(prompts),
      ),
      (WyrPhase.waitingForPartnerToFinish, _) => _Message(
        text: l10n.wyrLdWaitingAnswer,
      ),
      (WyrPhase.waitingForPartner, _) => _Message(text: l10n.wyrLdWaiting),
      (WyrPhase.joinInvite, _) => _Message(
        text: l10n.wyrLdJoinInvite,
        action: l10n.wyrLdJoin,
        busy: _busy,
        onPressed: _join,
      ),
      (WyrPhase.inviteExpired, _) => _Message(
        text: l10n.wyrLdExpired,
        action: l10n.wyrLdInvite,
        busy: _busy,
        onPressed: () => _invite(prompts),
      ),
      _ => _Message(
        text: l10n.wyrLdBlurb,
        action: l10n.wyrLdInvite,
        busy: _busy,
        onPressed: () => _invite(prompts),
      ),
    };
  }
}

/// A centred line of text with an optional action button.
class _Message extends StatelessWidget {
  const _Message({
    required this.text,
    this.action,
    this.busy = false,
    this.onPressed,
  });

  final String text;
  final String? action;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DuoCard(child: Text(text, textAlign: TextAlign.center)),
            if (action case final label?) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: busy ? null : onPressed,
                child: Text(label),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The card I still have to pick, with two buttons.
class _CardView extends StatelessWidget {
  const _CardView({
    required this.round,
    required this.byId,
    required this.myPicks,
    required this.busy,
    required this.onPick,
  });

  final WyrRound round;
  final Map<String, WyrPrompt> byId;
  final Map<int, int> myPicks;
  final bool busy;
  final void Function(int index, int choice) onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    var index = 0;
    while (myPicks.containsKey(index) && index < round.cardIds.length - 1) {
      index++;
    }
    final card = byId[round.cardIds[index]];
    if (card == null) return Center(child: Text(l10n.homeLoadError));
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.gamesQuestionCount(index + 1, round.cardIds.length),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: DuoCard(
                child: Center(
                  child: Text(
                    card.a,
                    style: Theme.of(context).textTheme.titleLarge,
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
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: busy ? null : () => onPick(index, 0),
                    child: Text(l10n.gamesOptionA),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: busy ? null : () => onPick(index, 1),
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

/// Both partners finished: the match count and each card's pick.
class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.round,
    required this.byId,
    required this.uid,
    required this.busy,
    required this.onAgain,
  });

  final WyrRound round;
  final Map<String, WyrPrompt> byId;
  final String uid;
  final bool busy;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final partner = [
      for (final member in round.joined)
        if (member != uid) member,
    ].firstOrNull;
    final mine = round.picks[uid] ?? const <int, int>{};
    final theirs = partner == null
        ? const <int, int>{}
        : round.picks[partner] ?? const <int, int>{};
    final matches = partner == null ? 0 : round.matchesBetween(uid, partner);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          l10n.gamesWyrSame(matches),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < round.cardIds.length; i++)
          if (byId[round.cardIds[i]] case final card?)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DuoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(card.a),
                    Text(
                      card.b,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      mine[i] == theirs[i]
                          ? l10n.gamesMatch
                          : l10n.gamesMismatch,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: mine[i] == theirs[i]
                            ? scheme.primary
                            : scheme.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: busy ? null : onAgain,
          child: Text(l10n.wyrLdRematch),
        ),
      ],
    );
  }
}
