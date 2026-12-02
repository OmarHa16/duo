import 'package:duo/core/localization/app_locale_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppLocales.resolve', () {
    test('uses the supported device language', () {
      expect(AppLocales.resolve(const Locale('es', 'MX')), AppLocales.es);
      expect(AppLocales.resolve(const Locale('hi')), AppLocales.hi);
      expect(AppLocales.resolve(const Locale('fr', 'CA')), AppLocales.fr);
    });

    test('maps any Chinese locale to Simplified Mandarin', () {
      expect(AppLocales.resolve(const Locale('zh')), AppLocales.zhHans);
      expect(
        AppLocales.resolve(
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        ),
        AppLocales.zhHans,
      );
    });

    test('falls back to English for unsupported languages', () {
      expect(AppLocales.resolve(const Locale('de')), AppLocales.en);
      expect(AppLocales.resolve(null), AppLocales.en);
    });
  });

  group('AppLocales key round-trip', () {
    test('every supported locale survives keyOf -> fromKey', () {
      for (final locale in AppLocales.supported) {
        expect(AppLocales.fromKey(AppLocales.keyOf(locale)), locale);
      }
    });

    test('Mandarin is stored as zh_Hans', () {
      expect(AppLocales.keyOf(AppLocales.zhHans), 'zh_Hans');
    });

    test('unknown or null keys return null', () {
      expect(AppLocales.fromKey('xx'), isNull);
      expect(AppLocales.fromKey(null), isNull);
    });
  });
}
