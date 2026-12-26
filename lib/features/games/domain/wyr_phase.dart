// Which Would You Rather long-distance screen a user should see right now.
// Pure Dart.

import 'package:duo/features/games/domain/wyr_round.dart';

/// The screen state for long-distance Would You Rather.
enum WyrPhase {
  /// No round yet: offer to invite the partner.
  idle,

  /// I sent the invite and the window is still open.
  waitingForPartner,

  /// The partner invited me and the window is still open: offer to join.
  joinInvite,

  /// The invite's window passed before anyone joined.
  inviteExpired,

  /// Both partners are in the round; I still have cards to pick.
  playing,

  /// I have picked every card; waiting for the partner to finish.
  waitingForPartnerToFinish,

  /// Both partners finished; show the reveal.
  finished,
}

/// The phase for [round] as seen by [uid] at [now], given [myPickCount] cards
/// [uid] has already picked.
WyrPhase wyrPhaseFor({
  required WyrRound? round,
  required String uid,
  required DateTime now,
  required int myPickCount,
}) {
  if (round == null) return WyrPhase.idle;
  if (round.status == WyrStatus.done) return WyrPhase.finished;
  if (round.status == WyrStatus.playing) {
    return myPickCount >= wyrCardCount
        ? WyrPhase.waitingForPartnerToFinish
        : WyrPhase.playing;
  }
  if (!round.isLobbyOpen(now)) return WyrPhase.inviteExpired;
  return round.invitedBy == uid
      ? WyrPhase.waitingForPartner
      : WyrPhase.joinInvite;
}
