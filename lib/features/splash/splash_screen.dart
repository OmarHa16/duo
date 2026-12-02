import 'package:duo/core/config/app_config.dart';
import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/core/theme/duo_colors.dart';
import 'package:duo/core/theme/duo_motion.dart';
import 'package:duo/core/widgets/time_gradient_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

/// Themed splash shown on launch (Section 0 test gate).
///
/// Sections 1+ will redirect from here based on sign-in state.
class SplashScreen extends ConsumerWidget {
  /// Creates the splash screen.
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final config = ref.watch(appConfigProvider);
    final reduced = DuoMotion.reduced(context);
    final scheme = Theme.of(context).colorScheme;

    Widget stagger(Widget child, int delayMs) {
      if (reduced) return child;
      return child
          .animate(delay: Duration(milliseconds: delayMs))
          .fadeIn(duration: DuoMotion.page, curve: Curves.easeOutCubic)
          .slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic);
    }

    return Scaffold(
      body: TimeGradientBackground(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (config.isDev)
                    stagger(
                      Chip(
                        label: Text(l10n.devBadge),
                        backgroundColor: DuoColors.accent.withValues(
                          alpha: 0.2,
                        ),
                        side: BorderSide.none,
                      ),
                      0,
                    ),
                  stagger(
                    Semantics(
                      label: l10n.appName,
                      image: true,
                      child: SizedBox(
                        width: 180,
                        height: 180,
                        child: Lottie.asset(
                          'assets/lottie/splash_placeholder.json',
                          repeat: !reduced,
                          animate: !reduced,
                        ),
                      ),
                    ),
                    80,
                  ),
                  const SizedBox(height: 24),
                  stagger(
                    Text(
                      l10n.appName,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayLarge
                          ?.copyWith(color: scheme.onSurface),
                    ),
                    160,
                  ),
                  const SizedBox(height: 8),
                  stagger(
                    Text(
                      l10n.splashTagline,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    240,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
