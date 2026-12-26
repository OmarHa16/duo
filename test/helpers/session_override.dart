import 'package:duo/features/auth/application/session_controller.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

class _SignedOutSession extends SessionController {
  @override
  SessionState build() => const SessionState(loading: false);
}

/// Overrides the session as signed out, so screens that read it (such as the
/// profile avatar in app bars) build without SharedPreferences or Firebase.
Override signedOutSession() =>
    sessionProvider.overrideWith(_SignedOutSession.new);
