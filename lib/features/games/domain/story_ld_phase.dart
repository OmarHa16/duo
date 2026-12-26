// What one partner should see in long-distance Story Builder. Pure Dart.

import 'package:duo/features/games/domain/story_round.dart';

/// The screen a partner is on.
enum StoryLdPhase {
  /// No story yet, or the last one is finished and a new one can start.
  start,

  /// It is this partner's turn to write or pick a line.
  myTurn,

  /// The partner has the next turn.
  waiting,

  /// The story is complete and can be read.
  reveal,
}

/// Works out the phase for [uid] from the couple's [round].
StoryLdPhase storyLdPhaseFor({
  required StoryRound? round,
  required String uid,
}) {
  if (round == null) return StoryLdPhase.start;
  if (round.status == StoryRoundStatus.done) return StoryLdPhase.reveal;
  final turnUid = round.players[round.turns.length % round.players.length];
  return turnUid == uid ? StoryLdPhase.myTurn : StoryLdPhase.waiting;
}
