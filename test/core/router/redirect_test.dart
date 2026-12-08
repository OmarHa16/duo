import 'package:duo/core/router/app_router.dart';
import 'package:duo/features/auth/application/session_controller.dart';
import 'package:duo/features/auth/domain/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const signedOut = SessionState(loading: false);
  const needsOnboarding = SessionState(uid: 'u1', loading: false);
  const needsPairing = SessionState(
    uid: 'u1',
    loading: false,
    profile: UserProfile(uid: 'u1', onboarded: true),
  );
  const paired = SessionState(
    uid: 'u1',
    loading: false,
    profile: UserProfile(uid: 'u1', onboarded: true, coupleId: 'c1'),
  );

  String? redirect(SessionState s, String location, {bool ready = true}) =>
      redirectFor(session: s, splashReady: ready, location: location);

  test('splash holds until the splash timer is done', () {
    expect(redirect(signedOut, AppRoutes.splash, ready: false), isNull);
  });

  test('splash holds while the session is loading', () {
    expect(redirect(const SessionState(), AppRoutes.splash), isNull);
  });

  test('signed-out users go to sign-in from splash and other pages', () {
    expect(redirect(signedOut, AppRoutes.splash), AppRoutes.signIn);
    expect(redirect(signedOut, AppRoutes.home), AppRoutes.signIn);
    expect(redirect(signedOut, AppRoutes.signIn), isNull);
  });

  test('users who have not finished onboarding go to onboarding', () {
    expect(redirect(needsOnboarding, AppRoutes.splash), AppRoutes.onboarding);
    expect(redirect(needsOnboarding, AppRoutes.pairing), AppRoutes.onboarding);
    expect(redirect(needsOnboarding, AppRoutes.onboarding), isNull);
  });

  test('onboarded but unpaired users go to pairing and cannot open home', () {
    expect(redirect(needsPairing, AppRoutes.splash), AppRoutes.pairing);
    expect(redirect(needsPairing, AppRoutes.home), AppRoutes.pairing);
    expect(redirect(needsPairing, AppRoutes.pairing), isNull);
  });

  test('paired users go to home and may open settings', () {
    expect(redirect(paired, AppRoutes.splash), AppRoutes.home);
    expect(redirect(paired, AppRoutes.pairing), AppRoutes.home);
    expect(redirect(paired, AppRoutes.settings), isNull);
    expect(redirect(paired, AppRoutes.home), isNull);
  });

  test('unpairing sends the user back to pairing from settings', () {
    const unpaired = SessionState(
      uid: 'u1',
      loading: false,
      profile: UserProfile(uid: 'u1', onboarded: true),
    );
    expect(redirect(unpaired, AppRoutes.settings), AppRoutes.pairing);
  });
}
