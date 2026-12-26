import 'dart:async';
import 'dart:math';

import 'package:duo/core/config/clock.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/widgets/duo_button.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:duo/features/games/application/games_providers.dart';
import 'package:duo/features/games/data/same_brain_backend.dart';
import 'package:duo/features/games/domain/daily_seed.dart';
import 'package:duo/features/games/domain/same_brain.dart';
import 'package:duo/features/games/domain/same_brain_phase.dart';
import 'package:duo/features/games/domain/same_brain_question.dart';
import 'package:duo/features/games/domain/same_brain_round.dart';
import 'package:duo/features/games/presentation/same_brain_question_card.dart';
import 'package:duo/features/games/presentation/same_brain_reveal_card.dart';
import 'package:duo/features/games/presentation/same_brain_score_card.dart';
import 'package:duo/features/games/presentation/share_card_export.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Same Brain: Synchronize (spec §2.5). Partners meet in a lobby within five
/// minutes of an invite, answer ten timed questions, then see a score card.
class SameBrainScreen extends ConsumerStatefulWidget {
  /// Creates the screen. [random] picks the questions and can be injected in
  /// tests.
  const SameBrainScreen({this.random, super.key});

  /// Source of randomness for picking the round's questions.
  final Random? random;

  @override
  ConsumerState<SameBrainScreen> createState() => _SameBrainScreenState();
}

class _SameBrainScreenState extends ConsumerState<SameBrainScreen> {
  late final Random _random =
      widget.random ??
      dailyRandom(
        coupleId: ref.read(coupleIdProvider) ?? 'solo',
        now: ref.read(clockProvider)(),
      );
  final GlobalKey _cardKey = GlobalKey();

  /// Questions already acknowledged on screen, keyed by round and index.
  final Set<String> _revealed = {};

  /// Picks in flight, so a double tap or the timer cannot send twice.
  final Set<int> _pending = {};
  bool _busy = false;

  List<int> _newQuestionIds(int bankLength) {
    final indices = List<int>.generate(bankLength, (i) => i)..shuffle(_random);
    return indices.take(sameBrainQuestionCount).toList(growable: false);
  }

