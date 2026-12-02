import 'package:duo/app.dart';
import 'package:duo/core/config/app_config.dart';
import 'package:duo/core/config/shared_preferences_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Loads a mocked SharedPreferences instance seeded with [values].
Future<SharedPreferences> mockPrefs(Map<String, Object> values) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

/// Builds the full [DuoApp] inside a [ProviderScope] with test overrides.
Future<Widget> buildTestApp({
  Flavor flavor = Flavor.dev,
  Map<String, Object> prefs = const {},
}) async {
  final instance = await mockPrefs(prefs);
  return ProviderScope(
    overrides: [
      appConfigProvider.overrideWithValue(AppConfig(flavor: flavor)),
      sharedPreferencesProvider.overrideWithValue(instance),
    ],
    child: const DuoApp(),
  );
}

/// Advances frames so flutter_animate entrance animations reach their end.
/// A single pump does not progress them past their first frame in tests.
Future<void> settleFrames(WidgetTester tester, {int frames = 90}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}
