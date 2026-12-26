// What one partner should see in long-distance Two Truths & a Lie. Pure Dart.

import 'package:duo/features/games/domain/tnl_round.dart';

/// The screen a partner is on.
enum TnlPhase {
  /// Write three statements and pick the lie. Also shown with no round yet.
  write,

  /// This partner wrote the round and is waiting for the guess.
  waitingForGuess,

  /// This partner is guessing the lie.
  guess,

  /// The round is done and the lie is revealed.
  reveal,
}

/// Works out the phase for [uid] from the couple's [round].
TnlPhase tnlPhaseFor({required TnlRound? round, required String uid}) {
  if (round == null) return TnlPhase.write;
  return switch (round.status) {
    TnlStatus.done => TnlPhase.reveal,
    TnlStatus.guessing when round.writerUid == uid => TnlPhase.waitingForGuess,
    TnlStatus.guessing => TnlPhase.guess,
  };
}
