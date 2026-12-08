import 'dart:ui';

import 'package:duo/core/config/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The languages Duo supports: the five from spec §2.8 plus Arabic.
abstract final class AppLocales {
  /// English.
  static const Locale en = Locale('en');

  /// Spanish.
  static const Locale es = Locale('es');

  /// Mandarin Chinese, Simplified script.
  static const Locale zhHans = Locale.fromSubtags(
    languageCode: 'zh',
    scriptCode: 'Hans',
  );

  /// Hindi.
  static const Locale hi = Locale('hi');

  /// French.
  static const Locale fr = Locale('fr');

  /// Arabic. Right-to-left; Flutter mirrors the layout automatically.
  static const Locale ar = Locale('ar');

  /// All supported locales, in picker order.
  static const List<Locale> supported = [en, es, zhHans, hi, fr, ar];

  /// Returns the supported locale for [device], falling back to English.
  static Locale resolve(Locale? device) {
    if (device == null) return en;
    if (device.languageCode == 'zh') return zhHans;
    return supported.firstWhere(
      (locale) => locale.languageCode == device.languageCode,
      orElse: () => en,
    );
  }

  /// Stable storage key for a locale (`zh_Hans` for Mandarin).
  static String keyOf(Locale locale) {
    final script = locale.scriptCode;
    return script == null
        ? locale.languageCode
        : '${locale.languageCode}_$script';
  }

  /// Inverse of [keyOf]. Returns null if the key is unknown.
  static Locale? fromKey(String? key) {
    for (final locale in supported) {
      if (keyOf(locale) == key) return locale;
    }
    return null;
  }
}

/// Holds the in-app language. Defaults to the device locale on first launch,
/// then remembers the user's choice. Applies instantly with no restart.
class AppLocaleController extends Notifier<Locale> {
  static const String _key = 'app_locale';

  @override
  Locale build() {
    final stored = AppLocales.fromKey(
      ref.watch(sharedPreferencesProvider).getString(_key),
    );
    return stored ?? AppLocales.resolve(PlatformDispatcher.instance.locale);
  }

  /// Changes the language and persists the choice.
  Future<void> setLocale(Locale locale) async {
    state = locale;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_key, AppLocales.keyOf(locale));
  }
}

/// The active app locale.
final appLocaleProvider = NotifierProvider<AppLocaleController, Locale>(
  AppLocaleController.new,
);
