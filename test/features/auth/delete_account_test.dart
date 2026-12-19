import 'package:duo/features/auth/data/in_memory_duo_backend.dart';
import 'package:duo/features/auth/domain/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InMemoryDuoBackend backend;

  setUp(() {
    backend = InMemoryDuoBackend(clock: () => DateTime(2026, 6, 1, 12));
  });

  test('deleting an account removes its profile', () async {
    final uid = await backend.signInWithGoogle();
    await backend.saveProfile(
      UserProfile(uid: uid, displayName: 'Omar', onboarded: true),
    );

    await backend.deleteAccount(uid);

    expect(await backend.getProfile(uid), isNull);
  });

  test('deleting an account unpairs the partner', () async {
    final owner = await backend.signInWithGoogle();
    await backend.saveProfile(
      UserProfile(uid: owner, displayName: 'Omar', onboarded: true),
    );
    final partner = await backend.signInWithGoogle();
    await backend.saveProfile(
      UserProfile(uid: partner, displayName: 'Abeer', onboarded: true),
    );
    final pairing = await backend.createPairingCode(owner);
    await backend.confirmPairing(pairing.code, partner);
    expect((await backend.getProfile(partner))?.coupleId, isNotNull);

    await backend.deleteAccount(owner);

    expect(await backend.getProfile(owner), isNull);
    expect((await backend.getProfile(partner))?.coupleId, isNull);
  });
}
