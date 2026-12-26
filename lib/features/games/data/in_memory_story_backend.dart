import 'dart:async';

import 'package:duo/features/games/data/story_backend.dart';
import 'package:duo/features/games/domain/story_round.dart';

/// Test and offline backend. It mirrors the server rules: one story at a time,
/// turns alternate between the two players, and options come from the stored
/// round.
class InMemoryStoryBackend implements StoryBackend {
  /// Creates the backend. [partnerUid] is the second player for new stories.
  InMemoryStoryBackend({this.partnerUid = 'partner'});

  /// The uid used for the partner when a story starts.
  final String partnerUid;

  static const int _turnCount = 8;

  StoryRound? _round;
  int _counter = 0;
  final StreamController<StoryRound?> _changes =
      StreamController<StoryRound?>.broadcast();

  @override
  Stream<StoryRound?> watchRound(String coupleId) async* {
    yield _round;
    yield* _changes.stream;
  }

  @override
  Future<void> startRound({
    required String coupleId,
    required String uid,
    required String seedText,
    required String genre,
    required List<String> options,
  }) async {
    if (_round?.status == StoryRoundStatus.playing) {
      throw const StoryException('roundInProgress');
    }
    _counter++;
    _round = StoryRound(
      roundId: 'story-$_counter',
      status: StoryRoundStatus.playing,
      players: [uid, partnerUid],
      seedText: seedText.trim(),
      options: List.unmodifiable(options),
      turns: const [],
    );
    _changes.add(_round);
  }

  @override
  Future<void> playTurn({
    required String coupleId,
    required String uid,
    required List<String> nextOptions,
    String? sentence,
    int? branchIndex,
  }) async {
    final round = _round;
    if (round == null || round.status != StoryRoundStatus.playing) {
      throw const StoryException('notPlaying');
    }
    final turnUid = round.players[round.turns.length % round.players.length];
    if (turnUid != uid) {
      throw const StoryException('notYourTurn');
    }
    final text = branchIndex != null
        ? round.options[branchIndex]
        : sentence!.trim();
    final turns = [...round.turns, StoryRoundTurn(uid: uid, text: text)];
    final done = turns.length >= _turnCount;
    _round = StoryRound(
      roundId: round.roundId,
      status: done ? StoryRoundStatus.done : StoryRoundStatus.playing,
      players: round.players,
      seedText: round.seedText,
      options: done ? const [] : List.unmodifiable(nextOptions),
      turns: turns,
    );
    _changes.add(_round);
  }
}
