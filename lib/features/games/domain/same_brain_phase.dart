// Which Same Brain screen a user should see right now. Pure Dart.

import 'package:duo/features/games/domain/same_brain_round.dart';

/// The screen state for Same Brain, derived from the round and the clock.
enum SameBrainPhase {
  /// No round yet: offer to invite the partner.
  idle,

  /// I sent the invite and the window is still open.
  waitingForPartner,

  /// The partner invited me and the window is still open: offer to join.
  joinInvite,

  /// The invite's five-minute window passed before anyone joined.
  inviteExpired,

  /// Both partners are in the round and answering.
  playing,

  /// Every question is answered by both; show the score.
  finished,
}

/// The phase for [round] as seen by [uid] at [now].
SameBrainPhase sameBrainPhaseFor({
  required SameBrainRound? round,
  required String uid,
  required DateTime now,
}) {
  if (round == null) return SameBrainPhase.idle;
  if (round.status == SameBrainStatus.done) return SameBrainPhase.finished;
  if (round.status == SameBrainStatus.playing) return SameBrainPhase.playing;

  if (!round.isLobbyOpen(now)) return SameBrainPhase.inviteExpired;
  return round.invitedBy == uid
      ? SameBrainPhase.waitingForPartner
      : SameBrainPhase.joinInvite;
}
