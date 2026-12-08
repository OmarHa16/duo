import 'package:duo/features/auth/data/in_memory_duo_backend.dart';
import 'package:duo/features/auth/domain/user_profile.dart';
import 'package:duo/features/home/domain/home_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InMemoryDuoBackend backend;
  late String ana;
  late String ben;
  late String coupleId;

  setUp(() async {
    backend = InMemoryDuoBackend(clock: () => DateTime(2026, 6, 1, 12));
    ana = await backend.signInWithGoogle();
    ben = await backend.signInWithGoogle();
    await backend.saveProfile(
      UserProfile(uid: ana, displayName: 'Ana', onboarded: true),
    );
    await backend.saveProfile(
      UserProfile(uid: ben, displayName: 'Ben', onboarded: true),
    );
    final code = await backend.createPairingCode(ana);
    await backend.confirmPairing(code.code, ben);
    coupleId = (await backend.getProfile(ana))!.coupleId!;
  });

  group('meetups', () {
    test('partner can agree to a suggested meetup', () async {
      final when = DateTime(2026, 6, 20, 19);
      await backend.proposeMeetup(
        coupleId: coupleId,
        uid: ana,
        dateTime: when,
        locationLabel: '  Our café  ',
      );

      await backend.agreeMeetup(coupleId: coupleId, uid: ben);

      final meetup = (await backend.watchCouple(coupleId).first).meetup;
      expect(meetup.status, MeetupStatus.agreed);
      expect(meetup.dateTime, when);
      expect(meetup.locationLabel, 'Our café');
      expect(meetup.proposedBy, ana);
    });

    test('suggester cannot agree to their own suggestion', () async {
      await backend.proposeMeetup(
        coupleId: coupleId,
        uid: ana,
        dateTime: DateTime(2026, 6, 20, 19),
        locationLabel: 'Park',
      );

      await expectLater(
        backend.agreeMeetup(coupleId: coupleId, uid: ana),
        throwsStateError,
      );
    });

    test('agreeing with nothing proposed is refused', () async {
      await expectLater(
        backend.agreeMeetup(coupleId: coupleId, uid: ben),
        throwsStateError,
      );
    });

    test('a new suggestion replaces an agreed meetup', () async {
      await backend.proposeMeetup(
        coupleId: coupleId,
        uid: ana,
        dateTime: DateTime(2026, 6, 20, 19),
        locationLabel: 'Park',
      );
      await backend.agreeMeetup(coupleId: coupleId, uid: ben);

      await backend.proposeMeetup(
        coupleId: coupleId,
        uid: ben,
        dateTime: DateTime(2026, 7, 1, 18),
        locationLabel: 'Beach',
      );

      final meetup = (await backend.watchCouple(coupleId).first).meetup;
      expect(meetup.status, MeetupStatus.proposed);
      expect(meetup.proposedBy, ben);
    });
  });

  group('moods and affection', () {
    test('mood stream emits again when a member changes their mood', () async {
      final seen = <Map<String, MoodEntry>>[];
      final subscription = backend.watchMoods(coupleId).listen(seen.add);

      await backend.setMood(coupleId: coupleId, uid: ben, mood: Mood.happy);
      await Future<void>.delayed(Duration.zero);

      expect(seen.first, isEmpty);
      expect(seen.last[ben]?.mood, Mood.happy);
      await subscription.cancel();
    });

    test('affection level outside 1 to 5 is refused', () async {
      await expectLater(
        backend.setAffection(coupleId: coupleId, uid: ana, level: 6),
        throwsRangeError,
      );
    });

    test('affection level is stored for the member', () async {
      await backend.setAffection(coupleId: coupleId, uid: ana, level: 4);

      final levels = await backend.watchAffection(coupleId).first;
      expect(levels[ana]?.level, 4);
    });

    test('a user outside the couple cannot set a mood', () async {
      final stranger = await backend.signInWithGoogle();

      await expectLater(
        backend.setMood(coupleId: coupleId, uid: stranger, mood: Mood.sad),
        throwsStateError,
      );
    });
  });

  group('affection card setting', () {
    test('hiding the card shows on the profile stream', () async {
      await backend.setAffectionCardHidden(uid: ben, hidden: true);

      final profile = await backend.watchProfile(ben).first;
      expect(profile?.hideAffectionCard, isTrue);
    });
  });

  test('Mood.fromKey returns null for an unknown key', () {
    expect(Mood.fromKey('ecstatic'), Mood.ecstatic);
    expect(Mood.fromKey('unknown'), isNull);
    expect(Mood.fromKey(null), isNull);
  });
}
