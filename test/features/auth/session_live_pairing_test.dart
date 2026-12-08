import 'package:duo/core/config/shared_preferences_provider.dart';
import 'package:duo/features/auth/application/session_controller.dart';
import 'package:duo/features/auth/data/in_memory_duo_backend.dart';
import 'package:duo/features/auth/domain/user_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  test(
    'a pairing made on the partner device updates this session live',
    () async {
      SharedPreferences.setMockInitialValues({'session_uid': 'me'});
      final prefs = await SharedPreferences.getInstance();
      final backend = InMemoryDuoBackend();
      await backend.saveProfile(const UserProfile(uid: 'me'));
      await backend.saveProfile(const UserProfile(uid: 'partner'));
      final container = ProviderContainer(
        overrides: [
          duoBackendProvider.overrideWithValue(backend),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);
      container.listen(sessionProvider, (_, _) {}, fireImmediately: true);
      await _settle();
      expect(container.read(sessionProvider).profile?.coupleId, isNull);

      final code = await backend.createPairingCode('partner');
      await backend.confirmPairing(code.code, 'me');
      await _settle();

      expect(container.read(sessionProvider).profile?.coupleId, isNotNull);
    },
  );
}
