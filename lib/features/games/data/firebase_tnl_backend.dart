import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:duo/features/games/data/tnl_backend.dart';
import 'package:duo/features/games/domain/tnl_round.dart';

/// Firebase implementation of [TnlBackend].
///
/// Reads the round from `couples/{id}/tnlRounds/current`. Writes go through
/// the `submitTnlRound` and `guessTnl` callables. The lie's index is never
/// read by the client; it is copied onto the round only once the guess is in.
class FirebaseTnlBackend implements TnlBackend {
  /// Creates the backend. [region] must match the deployed functions.
  FirebaseTnlBackend({required this.region, FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Cloud Functions region, for example `us-central1`.
  final String region;

  final FirebaseFirestore _firestore;

  FirebaseFunctions get _callable =>
      FirebaseFunctions.instanceFor(region: region);

  @override
  Stream<TnlRound?> watchRound(String coupleId) => _firestore
      .collection('couples')
      .doc(coupleId)
      .collection('tnlRounds')
      .doc('current')
      .snapshots()
      .map((snap) => _roundFrom(snap.data()));

  @override
  Future<void> submit({
    required String coupleId,
    required String uid,
    required List<String> statements,
    required int lieIndex,
  }) =>
      _call('submitTnlRound', {'statements': statements, 'lieIndex': lieIndex});

  @override
  Future<void> guess({
    required String coupleId,
    required String uid,
    required int index,
  }) => _call('guessTnl', {'index': index});

  /// Calls a callable and turns a refusal into a [TnlException] keyed by the
  /// server message.
  Future<void> _call(String name, Map<String, Object?> data) async {
    try {
      await _callable.httpsCallable(name).call<dynamic>(data);
    } on FirebaseFunctionsException catch (error) {
      throw TnlException(error.message ?? 'unknown');
    }
  }

  /// Reads a round document. A document with an unknown status, or one still
  /// missing a field, reads as no round.
  TnlRound? _roundFrom(Map<String, dynamic>? data) {
    if (data == null) return null;
    final status = TnlStatus.fromKey(data['status'] as String?);
    final roundId = data['roundId'] as String?;
    final writerUid = data['writerUid'] as String?;
    final statements = (data['statements'] as List<dynamic>?)?.cast<String>();
    if (status == null ||
        roundId == null ||
        writerUid == null ||
        statements == null) {
      return null;
    }
    return TnlRound(
      roundId: roundId,
      status: status,
      writerUid: writerUid,
      statements: statements,
      guessedIndex: data['guessedIndex'] as int?,
      lieIndex: data['lieIndex'] as int?,
    );
  }
}
