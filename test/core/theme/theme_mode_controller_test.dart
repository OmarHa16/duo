import 'package:duo/core/config/shared_preferences_provider.dart';
import 'package:duo/core/theme/theme_mode_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container(Map<String, Object> stored) async {
  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('defaults to the system theme when nothing is saved', () async {
    final container = await _container({});

    expect(container.read(themeModeProvider), ThemeMode.system);
  });

  test('restores a saved dark choice', () async {
    final container = await _container({'theme_mode': 'dark'});

    expect(container.read(themeModeProvider), ThemeMode.dark);
  });

  test('saves the chosen mode and applies it immediately', () async {
    final container = await _container({});
    final prefs = container.read(sharedPreferencesProvider);

    await container.read(themeModeProvider.notifier).setMode(ThemeMode.light);

    expect(container.read(themeModeProvider), ThemeMode.light);
    expect(prefs.getString('theme_mode'), 'light');
  });

  test('an unknown saved value falls back to the system theme', () async {
    final container = await _container({'theme_mode': 'sepia'});

    expect(container.read(themeModeProvider), ThemeMode.system);
  });
}
