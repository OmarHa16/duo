import 'package:duo/app.dart';
import 'package:duo/core/config/app_config.dart';
import 'package:duo/core/config/clock.dart';
import 'package:duo/core/config/shared_preferences_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

/// One standard size for golden screenshots (spec section 3, rule 12).
const Size _goldenSize = Size(390, 844);

Future<void> _pumpSplash(
  WidgetTester tester, {
  required ThemeMode themeMode,
}) async {
  tester.view.physicalSize = _goldenSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final prefs = await mockPrefs({
    'theme_mode': themeMode.name,
    'app_locale': 'en',
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        // Pin the clock so the time-of-day tint matches the stored goldens.
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 7, 18, 12)),
        appConfigProvider.overrideWithValue(
          const AppConfig(flavor: Flavor.prod),
        ),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const DuoApp(),
    ),
  );
  await settleFrames(tester);
}

void main() {
  testWidgets('splash golden - light', (tester) async {
    await _pumpSplash(tester, themeMode: ThemeMode.light);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/splash_light.png'),
    );
  });

  testWidgets('splash golden - dark', (tester) async {
    await _pumpSplash(tester, themeMode: ThemeMode.dark);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/splash_dark.png'),
    );
  });
}
