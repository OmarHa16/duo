import 'dart:async';

import 'package:duo/core/config/shared_preferences_provider.dart';
import 'package:duo/core/notifications/push_providers.dart';
import 'package:duo/features/auth/data/duo_backend.dart';
import 'package:duo/features/auth/data/in_memory_duo_backend.dart';
import 'package:duo/features/auth/domain/user_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:duo/core/config/clock.dart' show clockProvider;

/// The backend in use. Replaced by a Firebase implementation in Section 1's
/// Firebase step. Tests override it with their own instance.
final duoBackendProvider = Provider<DuoBackend>((ref) => InMemoryDuoBackend());

/// Whether the minimum splash time has passed. Bootstrap sets this after a
/// short delay; tests leave it false so the splash stays on screen.
class SplashReady extends Notifier<bool> {
  @override
  bool build() => false;

  /// Marks the splash as done so the router may leave it.
  void markReady() => state = true;
}

/// Splash readiness flag.
final splashReadyProvider = NotifierProvider<SplashReady, bool>(
  SplashReady.new,
);

/// Who is signed in and what their profile says.
class SessionState {
  /// Creates a session snapshot.
  const SessionState({this.uid, this.profile, this.loading = true});

  /// Auth id of the signed-in user, or null when signed out.
  final String? uid;

  /// The user's profile. Null when signed out or not yet created.
  final UserProfile? profile;

  /// True while the profile is being loaded.
  final bool loading;
}

const String _sessionKey = 'session_uid';

/// Owns the signed-in user and their profile.
class SessionController extends Notifier<SessionState> {
  StreamSubscription<UserProfile?>? _profileSub;

  @override
  SessionState build() {
    ref.onDispose(() => unawaited(_profileSub?.cancel()));
    final uid = ref.read(sharedPreferencesProvider).getString(_sessionKey);
    if (uid == null) return const SessionState(loading: false);
    unawaited(_loadProfile(uid));
    return SessionState(uid: uid);
  }

  /// Loads the profile once, then keeps it live so a pairing made on the
  /// partner's device updates this session without a restart.
  Future<void> _loadProfile(String uid) async {
    final profile = await ref.read(duoBackendProvider).getProfile(uid);
    state = SessionState(uid: uid, profile: profile, loading: false);
    _listenProfile(uid);
  }

  void _listenProfile(String uid) {
    unawaited(_profileSub?.cancel());
    _profileSub = ref.read(duoBackendProvider).watchProfile(uid).listen((
      profile,
    ) {
      state = SessionState(uid: uid, profile: profile, loading: false);
    });
  }

  /// Signs in with Google (fake until Firebase) and loads the profile.
  Future<void> signIn() async {
    final uid = await ref.read(duoBackendProvider).signInWithGoogle();
    await ref.read(sharedPreferencesProvider).setString(_sessionKey, uid);
    await _loadProfile(uid);
  }

  /// Saves [profile] and updates the session.
  Future<void> saveProfile(UserProfile profile) async {
    await ref.read(duoBackendProvider).saveProfile(profile);
    state = SessionState(uid: state.uid, profile: profile, loading: false);
  }

  /// Reloads the profile, for example after pairing changes it.
  Future<void> refreshProfile() async {
    final uid = state.uid;
    if (uid == null) return;
    await _loadProfile(uid);
  }

  /// Removes the couple link and reloads the profile.
  Future<void> unpair() async {
    final uid = state.uid;
    if (uid == null) return;
    await ref.read(duoBackendProvider).unpair(uid);
    await _loadProfile(uid);
  }

  /// Deletes the account on the server, then forgets the local session.
  Future<void> deleteAccount() async {
    final uid = state.uid;
    if (uid == null) return;
    await ref.read(duoBackendProvider).deleteAccount(uid);
    await signOut();
  }

  /// Signs out and forgets the session.
  Future<void> signOut() async {
    final uid = state.uid;
    if (uid != null) {
      await ref.read(pushServiceProvider).clearToken(uid);
    }
    await _profileSub?.cancel();
    _profileSub = null;
    await ref.read(sharedPreferencesProvider).remove(_sessionKey);
    state = const SessionState(loading: false);
  }
}

/// The signed-in session.
final sessionProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);
