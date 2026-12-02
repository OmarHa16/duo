import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Build flavors supported by Duo.
enum Flavor {
  /// Local development and internal testing builds.
  dev,

  /// Store (production) builds.
  prod,
}

/// Per-flavor configuration, supplied once at startup by `bootstrap`.
class AppConfig {
  /// Creates the configuration for [flavor].
  const AppConfig({required this.flavor});

  /// The active build flavor.
  final Flavor flavor;

  /// Whether this is the development flavor.
  bool get isDev => flavor == Flavor.dev;

  /// Application ID for the active flavor.
  ///
  /// Must match `android/app/build.gradle.kts` (and iOS when added).
  String get applicationId =>
      isDev ? 'com.lovecoop.duo.dev' : 'com.lovecoop.duo';
}

/// Provides the [AppConfig]. Overridden in `bootstrap.dart`.
final appConfigProvider = Provider<AppConfig>(
  (ref) => throw UnimplementedError('appConfigProvider must be overridden.'),
);
