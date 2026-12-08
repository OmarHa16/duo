import 'package:duo/features/auth/data/duo_backend.dart';
import 'package:duo/features/auth/data/in_memory_duo_backend.dart';
import 'package:duo/features/auth/domain/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  late InMemoryDuoBackend backend;

  setUp(() {
    now = DateTime(2026, 6, 1, 12);
    backend = InMemoryDuoBackend(clock: () => now);
  });

  Future<String> signedInWithName(String name) async {
    final uid = await backend.signInWithGoogle();
    await backend.saveProfile(
      UserProfile(uid: uid, displayName: name, onboarded: true),
    );
    return uid;
  }

  test('pairs two users when the partner confirms a live code', () async {
    final ana = await signedInWithName('Ana');
    final ben = await signedInWithName('Ben');

    final code = await backend.createPairingCode(ana);
    final preview = await backend.lookupPairingCode(code.code, ben);
    expect(preview.ownerName, 'Ana');

    await backend.confirmPairing(code.code, ben);

    expect((await backend.getProfile(ana))!.isPaired, isTrue);
    expect((await backend.getProfile(ben))!.isPaired, isTrue);
    expect(
      (await backend.getProfile(ana))!.coupleId,
      (await backend.getProfile(ben))!.coupleId,
    );
  });

  test('an expired code fails with expired, not notFound', () async {
    final ana = await signedInWithName('Ana');
    final ben = await signedInWithName('Ben');
    final code = await backend.createPairingCode(ana);

    now = now.add(pairingCodeLifetime);

    await expectLater(
      backend.lookupPairingCode(code.code, ben),
      throwsA(
        isA<PairingException>().having(
          (e) => e.kind,
          'kind',
          PairingErrorKind.expired,
        ),
      ),
    );
  });

  test('a code is valid just before its 10-minute window ends', () async {
    final ana = await signedInWithName('Ana');
    final ben = await signedInWithName('Ben');
    final code = await backend.createPairingCode(ana);

    now = now.add(pairingCodeLifetime - const Duration(seconds: 1));

    final preview = await backend.lookupPairingCode(code.code, ben);
    expect(preview.ownerUid, ana);
  });

  test('declining writes nothing: neither user is paired', () async {
    final ana = await signedInWithName('Ana');
    final ben = await signedInWithName('Ben');
    final code = await backend.createPairingCode(ana);

    // Ben looks up the code and then declines. No confirmPairing call.
    await backend.lookupPairingCode(code.code, ben);

    expect((await backend.getProfile(ana))!.isPaired, isFalse);
    expect((await backend.getProfile(ben))!.isPaired, isFalse);
  });

  test('typing your own code is rejected', () async {
    final ana = await signedInWithName('Ana');
    final code = await backend.createPairingCode(ana);

    await expectLater(
      backend.lookupPairingCode(code.code, ana),
      throwsA(
        isA<PairingException>().having(
          (e) => e.kind,
          'kind',
          PairingErrorKind.ownCode,
        ),
      ),
    );
  });

  test('an unknown code is notFound', () async {
    final ben = await signedInWithName('Ben');

    await expectLater(
      backend.lookupPairingCode('ZZZZZZ', ben),
      throwsA(
        isA<PairingException>().having(
          (e) => e.kind,
          'kind',
          PairingErrorKind.notFound,
        ),
      ),
    );
  });

  test('unpair clears the link on both profiles', () async {
    final ana = await signedInWithName('Ana');
    final ben = await signedInWithName('Ben');
    final code = await backend.createPairingCode(ana);
    await backend.confirmPairing(code.code, ben);

    await backend.unpair(ana);

    expect((await backend.getProfile(ana))!.isPaired, isFalse);
    expect((await backend.getProfile(ben))!.isPaired, isFalse);
  });

  test('a paired user cannot create another code', () async {
    final ana = await signedInWithName('Ana');
    final ben = await signedInWithName('Ben');
    final code = await backend.createPairingCode(ana);
    await backend.confirmPairing(code.code, ben);

    await expectLater(
      backend.createPairingCode(ana),
      throwsA(
        isA<PairingException>().having(
          (e) => e.kind,
          'kind',
          PairingErrorKind.alreadyPaired,
        ),
      ),
    );
  });
}
