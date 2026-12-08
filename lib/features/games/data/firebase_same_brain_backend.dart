import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:duo/features/games/data/same_brain_backend.dart';
import 'package:duo/features/games/domain/same_brain_round.dart';

/// Firebase implementation of [SameBrainBackend].
///
/// The round lives in one document, `couples/{id}/sameBrainRounds/current`.
/// Clients read it; the `inviteSameBrain`, `joinSameBrain` and
/// `submitSameBrainPick` callables write it, so the lobby window and the
/// one-answer-per-question rule are enforced on the server.
class FirebaseSameBrainBackend implements SameBrainBackend {
  /// Creates the backend. [region] must match the deployed functions.
  FirebaseSameBrainBackend({required this.region, FirebaseFirestore? firestore})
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
        .collection('sameBrainRounds')
        .doc('current');
  }

  @override
  Stream<SameBrainRound?> watchRound(String coupleId) {
    return _roundRef(coupleId).snapshots().map(_roundFrom);
  }

  @override
  Future<void> invite({
    required String coupleId,
    required String uid,
    required List<int> questionIds,
  }) => _call('inviteSameBrain', {'questionIds': questionIds});

  @override
  Future<void> join({required String coupleId, required String uid}) =>
      _call('joinSameBrain', const {});

  @override
  Future<void> submitPick({
    required String coupleId,
    required String uid,
    required int index,
    required int? pick,
  }) => _call('submitSameBrainPick', {'index': index, 'pick': pick});

  /// Calls a callable and turns a refusal into a [SameBrainException] keyed by
  /// the server message.
  Future<void> _call(String name, Map<String, Object?> data) async {
    try {
      await _callable.httpsCallable(name).call<dynamic>(data);
    } on FirebaseFunctionsException catch (error) {
      throw SameBrainException(error.message ?? 'unknown');
    }
  }

  /// Reads the round document. A document still waiting on its server
  /// timestamp, or with an unknown status, reads as no round.
  SameBrainRound? _roundFrom(DocumentSnapshot<Map<String, dynamic>> snap) {
    final data = snap.data();
    if (data == null) return null;
    final status = SameBrainStatus.fromKey(data['status'] as String?);
    final invitedAt = data['invitedAt'] as Timestamp?;
    final invitedBy = data['invitedBy'] as String?;
    if (status == null || invitedAt == null || invitedBy == null) return null;
    return SameBrainRound(
      status: status,
      invitedBy: invitedBy,
      invitedAt: invitedAt.toDate(),
      joined: [for (final uid in data['joined'] as List? ?? const []) '$uid'],
      questionIds: [
        for (final index in data['questionIds'] as List? ?? const [])
          index as int,
      ],
      answers: _answersFrom(data['answers']),
    );
  }

  Map<String, Map<int, int?>> _answersFrom(Object? raw) {
    if (raw is! Map) return const {};
    return {
      for (final entry in raw.entries)
        '${entry.key}': {
          for (final pick in (entry.value as Map).entries)
            int.parse('${pick.key}'): pick.value as int?,
        },
    };
  }
}
