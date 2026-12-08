import 'package:duo/features/ai/presentation/ai_chat_screen.dart';
import 'package:duo/features/ai/presentation/ai_history_screen.dart';
import 'package:duo/features/auth/application/session_controller.dart';
import 'package:duo/features/auth/presentation/sign_in_screen.dart';
import 'package:duo/features/games/presentation/games_hub_screen.dart';
import 'package:duo/features/games/presentation/guess_my_day_screen.dart';
import 'package:duo/features/games/presentation/same_brain_screen.dart';
import 'package:duo/features/games/presentation/story_builder_screen.dart';
import 'package:duo/features/games/presentation/two_truths_screen.dart';
import 'package:duo/features/games/presentation/would_you_rather_screen.dart';
import 'package:duo/features/home/presentation/home_screen.dart';
import 'package:duo/features/location/presentation/location_screen.dart';
import 'package:duo/features/onboarding/onboarding_screen.dart';
import 'package:duo/features/pairing/pairing_screen.dart';
import 'package:duo/features/settings/settings_screen.dart';
import 'package:duo/features/splash/splash_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Route paths.
abstract final class AppRoutes {
  /// Launch screen.
  static const String splash = '/';

  /// Google sign-in.
  static const String signIn = '/sign-in';

  /// Name, birthday, photo, language, consents.
  static const String onboarding = '/onboarding';

  /// Pairing code and partner code entry.
  static const String pairing = '/pairing';

  /// Home for paired users: meetup, mood and affection cards.
  static const String home = '/home';

  /// Settings, including unpair and log out.
  static const String settings = '/settings';

  /// Games hub (spec §2.5).
  static const String games = '/games';

  /// Guess My Day round.
  static const String guessMyDay = '/games/guess-my-day';

  /// Would You Rather round.
  static const String wouldYouRather = '/games/would-you-rather';

  /// Two Truths & a Lie round.
  static const String twoTruths = '/games/two-truths';

  /// Co-op Story Builder round.
  static const String storyBuilder = '/games/story-builder';

  /// Same Brain lobby and round.
  static const String sameBrain = '/games/same-brain';

  /// Location tracker: saved places and partner pin (spec §5, always free).
  static const String location = '/location';

  /// AI problem fixer chat (spec §2.10, Section 6).
  static const String aiFixer = '/ai';

  /// AI problem fixer session history (spec §2.4).
  static const String aiHistory = '/ai/history';
}

/// Where a session should land once the splash is done.
String _targetFor(SessionState session) {
  if (session.uid == null) return AppRoutes.signIn;
  final profile = session.profile;
  if (profile == null || !profile.onboarded) return AppRoutes.onboarding;
  if (!profile.isPaired) return AppRoutes.pairing;
  return AppRoutes.home;
}

/// Pure redirect rule, kept separate so it can be unit tested.
@visibleForTesting
String? redirectFor({
  required SessionState session,
  required bool splashReady,
  required String location,
}) {
  if (location == AppRoutes.splash) {
    if (!splashReady || session.loading) return null;
    return _targetFor(session);
  }
  if (session.loading) return null;
  final target = _targetFor(session);
  final allowed = target == AppRoutes.home
      ? const {
          AppRoutes.home,
          AppRoutes.settings,
          AppRoutes.games,
          AppRoutes.guessMyDay,
          AppRoutes.wouldYouRather,
          AppRoutes.twoTruths,
          AppRoutes.storyBuilder,
          AppRoutes.sameBrain,
          AppRoutes.location,
          AppRoutes.aiFixer,
          AppRoutes.aiHistory,
        }
      : {target};
  return allowed.contains(location) ? null : target;
}

/// The app's router (go_router). Re-runs the redirect whenever the session
/// or the splash flag changes.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen<SessionState>(sessionProvider, (_, _) => refresh.value++)
    ..listen<bool>(splashReadyProvider, (_, _) => refresh.value++)
    ..onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => redirectFor(
      session: ref.read(sessionProvider),
      splashReady: ref.read(splashReadyProvider),
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        name: 'signIn',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.pairing,
        name: 'pairing',
        builder: (context, state) => const PairingScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.games,
        name: 'games',
        builder: (context, state) => const GamesHubScreen(),
      ),
      GoRoute(
        path: AppRoutes.guessMyDay,
        name: 'guessMyDay',
        builder: (context, state) => const GuessMyDayScreen(),
      ),
      GoRoute(
        path: AppRoutes.wouldYouRather,
        name: 'wouldYouRather',
        builder: (context, state) => const WouldYouRatherScreen(),
      ),
      GoRoute(
        path: AppRoutes.twoTruths,
        name: 'twoTruths',
        builder: (context, state) => const TwoTruthsScreen(),
      ),
      GoRoute(
        path: AppRoutes.storyBuilder,
        name: 'storyBuilder',
        builder: (context, state) => const StoryBuilderScreen(),
      ),
      GoRoute(
        path: AppRoutes.sameBrain,
        name: 'sameBrain',
        builder: (context, state) => const SameBrainScreen(),
      ),
      GoRoute(
        path: AppRoutes.location,
        name: 'location',
        builder: (context, state) => const LocationScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiFixer,
        name: 'aiFixer',
        builder: (context, state) => const AiChatScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiHistory,
        name: 'aiHistory',
        builder: (context, state) => const AiHistoryScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
