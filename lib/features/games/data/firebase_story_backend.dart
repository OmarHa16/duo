import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:duo/features/games/data/story_backend.dart';
import 'package:duo/features/games/domain/story_round.dart';

/// Firebase implementation of [StoryBackend]. Reads
/// `couples/{id}/storyRounds/current`; writes go through the
/// `startStoryRound` and `playStoryTurn` callables.
class FirebaseStoryBackend implements StoryBackend {
  /// Creates the backend. [region] must match the deployed functions.
  FirebaseStoryBackend({required this.region, FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Cloud Functions region, for example `us-central1`.
  final String region;

  final FirebaseFirestore _firestore;

  FirebaseFunctions get _callable =>
      FirebaseFunctions.instanceFor(region: region);

  @override
  Stream<StoryRound?> watchRound(String coupleId) => _firestore
      .collection('couples')
      .doc(coupleId)
      .collection('storyRounds')
      .doc('current')
      .snapshots()
      .map((snap) => _roundFrom(snap.data()));

  @override
  Future<void> startRound({
    required String coupleId,
    required String uid,
    required String seedText,
    required String genre,
    required List<String> options,
  }) => _call('startStoryRound', {
    'seedText': seedText,
    'genre': genre,
    'options': options,
  });

  @override
  Future<void> playTurn({
    required String coupleId,
    required String uid,
    required List<String> nextOptions,
    String? sentence,
    int? branchIndex,
  }) => _call('playStoryTurn', {
    'sentence': sentence,
    'branchIndex': branchIndex,
    'nextOptions': nextOptions,
  });

  Future<void> _call(String name, Map<String, Object?> data) async {
    try {
      await _callable.httpsCallable(name).call<dynamic>(data);
    } on FirebaseFunctionsException catch (error) {
      throw StoryException(error.message ?? 'unknown');
    }
  }

  /// Reads a story document. A document with an unknown status, or one still
  /// missing a field, reads as no story.
  StoryRound? _roundFrom(Map<String, dynamic>? data) {
    if (data == null) return null;
    final status = StoryRoundStatus.fromKey(data['status'] as String?);
    final roundId = data['roundId'] as String?;
    final players = (data['players'] as List<dynamic>?)?.cast<String>();
    final seedText = data['seedText'] as String?;
    if (status == null ||
        roundId == null ||
        players == null ||
        seedText == null) {
      return null;
    }
    final options = (data['options'] as List<dynamic>? ?? const [])
        .cast<String>();
    final turns = [
      for (final raw in (data['turns'] as List<dynamic>? ?? const []))
        StoryRoundTurn(
          uid: (raw as Map<dynamic, dynamic>)['uid'] as String,
          text: raw['text'] as String,
        ),
    ];
    return StoryRound(
      roundId: roundId,
      status: status,
      players: players,
      seedText: seedText,
      options: options,
      turns: turns,
    );
  }
}
