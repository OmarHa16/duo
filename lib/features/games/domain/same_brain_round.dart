// Same Brain round state (Section 4). Pure Dart. The server enforces the same
// rules in functions/src/games.ts; this file only reads and reasons about them.

import 'package:duo/features/games/domain/same_brain.dart';

/// Where a Same Brain round stands.
enum SameBrainStatus {
  /// Invited by one partner; waiting for the other to join in the window.
  lobby,

  /// Both partners joined and are answering.
  playing,

  /// Every question has an answer from both partners.
  done;

  /// Reads a stored status key. Returns null for unknown keys.
  static SameBrainStatus? fromKey(String? key) => switch (key) {
    'lobby' => SameBrainStatus.lobby,
    'playing' => SameBrainStatus.playing,
    'done' => SameBrainStatus.done,
    _ => null,
  };
}

/// The couple's current Same Brain round.
///
/// [answers] maps each partner's uid to their picks, keyed by question index.
/// A pick of null means the timer ran out; a missing key means not answered.
class SameBrainRound {
  /// Creates a round snapshot. Maps are copied and made unmodifiable.
  SameBrainRound({
    required this.status,
    required this.invitedBy,
    required this.invitedAt,
    required List<String> joined,
    required List<int> questionIds,
    required Map<String, Map<int, int?>> answers,
  }) : joined = List.unmodifiable(joined),
       questionIds = List.unmodifiable(questionIds),
       answers = Map.unmodifiable(<String, Map<int, int?>>{
         for (final entry in answers.entries)
           entry.key: Map<int, int?>.unmodifiable(entry.value),
       });

  /// Current status.
  final SameBrainStatus status;

  /// Uid of the partner who sent the invite.
  final String invitedBy;

  /// When the invite was sent. The lobby closes after
  /// [sameBrainLobbyWindow].
  final DateTime invitedAt;

  /// Uids that have joined, in join order.
  final List<String> joined;

  /// Indices of the questions in this round, in play order.
  final List<int> questionIds;

  /// Picks per uid, keyed by question index.
  final Map<String, Map<int, int?>> answers;

  /// Whether [uid] has answered question [index], including a timeout.
  bool hasAnswered(String uid, int index) =>
      answers[uid]?.containsKey(index) ?? false;

  /// The pick [uid] made for question [index], or null when unanswered or
  /// timed out.
  int? pickFor(String uid, int index) => answers[uid]?[index];

  /// One entry per question for [uid]. Unanswered questions are null.
  List<int?> picksFor(String uid) => [
    for (var i = 0; i < questionIds.length; i++) pickFor(uid, i),
  ];

  /// Whether both partners have answered question [index].
  bool bothAnswered(int index, String first, String second) =>
      hasAnswered(first, index) && hasAnswered(second, index);

  /// The first question not yet answered by both partners, or null when all
  /// are done.
  int? currentIndex(String first, String second) {
    for (var i = 0; i < questionIds.length; i++) {
      if (!bothAnswered(i, first, second)) return i;
    }
    return null;
  }

  /// Matching answers between the two partners across the round.
  int matchesBetween(String first, String second) =>
      countSameBrainMatches(picksFor(first), picksFor(second));

  /// Whether [uid] has joined the round.
  bool hasJoined(String uid) => joined.contains(uid);

  /// Whether the lobby may still be joined at [now].
  bool isLobbyOpen(DateTime now) =>
      isInsideLobbyWindow(invitedAt: invitedAt, now: now);
}
