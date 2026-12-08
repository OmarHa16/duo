import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:duo/features/games/data/games_backend.dart';
import 'package:duo/features/games/domain/game_state.dart';
import 'package:duo/features/games/domain/round_access.dart';

/// Firebase implementation of [GamesBackend].
///
/// Reads come from `couples/{id}` plus its `gameStates` and `adProgress`
/// subcollections. Writes go through the `startGameRound` and
/// `recordRewardedAd` callables, which decide access on the server. Clients
/// cannot write these documents (see `firestore.rules`).
class FirebaseGamesBackend implements GamesBackend {
  /// Creates the backend. [region] must match the deployed functions.
  FirebaseGamesBackend({
    required this.region,
    FirebaseFirestore? firestore,
    DateTime Function()? clock,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _clock = clock ?? DateTime.now;

  /// Cloud Functions region, for example `us-central1`.
  final String region;

  final FirebaseFirestore _firestore;
  final DateTime Function() _clock;

  FirebaseFunctions get _callable =>
      FirebaseFunctions.instanceFor(region: region);

  CollectionReference<Map<String, dynamic>> get _couples =>
      _firestore.collection('couples');

  /// Combines the couple, game-state and today's ad-progress snapshots into
  /// one [GamesState] stream. Emits whenever any of the three changes.
  @override
  Stream<GamesState> watchGamesState(String coupleId) {
    final couple = _couples.doc(coupleId);
    final today = dayKey(_clock());
    final subscriptions = <StreamSubscription<Object?>>[];
    var premium = false;
    var freeUsed = <GameId>{};
    var adCount = 0;
    late final StreamController<GamesState> controller;

    void emit() {
      if (controller.isClosed) return;
      controller.add(
        GamesState(
          freeRoundsUsed: freeUsed,
          adCountToday: adCount,
          premium: premium,
        ),
      );
    }

    controller = StreamController<GamesState>(
      onListen: () {
        subscriptions
          ..add(
            couple.snapshots().listen((snap) {
              premium = snap.data()?['premium'] == true;
              emit();
            }, onError: controller.addError),
          )
          ..add(
            couple.collection('gameStates').snapshots().listen((snap) {
              freeUsed = _freeUsedFrom(snap);
              emit();
            }, onError: controller.addError),
          )
          ..add(
            couple.collection('adProgress').doc(today).snapshots().listen((
              snap,
            ) {
              adCount = (snap.data()?['adCount'] as int?) ?? 0;
              emit();
            }, onError: controller.addError),
          );
      },
      onCancel: () async {
        for (final subscription in subscriptions) {
          await subscription.cancel();
        }
      },
    );
    return controller.stream;
  }

  /// Asks the server to record one rewarded ad for [day]. The server derives
  /// the couple from the signed-in user, so [coupleId] is not sent.
  @override
  Future<int> recordRewardedAd({
    required String coupleId,
    required String day,
  }) async {
    final result = await _callable
        .httpsCallable('recordRewardedAd')
        .call<dynamic>({'day': day});
    final raw = result.data;
    if (raw is! Map || raw['adCount'] is! int) {
      throw StateError('recordRewardedAd returned no adCount.');
    }
    return raw['adCount'] as int;
  }

  /// Asks the server to start a round. The server consumes the free round or
  /// checks the day unlock, and maps a locked round to `roundLocked`.
  @override
  Future<void> startRound({
    required String coupleId,
    required String uid,
    required GameId game,
    required String day,
  }) async {
    try {
      await _callable.httpsCallable('startGameRound').call<dynamic>({
        'game': game.key,
        'day': day,
      });
    } on FirebaseFunctionsException catch (error) {
      if (error.message == 'roundLocked') {
        throw RoundNotAllowedException(game);
      }
      rethrow;
    }
  }

  Set<GameId> _freeUsedFrom(QuerySnapshot<Map<String, dynamic>> snap) {
    final used = <GameId>{};
    for (final doc in snap.docs) {
      if (doc.data()['freeRoundUsed'] != true) continue;
      for (final game in GameId.values) {
        if (game.key == doc.id) used.add(game);
      }
    }
    return used;
  }
}
