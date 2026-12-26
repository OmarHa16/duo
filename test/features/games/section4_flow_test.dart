import 'dart:io';
import 'dart:math';

import 'package:duo/core/localization/app_locale_controller.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/games/data/story_bank.dart';
import 'package:duo/features/games/presentation/story_builder_screen.dart';
import 'package:duo/features/games/presentation/two_truths_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/session_override.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The English story bank, read from the same file the app ships.
StoryBank _bank() => parseStoryBank(
  File('assets/content/en/story_builder.json').readAsStringSync(),
);

/// Wraps [home] in a localized app, the same way the real app does.
Widget _host(Widget home) => ProviderScope(
  overrides: [signedOutSession()],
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
  group('Two Truths & a Lie', () {
    testWidgets('a full round: write, hand over, guess the lie, reveal', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const TwoTruthsScreen()));

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'I ran a marathon');
      await tester.enterText(fields.at(1), 'I hate pizza');
      await tester.enterText(fields.at(2), 'I met you in May');
      await tester.tap(find.widgetWithText(ChoiceChip, '2'));
      await tester.pump();
      await tester.tap(find.text(_en.twoTruthsSubmit));
      await tester.pump();

      // Hand the phone over, then the guesser picks statement 2 (the lie).
      await tester.tap(find.text(_en.gamesReady));
      await tester.pump();
      expect(find.text(_en.twoTruthsGuessTitle), findsOneWidget);
      await tester.tap(find.text('I hate pizza'));
      await tester.pump();

      expect(find.text(_en.twoTruthsRightGuess), findsOneWidget);
      expect(find.text(_en.twoTruthsRevealLie(2)), findsOneWidget);
    });

    testWidgets('a wrong guess is revealed as wrong', (tester) async {
      await tester.pumpWidget(_host(const TwoTruthsScreen()));

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'a');
      await tester.enterText(fields.at(1), 'b');
      await tester.enterText(fields.at(2), 'c');
      await tester.tap(find.widgetWithText(ChoiceChip, '3'));
      await tester.pump();
      await tester.tap(find.text(_en.twoTruthsSubmit));
      await tester.pump();
      await tester.tap(find.text(_en.gamesReady));
      await tester.pump();
      await tester.tap(find.text('a'));
      await tester.pump();

      expect(find.text(_en.twoTruthsWrongGuess), findsOneWidget);
    });

    testWidgets('refuses to hide the lie until all three are filled in', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const TwoTruthsScreen()));

      await tester.tap(find.text(_en.twoTruthsSubmit));
      await tester.pump();

      expect(find.text(_en.twoTruthsError), findsOneWidget);
      expect(find.text(_en.twoTruthsGuessTitle), findsNothing);
    });

    testWidgets('the error clears as soon as a statement is typed', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const TwoTruthsScreen()));

      await tester.tap(find.text(_en.twoTruthsSubmit));
      await tester.pump();
      expect(find.text(_en.twoTruthsError), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'I have a dog');
      await tester.pump();

      expect(find.text(_en.twoTruthsError), findsNothing);
    });
  });

  group('Story Builder', () {
    testWidgets('a turn adds a sentence and moves the story on', (
      tester,
    ) async {
      // The bank is loaded through rootBundle, which needs real async time.
      await tester.pumpWidget(
        _host(StoryBuilderScreen(random: Random(1), bank: _bank())),
      );

      expect(find.text(_en.storyBuilderTurnOf(1, 8)), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'They laughed.');
      await tester.tap(find.text(_en.storyBuilderAdd));
      await tester.pump();

      expect(find.text(_en.storyBuilderTurnOf(1, 8)), findsNothing);
      expect(find.text(_en.gamesReady), findsOneWidget);

      await tester.tap(find.text(_en.gamesReady));
      await tester.pump();

      expect(find.text(_en.storyBuilderTurnOf(2, 8)), findsOneWidget);
      expect(find.text('They laughed.'), findsOneWidget);
    });

    testWidgets('an empty sentence is refused', (tester) async {
      await tester.pumpWidget(
        _host(StoryBuilderScreen(random: Random(1), bank: _bank())),
      );

      await tester.tap(find.text(_en.storyBuilderAdd));
      await tester.pump();

      expect(find.text(_en.storyBuilderEmpty), findsOneWidget);
      expect(find.text(_en.storyBuilderTurnOf(1, 8)), findsOneWidget);
    });
  });
}
