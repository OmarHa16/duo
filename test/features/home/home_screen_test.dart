import 'package:duo/features/auth/data/in_memory_duo_backend.dart';
import 'package:duo/features/auth/domain/user_profile.dart';
import 'package:duo/features/home/domain/home_models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// A backend with Ana and Ben already paired.
Future<({InMemoryDuoBackend backend, String ana, String ben, String coupleId})>
pairedBackend() async {
  final backend = InMemoryDuoBackend();
  final ana = await backend.signInWithGoogle();
  final ben = await backend.signInWithGoogle();
  await backend.saveProfile(
    UserProfile(uid: ana, displayName: 'Ana', onboarded: true),
  );
  await backend.saveProfile(
    UserProfile(uid: ben, displayName: 'Ben', onboarded: true),
  );
  final code = await backend.createPairingCode(ana);
  await backend.confirmPairing(code.code, ben);
  final coupleId = (await backend.getProfile(ana))!.coupleId!;
  return (backend: backend, ana: ana, ben: ben, coupleId: coupleId);
}

/// Pumps the app as Ana, signed in and paired.
Future<void> pumpAsAna(
  WidgetTester tester,
  ({InMemoryDuoBackend backend, String ana, String ben, String coupleId}) pair,
) async {
  await tester.pumpWidget(
    await buildTestApp(
      backend: pair.backend,
      prefs: {'session_uid': pair.ana},
      splashReady: true,
    ),
  );
  await settleFrames(tester);
}

void main() {
  testWidgets('offers to suggest a meetup when none is set', (tester) async {
    final pair = await pairedBackend();

    await pumpAsAna(tester, pair);

    expect(find.text('Suggest a meetup'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('shows the partner mood once they set it', (tester) async {
    final pair = await pairedBackend();
    await pair.backend.setMood(
      coupleId: pair.coupleId,
      uid: pair.ben,
      mood: Mood.happy,
    );

    await pumpAsAna(tester, pair);

    expect(find.text('Happy'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('starts the countdown once the partner agrees', (tester) async {
    final pair = await pairedBackend();
    await pair.backend.proposeMeetup(
      coupleId: pair.coupleId,
      uid: pair.ana,
      dateTime: DateTime.now().add(const Duration(days: 2)),
      locationLabel: 'Our café',
    );
    await pair.backend.agreeMeetup(coupleId: pair.coupleId, uid: pair.ben);

    await pumpAsAna(tester, pair);

    expect(find.text('DAYS'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('hides the affection card for both when the partner hides it', (
    tester,
  ) async {
    final pair = await pairedBackend();
    await pair.backend.setAffectionCardHidden(uid: pair.ben, hidden: true);

    await pumpAsAna(tester, pair);

    expect(find.text('Closeness needs'), findsNothing);
    expect(find.textContaining('has hidden this card'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('shows the partner affection level', (tester) async {
    final pair = await pairedBackend();
    await pair.backend.setAffection(
      coupleId: pair.coupleId,
      uid: pair.ben,
      level: 4,
    );

    await pumpAsAna(tester, pair);

    expect(find.text('Need quality time'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('saves the mood picked in the mood sheet', (tester) async {
    final pair = await pairedBackend();

    await pumpAsAna(tester, pair);
    await tester.tap(find.text('Update my mood'));
    await settleFrames(tester);
    await tester.tap(find.textContaining('Calm'));
    await settleFrames(tester);

    // Read the stream outside fake-async, or it never completes.
    final moods = await tester.runAsync(
      () => pair.backend.watchMoods(pair.coupleId).first,
    );
    expect(moods?[pair.ana]?.mood, Mood.calm);
    await tester.pumpWidget(const SizedBox());
  });
}
