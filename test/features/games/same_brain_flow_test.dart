import 'dart:io';
import 'dart:math';

import 'package:duo/core/config/clock.dart';
import 'package:duo/core/localization/app_locale_controller.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/games/application/games_providers.dart';
import 'package:duo/features/games/data/content_repository.dart';
import 'package:duo/features/games/data/in_memory_same_brain_backend.dart';
import 'package:duo/features/games/presentation/same_brain_question_card.dart';
import 'package:duo/features/games/presentation/same_brain_screen.dart';
import 'package:duo/features/home/application/home_providers.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/session_override.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// Wraps the screen with the couple, the signed-in user, a fixed clock, the
/// in-memory backend and the English question bank.
Widget _host(InMemorySameBrainBackend backend, DateTime Function() clock) {
  return ProviderScope(
    overrides: [
      signedOutSession(),
      clockProvider.overrideWithValue(clock),
      coupleIdProvider.overrideWithValue('couple-1'),
      selfUidProvider.overrideWithValue('me'),
      sameBrainBackendProvider.overrideWithValue(backend),
      sameBrainQuestionsProvider.overrideWith(
        (ref) async => parseSameBrainQuestions(
          File('assets/content/en/same_brain.json').readAsStringSync(),
        ),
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
      home: SameBrainScreen(random: Random(4)),
    ),
  );
}

/// Lets the in-memory backend's streams and futures deliver their results.
Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 5)),
  );
  await tester.pump();
}

void main() {
  testWidgets('invite, partner joins, and the first question appears', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 12, 8, 12);
    final backend = InMemorySameBrainBackend(now: () => now);
    await tester.pumpWidget(_host(backend, () => now));
    await _settle(tester);

    expect(find.text(_en.sameBrainInvite), findsOneWidget);
    await tester.tap(find.text(_en.sameBrainInvite));
    await _settle(tester);
    expect(find.text(_en.sameBrainWaiting), findsOneWidget);

    await tester.runAsync(
      () => backend.join(coupleId: 'couple-1', uid: 'partner'),
    );
    await _settle(tester);
    expect(find.byType(SameBrainQuestionCard), findsOneWidget);
    expect(find.text(_en.sameBrainQuestionOf(1, 10)), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a partner invite offers to join, and joining starts the round', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 12, 8, 12);
    final backend = InMemorySameBrainBackend(now: () => now);
    await backend.invite(
      coupleId: 'couple-1',
      uid: 'partner',
      questionIds: const [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    );
    await tester.pumpWidget(_host(backend, () => now));
    await _settle(tester);

    expect(find.text(_en.sameBrainJoinInvite), findsOneWidget);
    await tester.tap(find.text(_en.sameBrainJoin));
    await _settle(tester);
    expect(find.byType(SameBrainQuestionCard), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an invite older than five minutes is shown as expired', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 12, 8, 12);
    final backend = InMemorySameBrainBackend(now: () => now);
    await backend.invite(
      coupleId: 'couple-1',
      uid: 'partner',
      questionIds: const [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    );
    final later = now.add(const Duration(minutes: 6));
    await tester.pumpWidget(_host(backend, () => later));
    await _settle(tester);

    expect(find.text(_en.sameBrainExpired), findsOneWidget);
    expect(find.text(_en.sameBrainInvite), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}
