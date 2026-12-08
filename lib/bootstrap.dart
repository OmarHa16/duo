import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:duo/app.dart';
import 'package:duo/core/config/app_config.dart';
import 'package:duo/core/config/env.dart';
import 'package:duo/core/config/shared_preferences_provider.dart';
import 'package:duo/core/notifications/push_providers.dart';
import 'package:duo/features/ai/application/ai_chat_controller.dart';
import 'package:duo/features/ai/data/firebase_ai_backend.dart';
import 'package:duo/features/auth/application/session_controller.dart';
import 'package:duo/features/auth/data/firebase_duo_backend.dart';
import 'package:duo/features/games/application/games_providers.dart';
import 'package:duo/features/games/data/firebase_games_backend.dart';
import 'package:duo/features/games/data/firebase_same_brain_backend.dart';
import 'package:duo/features/location/application/location_providers.dart';
import 'package:duo/features/location/data/firebase_location_backend.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How long the splash stays up before the router may leave it.
const Duration _splashHold = Duration(milliseconds: 1500);

void _startPush(ProviderContainer container) {
  container.read(pushSyncProvider);
}

/// Starts Duo for the given [config]. Called by each flavor entry point.
Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      appConfigProvider.overrideWithValue(config),
      sharedPreferencesProvider.overrideWithValue(prefs),
      duoBackendProvider.overrideWithValue(
        FirebaseDuoBackend(
          region: backendRegion,
          serverClientId: googleServerClientId,
        ),
      ),
      gamesBackendProvider.overrideWithValue(
        FirebaseGamesBackend(region: backendRegion),
      ),
      sameBrainBackendProvider.overrideWithValue(
        FirebaseSameBrainBackend(region: backendRegion),
      ),
      locationBackendProvider.overrideWithValue(
        FirebaseLocationBackend(firestore: FirebaseFirestore.instance),
      ),
      aiBackendProvider.overrideWithValue(
        FirebaseAiBackend(region: backendRegion),
      ),
    ],
  );
  // Starts push token storage and tap handling. Only safe after Firebase.
  _startPush(container);
  runApp(
    UncontrolledProviderScope(container: container, child: const DuoApp()),
  );
  Future<void>.delayed(
    _splashHold,
    () => container.read(splashReadyProvider.notifier).markReady(),
  );
}