  /// Runs a backend action, showing the server's refusal as a message.
  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on SameBrainException catch (error) {
      if (mounted) _report(error.key);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _report(String key) {
    final l10n = AppLocalizations.of(context);
    // The timer and a tap can race; the second pick is simply already recorded.
    if (key == 'alreadyAnswered' || key == 'notPlaying') return;
    final message = switch (key) {
      'lobbyExpired' => l10n.sameBrainErrorExpired,
      'roundInProgress' => l10n.sameBrainErrorBusy,
      _ => l10n.sameBrainErrorGeneric,
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _invite(int bankLength) async {
    final coupleId = ref.read(coupleIdProvider);
    final uid = ref.read(selfUidProvider);
    if (coupleId == null || uid == null) return;
    await _run(
      () => ref
          .read(sameBrainBackendProvider)
          .invite(
            coupleId: coupleId,
            uid: uid,
            questionIds: _newQuestionIds(bankLength),
          ),
    );
  }

  Future<void> _join() async {
    final coupleId = ref.read(coupleIdProvider);
    final uid = ref.read(selfUidProvider);
    if (coupleId == null || uid == null) return;
    await _run(
      () =>
          ref.read(sameBrainBackendProvider).join(coupleId: coupleId, uid: uid),
    );
  }

  Future<void> _pick(int index, int? pick) async {
    final coupleId = ref.read(coupleIdProvider);
    final uid = ref.read(selfUidProvider);
    if (coupleId == null || uid == null || _pending.contains(index)) return;
    _pending.add(index);
    try {
      await ref
          .read(sameBrainBackendProvider)
          .submitPick(coupleId: coupleId, uid: uid, index: index, pick: pick);
    } on SameBrainException catch (error) {
      if (mounted) _report(error.key);
    } finally {
      _pending.remove(index);
    }
  }

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final png = await captureShareCardPng(_cardKey);
      await shareCardPng(
        png: png,
        fileName: 'duo-same-brain.png',
        text: l10n.sameBrainCardCaption,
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
    final round = ref.watch(sameBrainRoundProvider);
    final bank = ref.watch(sameBrainQuestionsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sameBrainTitle)),
      body: TimeGradientBackground(
        child: round.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l10n.sameBrainErrorGeneric)),
          data: (current) => bank.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(child: Text(l10n.sameBrainErrorGeneric)),
            data: (questions) => _body(l10n, current, questions),
          ),
        ),
      ),
    );
  }

  Widget _body(
    AppLocalizations l10n,
    SameBrainRound? round,
    List<SameBrainQuestion> questions,
  ) {
    final uid = ref.watch(selfUidProvider);
    final coupleId = ref.watch(coupleIdProvider);
    if (uid == null || coupleId == null) return const SizedBox.shrink();

    final now = ref.read(clockProvider)();
    final phase = sameBrainPhaseFor(round: round, uid: uid, now: now);
    final children = switch (phase) {
      SameBrainPhase.playing => _playing(l10n, round!, uid, questions),
      SameBrainPhase.finished => _finished(l10n, round!, uid, questions),
      _ => _lobby(l10n, phase, questions),
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: children,
    );
  }

  List<Widget> _lobby(
    AppLocalizations l10n,
    SameBrainPhase phase,
    List<SameBrainQuestion> questions,
  ) {
    final text = switch (phase) {
      SameBrainPhase.waitingForPartner => l10n.sameBrainWaiting,
      SameBrainPhase.joinInvite => l10n.sameBrainJoinInvite,
      SameBrainPhase.inviteExpired => l10n.sameBrainExpired,
      _ => l10n.sameBrainBlurb,
    };
    final action = switch (phase) {
      SameBrainPhase.joinInvite => DuoButton(
        label: l10n.sameBrainJoin,
        onPressed: _busy ? null : () => unawaited(_join()),
      ),
      SameBrainPhase.idle || SameBrainPhase.inviteExpired => DuoButton(
        label: l10n.sameBrainInvite,
        onPressed: _busy || questions.length < sameBrainQuestionCount
            ? null
            : () => unawaited(_invite(questions.length)),
      ),
      _ => const SizedBox.shrink(),
    };
    return [
      const SizedBox(height: 24),
      DuoCard(child: Text(text, textAlign: TextAlign.center)),
      const SizedBox(height: 24),
      action,
    ];
  }

  List<Widget> _playing(
    AppLocalizations l10n,
    SameBrainRound round,
    String uid,
    List<SameBrainQuestion> questions,
  ) {
    final partner = round.joined.firstWhere((m) => m != uid, orElse: () => uid);
    final roundKey = round.invitedAt.millisecondsSinceEpoch;
    final index = _firstUnrevealed(round, roundKey);
    if (index == null) return const [];

    final question = questions[round.questionIds[index]];
    final myPick = round.pickFor(uid, index);
    final partnerPick = round.pickFor(partner, index);
    final total = round.questionIds.length;

    if (round.bothAnswered(index, uid, partner)) {
      return [
        SameBrainRevealCard(
          question: question,
          number: index + 1,
          total: total,
          myPick: myPick,
          partnerPick: partnerPick,
          onNext: () => setState(() => _revealed.add('$roundKey:$index')),
        ),
      ];
    }
    if (round.hasAnswered(uid, index)) {
      return [
        const SizedBox(height: 24),
        DuoCard(
          child: Text(l10n.sameBrainWaitingAnswer, textAlign: TextAlign.center),
        ),
      ];
    }
    return [
      SameBrainQuestionCard(
        key: ValueKey('$roundKey:$index'),
        question: question,
        number: index + 1,
        total: total,
        onPick: (pick) => unawaited(_pick(index, pick)),
        onTimeout: () => unawaited(_pick(index, null)),
      ),
    ];
  }

  /// First question this device has not yet acknowledged in this round.
  int? _firstUnrevealed(SameBrainRound round, int roundKey) {
    for (var i = 0; i < round.questionIds.length; i++) {
      if (!_revealed.contains('$roundKey:$i')) return i;
    }
    return null;
  }

  List<Widget> _finished(
    AppLocalizations l10n,
    SameBrainRound round,
    String uid,
    List<SameBrainQuestion> questions,
  ) {
    final partner = round.joined.firstWhere((m) => m != uid, orElse: () => uid);
    final percent = sameBrainPercent(round.matchesBetween(uid, partner));
    return [
      const SizedBox(height: 8),
      SameBrainScoreCard(percent: percent, cardKey: _cardKey),
      const SizedBox(height: 20),
      DuoButton(
        label: l10n.sameBrainShare,
        onPressed: () => unawaited(_share()),
      ),
      const SizedBox(height: 12),
      DuoButton(
        label: l10n.sameBrainRematch,
        onPressed: _busy || questions.length < sameBrainQuestionCount
            ? null
            : () => unawaited(_invite(questions.length)),
      ),
    ];
  }
}
