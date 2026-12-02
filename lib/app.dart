import 'package:duo/core/localization/app_locale_controller.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/router/app_router.dart';
import 'package:duo/core/theme/app_theme.dart';
import 'package:duo/core/theme/theme_mode_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Root widget: theme, language, and router wiring.
class DuoApp extends ConsumerWidget {
  /// Creates the app root. Requires `bootstrap` to override providers first.
  const DuoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(appLocaleProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: duoLightTheme(languageCode: locale.languageCode),
      darkTheme: duoDarkTheme(languageCode: locale.languageCode),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocales.supported,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}
