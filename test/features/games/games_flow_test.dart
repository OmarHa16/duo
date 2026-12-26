import 'dart:io';
import 'dart:math';

import 'package:duo/core/config/clock.dart';
import 'package:duo/core/localization/app_locale_controller.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/ads/application/rewarded_ad_provider.dart';
import 'package:duo/features/ads/domain/rewarded_ad_service.dart';
import 'package:duo/features/games/application/games_providers.dart';
import 'package:duo/features/games/data/content_repository.dart';
import 'package:duo/features/games/data/in_memory_games_backend.dart';
import 'package:duo/features/games/domain/game_state.dart';
import 'package:duo/features/games/presentation/games_gate_sheet.dart';
import 'package:duo/features/games/presentation/games_hub_screen.dart';
import 'package:duo/features/games/presentation/guess_my_day_screen.dart';
import 'package:duo/features/games/presentation/would_you_rather_screen.dart';
import 'package:duo/features/home/application/home_providers.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/session_override.dart';
import '../../helpers/test_app.dart';
import '../ads/fake_rewarded_ad_service.dart';

const _couple = 'c1';
const _uid = 'ana';

final _fixedNow = DateTime(2026, 12, 8, 19);

GamesContent _content() => GamesContent(
  guessQuestions: parseGuessQuestions(
    File('assets/content/en/guess_my_day.json').readAsStringSync(),
  ),
  prompts: parseWyrPrompts(
    File('assets/content/en/would_you_rather.json').readAsStringSync(),
  ),
);

/// An ad that, once earned, reaches the backend the way AdMob's verified
/// callback does: the server counts it for the couple on that day.
RewardedAdService _serverBackedAds(InMemoryGamesBackend backend) {
  return FakeRewardedAdService(
    onServerReward: (userId, day) async {
      await backend.recordRewardedAd(coupleId: _couple, day: day);
    },
  );
}

/// Wraps [home] in a localized app that uses the same delegates as the real
/// app, with a paired user and [backend] behind the games providers.
Widget _host(
  Widget home,
  InMemoryGamesBackend backend, {
  RewardedAdService? ads,
}) => ProviderScope(
  overrides: [
    signedOutSession(),
    // The fake backend and the sheet must agree on today's date.
    clockProvider.overrideWithValue(() => _fixedNow),
    coupleIdProvider.overrideWithValue(_couple),
    selfUidProvider.overrideWithValue(_uid),
    gamesBackendProvider.overrideWithValue(backend),
    gamesContentProvider.overrideWith((ref) async => _content()),
    rewardedAdServiceProvider.overrideWithValue(
      ads ?? _serverBackedAds(backend),
    ),
  ],
  child: MaterialApp(
    locale: AppLocales.en,
    supportedLocales: AppLocales.supported,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      DefaultMaterialLocalizations.delegate,
      DefaultWidgetsLocalizations.delegate,
    ],
    home: home,
  ),
);

