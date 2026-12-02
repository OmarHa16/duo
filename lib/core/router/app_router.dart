import 'package:duo/features/splash/splash_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Route paths. Feature routes are added in later sections.
abstract final class AppRoutes {
  /// Launch screen.
  static const String splash = '/';
}

/// The app's router (go_router). Redirects are added with auth in Section 1.
final appRouterProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
    ],
  ),
);
