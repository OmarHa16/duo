// Long-distance Would You Rather round state. Pure Dart. The server enforces
// the same rules in functions/src/games.ts; this file only reads and reasons
// about them.

/// Cards in one long-distance Would You Rather round. Mirrors wyr_logic.ts.
const int wyrCardCount = 10;

/// How long the partner has to join an invite. Mirrors the server window.
const Duration wyrLobbyWindow = Duration(minutes: 5);

/// Where a Would You Rather round stands.
enum WyrStatus {
  /// Invited by one partner; waiting for the other to join in the window.
  lobby,

  /// Both partners joined and are picking.
  playing,

  /// Every card has a pick from both partners.
  done;

  /// Reads a stored status key. Returns null for unknown keys.
  static WyrStatus? fromKey(String? key) => switch (key) {
    'lobby' => WyrStatus.lobby,
    'playing' => WyrStatus.playing,
    'done' => WyrStatus.done,
    _ => null,
  };
}

/// The couple's current Would You Rather round.
///
/// [picks] is only filled once the round is done: before that, each partner
/// can read only their own picks, from a separate document.
class WyrRound {
  /// Creates a round snapshot. Lists and maps are copied and made unmodifiable.
  WyrRound({
    required this.roundId,
    required this.status,
    required this.invitedBy,
    required this.invitedAt,
    required List<String> joined,
    required List<String> cardIds,
    required Map<String, Map<int, int>> picks,
  }) : joined = List.unmodifiable(joined),
       cardIds = List.unmodifiable(cardIds),
       picks = Map.unmodifiable(<String, Map<int, int>>{
         for (final entry in picks.entries)
           entry.key: Map<int, int>.unmodifiable(entry.value),
       });

  /// Id of this round. Used to find each partner's picks document.
  final String roundId;

  /// Current status.
  final WyrStatus status;

  /// Uid of the partner who sent the invite.
  final String invitedBy;

  /// When the invite was sent. The lobby closes after [wyrLobbyWindow].
  final DateTime invitedAt;

  /// Uids that have joined, in join order.
  final List<String> joined;

  /// Card ids in this round, in play order.
  final List<String> cardIds;

  /// Picks per uid, keyed by card index. Empty until the round is done.
  final Map<String, Map<int, int>> picks;

  /// Whether [uid] has joined the round.
  bool hasJoined(String uid) => joined.contains(uid);

  /// Whether the lobby may still be joined at [now].
  bool isLobbyOpen(DateTime now) => !now.isAfter(invitedAt.add(wyrLobbyWindow));

  /// Matching picks between [first] and [second] across the round. Only
  /// meaningful once the round is done.
  int matchesBetween(String first, String second) {
    var matches = 0;
    for (var i = 0; i < cardIds.length; i++) {
      final a = picks[first]?[i];
      final b = picks[second]?[i];
      if (a != null && a == b) matches++;
    }
    return matches;
  }
}