void main() {
  group('games hub', () {
    testWidgets('all five games start with a free round', (tester) async {
      // Tall enough that the lazy list builds every card.
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 2400);
      addTearDown(tester.view.resetPhysicalSize);
      final backend = InMemoryGamesBackend(now: () => _fixedNow);
      await tester.pumpWidget(_host(const GamesHubScreen(), backend));
      await settleFrames(tester);

      expect(find.text('Free round today'), findsNWidgets(5));
      expect(find.text('Coming soon'), findsNothing);
    });

    testWidgets('a used free round locks that game until ads unlock the day', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 2400);
      addTearDown(tester.view.resetPhysicalSize);
      final backend = InMemoryGamesBackend(now: () => _fixedNow);
      await tester.runAsync(
        () => backend.startRound(
          coupleId: _couple,
          uid: _uid,
          game: GameId.guessMyDay,
          day: '2026-12-08',
        ),
      );
      await tester.pumpWidget(_host(const GamesHubScreen(), backend));
      await settleFrames(tester);

      expect(find.text('Unlock today to play'), findsOneWidget);
      // The other four games still have their free rounds.
      expect(find.text('Free round today'), findsNWidgets(4));
    });
  });

  group('unlock gate', () {
    testWidgets('three ads unlock the day and close the sheet with true', (
      tester,
    ) async {
      final backend = InMemoryGamesBackend(now: () => _fixedNow);
      await tester.runAsync(
        () => backend.startRound(
          coupleId: _couple,
          uid: _uid,
          game: GameId.guessMyDay,
          day: '2026-12-08',
        ),
      );
      bool? result;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await showGamesGate(context);
                },
                child: const Text('open'),
              ),
            ),
          ),
          backend,
        ),
      );
      await settleFrames(tester);
      await tester.tap(find.text('open'));
      await settleFrames(tester);

      expect(find.text('0/3 ads watched'), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Watch an ad'));
        await settleFrames(tester);
      }

      expect(result, isTrue);
    });

    testWidgets('an ad closed before the reward does not count', (
      tester,
    ) async {
      final backend = InMemoryGamesBackend(now: () => _fixedNow);
      await tester.runAsync(
        () => backend.startRound(
          coupleId: _couple,
          uid: _uid,
          game: GameId.guessMyDay,
          day: '2026-12-08',
        ),
      );
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showGamesGate(context),
                child: const Text('open'),
              ),
            ),
          ),
          backend,
          ads: const FakeRewardedAdService(earn: false),
        ),
      );
      await settleFrames(tester);
      await tester.tap(find.text('open'));
      await settleFrames(tester);

      await tester.tap(find.text('Watch an ad'));
      await settleFrames(tester);

      expect(find.text('0/3 ads watched'), findsOneWidget);
      expect(
        find.text(
          'No ad to show right now. Watch a full ad to earn the unlock.',
        ),
        findsOneWidget,
      );
    });
  });

  group('Guess My Day', () {
    testWidgets('a full round shows a score at the end', (tester) async {
      final backend = InMemoryGamesBackend(now: () => _fixedNow);
      await tester.pumpWidget(
        _host(GuessMyDayScreen(random: Random(3)), backend),
      );
      await settleFrames(tester);

      await tester.tap(find.text("I'm ready"));
      await settleFrames(tester);
      for (var i = 0; i < 5; i++) {
        await _answerOnce(tester);
      }
      await tester.tap(find.text("I'm ready"));
      await settleFrames(tester);
      for (var i = 0; i < 5; i++) {
        await _answerOnce(tester);
      }

      expect(find.textContaining(' of 5 right'), findsOneWidget);
    });
  });

  group('Would You Rather', () {
    testWidgets('both partners answer ten cards and see the match count', (
      tester,
    ) async {
      final backend = InMemoryGamesBackend(now: () => _fixedNow);
      await tester.pumpWidget(
        _host(WouldYouRatherScreen(random: Random(5)), backend),
      );
      await settleFrames(tester);

      await tester.tap(find.text("I'm ready"));
      await settleFrames(tester);
      for (var i = 0; i < 10; i++) {
        await tester.tap(find.widgetWithText(FilledButton, 'Option A').first);
        await settleFrames(tester);
      }
      await tester.tap(find.text("I'm ready"));
      await settleFrames(tester);
      for (var i = 0; i < 10; i++) {
        await tester.tap(find.widgetWithText(FilledButton, 'Option B').first);
        await settleFrames(tester);
      }

      expect(find.textContaining('same brain'), findsOneWidget);
      expect(find.text('Different'), findsWidgets);
    });
  });
}

/// Answers the question on screen: taps Next for a slider, otherwise the
/// first option.
Future<void> _answerOnce(WidgetTester tester) async {
  final next = find.widgetWithText(FilledButton, 'Next');
  if (next.evaluate().isNotEmpty) {
    await tester.tap(next);
  } else {
    await tester.tap(find.byType(OutlinedButton).first);
  }
  await settleFrames(tester);
}
