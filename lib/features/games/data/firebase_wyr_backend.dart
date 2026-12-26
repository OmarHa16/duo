import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:duo/features/games/data/wyr_backend.dart';
import 'package:duo/features/games/domain/wyr_round.dart';

/// Firebase implementation of [WyrBackend].
///
/// The round lives in `couples/{id}/wyrRounds/current`. Each partner's picks
/// live in `couples/{id}/wyrAnswers/{roundId}_{uid}`, readable only by that
/// partner. The `inviteWyr`, `joinWyr` and `submitWyrPick` callables write
/// both.
class FirebaseWyrBackend implements WyrBackend {
  /// Creates the backend. [region] must match the deployed functions.
  FirebaseWyrBackend({required this.region, FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Cloud Functions region, for example `us-central1`.
  final String region;

  final FirebaseFirestore _firestore;

  FirebaseFunctions get _callable =>
      FirebaseFunctions.instanceFor(region: region);

  DocumentReference<Map<String, dynamic>> _roundRef(String coupleId) {
    return _firestore
        .collection('couples')
        .doc(coupleId)
        .collection('wyrRounds')
        .doc('current');
  }

  @override
  Stream<WyrRound?> watchRound(String coupleId) {
    return _roundRef(coupleId).snapshots().map(_roundFrom);
  }

  @override
  Stream<Map<int, int>> watchMyPicks({
    required String coupleId,
    required String roundId,
    required String uid,
  }) {
    final ref = _firestore
        .collection('couples')
        .doc(coupleId)
        .collection('wyrAnswers')
        .doc('${roundId}_$uid');
    return ref.snapshots().map((snap) => _picksFrom(snap.data()));
  }

  @override
  Future<void> invite({
    required String coupleId,
    required String uid,
    required List<String> cardIds,
  }) => _call('inviteWyr', {'cardIds': cardIds});

  @override
  Future<void> join({required String coupleId, required String uid}) =>
      _call('joinWyr', const {});

  @override
  Future<void> submitPick({
    required String coupleId,
    required String uid,
    required int index,
    required int choice,
  }) => _call('submitWyrPick', {'index': index, 'choice': choice});

  /// Calls a callable and turns a refusal into a [WyrException] keyed by the
  /// server message.
  Future<void> _call(String name, Map<String, Object?> data) async {
    try {
      await _callable.httpsCallable(name).call<dynamic>(data);
    } on FirebaseFunctionsException catch (error) {
      throw WyrException(error.message ?? 'unknown');
    }
  }

  /// Reads the round document. A document still waiting on its server
  /// timestamp, or with an unknown status, reads as no round.
  WyrRound? _roundFrom(DocumentSnapshot<Map<String, dynamic>> snap) {
    final data = snap.data();
    if (data == null) return null;
    final status = WyrStatus.fromKey(data['status'] as String?);
    final roundId = data['roundId'] as String?;
    final invitedAt = data['invitedAt'] as Timestamp?;
    final invitedBy = data['invitedBy'] as String?;
    if (status == null ||
        roundId == null ||
        invitedAt == null ||
        invitedBy == null) {
      return null;
    }
    return WyrRound(
      roundId: roundId,
      status: status,
      invitedBy: invitedBy,
      invitedAt: invitedAt.toDate(),
      joined: [for (final uid in data['joined'] as List? ?? const []) '$uid'],
      cardIds: [for (final id in data['cardIds'] as List? ?? const []) '$id'],
      picks: _allPicksFrom(data['picks']),
    );
  }

  Map<String, Map<int, int>> _allPicksFrom(Object? raw) {
    if (raw is! Map) return const {};
    return {
      for (final entry in raw.entries)
        '${entry.key}': _picksFrom(
          entry.value is Map
              ? Map<String, dynamic>.from(entry.value as Map)
              : null,
        ),
    };
  }

  /// Picks stored as `{"0": 1, "3": 0}`. Non-numeric keys (uid, roundId) are
  /// skipped.
  Map<int, int> _picksFrom(Map<String, dynamic>? data) {
    if (data == null) return const {};
    return {
      for (final entry in data.entries)
        if (int.tryParse(entry.key) != null && entry.value is int)
          int.parse(entry.key): entry.value as int,
    };
  }
}
