import 'package:duo/core/router/main_shell.dart';
import 'package:duo/features/ai/presentation/ai_chat_screen.dart';
import 'package:duo/features/ai/presentation/ai_history_screen.dart';
import 'package:duo/features/auth/application/session_controller.dart';
import 'package:duo/features/auth/presentation/sign_in_screen.dart';
import 'package:duo/features/games/domain/daily_seed.dart';
import 'package:duo/features/games/domain/game_state.dart';
import 'package:duo/features/games/presentation/games_hub_screen.dart';
import 'package:duo/features/games/presentation/guess_long_distance_view.dart';
import 'package:duo/features/games/presentation/guess_my_day_screen.dart';
import 'package:duo/features/games/presentation/how_to_play_screen.dart';
import 'package:duo/features/games/presentation/same_brain_screen.dart';
import 'package:duo/features/games/presentation/story_builder_screen.dart';
import 'package:duo/features/games/presentation/story_long_distance_screen.dart';
import 'package:duo/features/games/presentation/tnl_long_distance_screen.dart';
import 'package:duo/features/games/presentation/two_truths_screen.dart';
import 'package:duo/features/games/presentation/would_you_rather_screen.dart';
import 'package:duo/features/games/presentation/wyr_long_distance_screen.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:duo/features/home/presentation/home_screen.dart';
import 'package:duo/features/location/presentation/location_screen.dart';
import 'package:duo/features/onboarding/onboarding_screen.dart';
import 'package:duo/features/pairing/pairing_screen.dart';
import 'package:duo/features/paywall/presentation/paywall_screen.dart';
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

  /// Pairing code and partner code entry. Reached from Home when unpaired.
  static const String pairing = '/pairing';

  /// Bottom-bar tab: Home, with meetup, mood and affection.
  static const String home = '/home';

  /// Bottom-bar tab: Games hub (spec §2.5).
  static const String games = '/games';

  /// Bottom-bar tab: Location tracker (spec §5, always free).
  static const String location = '/location';

  /// Bottom-bar tab: AI problem fixer chat (spec §2.10, Section 6).
  static const String aiFixer = '/ai';

  /// Bottom-bar tab: profile, settings, unpair and log out.
  static const String settings = '/settings';

  /// AI problem fixer session history (spec §2.4).
  static const String aiHistory = '/ai/history';

  /// Premium offer: benefits, products, promo countdown, restore (§2.9).
  static const String paywall = '/premium';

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

  /// How to play one game, without starting it. The path takes the game's
  /// name, for example `/games/how-to/guess_my_day`.
  static const String howToPlay = '/games/how-to/:game';

  /// The how-to path for [game].
  static String howToPlayFor(GameId game) => '/games/how-to/${game.name}';
}

/// Where a session should land once the splash is done.
String _targetFor(SessionState session) {
  if (session.uid == null) return AppRoutes.signIn;
  final profile = session.profile;
  if (profile == null || !profile.onboarded) return AppRoutes.onboarding;
  return AppRoutes.home;
}

/// Pure redirect rule, kept separate so it can be unit tested.
///
/// Signed-out and not-yet-onboarded users are held on their one page. Every
/// onboarded user, paired or not, may use the app: unpaired users see a
/// Pair action on Home and the pair-first placeholder on the partner tabs.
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
  if (target != AppRoutes.home) {
    return location == target ? null : target;
  }
  // Onboarded: sign-in and onboarding are done, so send them to Home.
  if (location == AppRoutes.signIn || location == AppRoutes.onboarding) {
    return AppRoutes.home;
  }
  return null;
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
      // The five tabs. Each keeps its own page state while you switch.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.games,
                name: 'games',
                builder: (context, state) => const GamesHubScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.location,
                name: 'location',
                builder: (context, state) => const LocationScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.aiFixer,
                name: 'aiFixer',
                builder: (context, state) => const AiChatScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                name: 'settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      // Pages opened on top of the tabs, covering the bottom bar.
      GoRoute(
        path: AppRoutes.paywall,
        name: 'paywall',
        builder: (context, state) => const PaywallScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiHistory,
        name: 'aiHistory',
        builder: (context, state) => const AiHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.guessMyDay,
        name: 'guessMyDay',
        // `?mode=long` opens the two-phone version.
        builder: (context, state) => state.uri.queryParameters['mode'] == 'long'
            ? const GuessLongDistanceScreen()
            : const GuessMyDayScreen(),
      ),
      GoRoute(
        path: AppRoutes.wouldYouRather,
        name: 'wouldYouRather',
        // `?mode=long` opens the two-phone version.
        builder: (context, state) => state.uri.queryParameters['mode'] == 'long'
            ? const WyrLongDistanceScreen()
            : const WouldYouRatherScreen(),
      ),
      GoRoute(
        path: AppRoutes.twoTruths,
        name: 'twoTruths',
        // `?mode=long` opens the two-phone version.
        builder: (context, state) => state.uri.queryParameters['mode'] == 'long'
            ? const TnlLongDistanceScreen()
            : const TwoTruthsScreen(),
      ),
      GoRoute(
        path: AppRoutes.storyBuilder,
        name: 'storyBuilder',
        // Today's seed and branch picks, the same for both phones on a day.
        // `?mode=long` opens the two-phone version.
        builder: (context, state) => state.uri.queryParameters['mode'] == 'long'
            ? const StoryLongDistanceScreen()
            : Consumer(
                builder: (context, ref, _) => StoryBuilderScreen(
                  random: dailyRandom(
                    coupleId: ref.read(coupleIdProvider) ?? 'solo',
                    now: ref.read(clockProvider)(),
                  ),
                ),
              ),
      ),
      GoRoute(
        path: AppRoutes.sameBrain,
        name: 'sameBrain',
        builder: (context, state) => const SameBrainScreen(),
      ),
      GoRoute(
        path: AppRoutes.howToPlay,
        name: 'howToPlay',
        builder: (context, state) => HowToPlayScreen(
          game: GameId.values.byName(state.pathParameters['game']!),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
