import 'package:duo/core/config/shared_preferences_provider.dart';
import 'package:duo/core/theme/theme_mode_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  Future<ProviderContainer> makeContainer(Map<String, Object> values) async {
    final prefs = await mockPrefs(values);
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('defaults to the system theme when nothing is stored', () async {
    final container = await makeContainer({});
    expect(container.read(themeModeProvider), ThemeMode.system);
  });

  test('restores a stored override', () async {
    final container = await makeContainer({'theme_mode': 'dark'});
    expect(container.read(themeModeProvider), ThemeMode.dark);
  });

  test('ignores an unknown stored value', () async {
    final container = await makeContainer({'theme_mode': 'purple'});
    expect(container.read(themeModeProvider), ThemeMode.system);
  });

  test('setMode updates state immediately', () async {
    final container = await makeContainer({});
    await container.read(themeModeProvider.notifier).setMode(ThemeMode.light);
    expect(container.read(themeModeProvider), ThemeMode.light);
  });
}
