import 'dart:async';

import 'package:duo/features/games/domain/game_state.dart';
import 'package:duo/features/games/presentation/games_gate_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

GamesState _count(int adsToday) => GamesState(adCountToday: adsToday);

void main() {
  group('waitForServerReward', () {
    test('returns the first state whose ad count rises above before', () async {
      final states = StreamController<GamesState>();
      final pending = waitForServerReward(
        states: states.stream,
        before: 1,
        wait: const Duration(seconds: 5),
      );

      states
        ..add(_count(1))
        ..add(_count(2));
      final confirmed = await pending;
      await states.close();

      expect(confirmed?.adCountToday, 2);
    });

    test('returns null when the server never confirms in time', () async {
      final states = StreamController<GamesState>();
      addTearDown(states.close);
      states.add(_count(0));

      final confirmed = await waitForServerReward(
        states: states.stream,
        before: 0,
        wait: const Duration(milliseconds: 50),
      );

      expect(confirmed, isNull);
    });

    test('returns null when the state stream ends without a rise', () async {
      final states = StreamController<GamesState>();
      final pending = waitForServerReward(
        states: states.stream,
        before: 0,
        wait: const Duration(seconds: 5),
      );

      states.add(_count(0));
      await states.close();

      expect(await pending, isNull);
    });
  });
}
