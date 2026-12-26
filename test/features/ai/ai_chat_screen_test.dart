import 'package:duo/core/localization/app_locale_controller.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/ai/application/ai_chat_controller.dart';
import 'package:duo/features/ai/data/in_memory_ai_backend.dart';
import 'package:duo/features/ai/presentation/ai_chat_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/session_override.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

Widget _app(InMemoryAiBackend backend) {
  return ProviderScope(
    overrides: [
      signedOutSession(),
      aiBackendProvider.overrideWithValue(backend),
    ],
    child: const MaterialApp(
      locale: AppLocales.en,
      supportedLocales: AppLocales.supported,
      localizationsDelegates: [
        AppLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      home: AiChatScreen(),
    ),
  );
}

void main() {
  testWidgets('sending a message shows the reply', (tester) async {
    await tester.pumpWidget(_app(InMemoryAiBackend()));
    expect(find.text(_en.aiIntro), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'We argued about the dishes',
    );
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(find.text('We argued about the dishes'), findsOneWidget);
    expect(find.textContaining('slow down'), findsOneWidget);
  });

  testWidgets(
    'a blocked second session shows the upgrade card and keeps the text',
    (tester) async {
      final backend = InMemoryAiBackend();
      await tester.pumpWidget(_app(backend));
      await tester.enterText(find.byType(TextField), 'first');
      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle();

      // A fresh screen starts a new session, which a free user cannot do.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(backend));
      await tester.enterText(find.byType(TextField), 'second try');
      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle();

      expect(find.text(_en.aiUpgradeTitle), findsOneWidget);
      expect(find.text('second try'), findsOneWidget);
    },
  );
}
