import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:duo/features/games/data/guess_round_backend.dart';
import 'package:duo/features/games/domain/guess_round.dart';

/// Firebase implementation of [GuessRoundBackend].
///
/// The round is `couples/{id}/guessRounds/current`; answers sit in its
/// `answers/{uid}` subcollection. The callables are the only writers.
class FirebaseGuessRoundBackend implements GuessRoundBackend {
  /// Creates the backend. [region] must match the deployed functions.
  FirebaseGuessRoundBackend({
    required this.region,
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Cloud Functions region, for example `us-central1`.
  final String region;

  final FirebaseFirestore _firestore;

  FirebaseFunctions get _callable =>
      FirebaseFunctions.instanceFor(region: region);

  DocumentReference<Map<String, dynamic>> _roundRef(String coupleId) =>
      _firestore
          .collection('couples')
          .doc(coupleId)
          .collection('guessRounds')
          .doc('current');

  @override
  Stream<GuessRound?> watchRound(String coupleId) =>
      _roundRef(coupleId).snapshots().map(_roundFrom);

  @override
  Stream<List<int>?> watchAnswers({
    required String coupleId,
    required String answererUid,
  }) {
    return _roundRef(coupleId)
        .collection('answers')
        .doc(answererUid)
        .snapshots()
        .map((snap) => _intList(snap.data()?['values']))
        // Before the round is done the guesser's read is refused; treat that
        // as "not readable yet" rather than an error.
        .handleError((Object _) {});
  }

  @override
  Future<void> invite({
    required String coupleId,
    required String uid,
    required List<int> questionIds,
  }) => _call('inviteGuessRound', {'questionIds': questionIds});

  @override
  Future<void> join({required String coupleId, required String uid}) =>
      _call('joinGuessRound', const {});

  @override
  Future<void> submitAnswers({
    required String coupleId,
    required String uid,
    required List<int> values,
  }) => _call('submitGuessAnswers', {'values': values});

  @override
  Future<void> submitGuesses({
    required String coupleId,
    required String uid,
    required List<int> values,
  }) => _call('submitGuesses', {'values': values});

  /// Calls a callable and turns a refusal into a [GuessRoundException].
  Future<void> _call(String name, Map<String, Object?> data) async {
    try {
      await _callable.httpsCallable(name).call<dynamic>(data);
    } on FirebaseFunctionsException catch (error) {
      throw GuessRoundException(error.message ?? 'unknown');
    }
  }

  /// Reads the round. A document missing its invite time or status reads as
  /// no round, so a half-written document never shows a broken screen.
  GuessRound? _roundFrom(DocumentSnapshot<Map<String, dynamic>> snap) {
    final data = snap.data();
    if (data == null) return null;
    final status = GuessRoundStatus.fromKey(data['status'] as String?);
    final invitedBy = data['invitedBy'] as String?;
    if (status == null || invitedBy == null) return null;
    return GuessRound(
      status: status,
      invitedBy: invitedBy,
      joined: [for (final uid in data['joined'] as List? ?? const []) '$uid'],
      questionIds: _intList(data['questionIds']) ?? const [],
      guesses: _intList(data['guesses']),
    );
  }

  List<int>? _intList(Object? raw) {
    if (raw is! List) return null;
    return [for (final value in raw) value as int];
  }
}
