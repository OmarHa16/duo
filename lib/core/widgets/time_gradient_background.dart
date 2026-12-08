import 'package:duo/core/config/clock.dart';
import 'package:duo/core/theme/time_of_day_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Full-screen background with a 10% opacity gradient tinted by time of day
/// (lavender by day, indigo at night). Spec Â§3.
class TimeGradientBackground extends ConsumerWidget {
  /// Wraps [child] on a tinted gradient. [now] is injectable for tests.
  const TimeGradientBackground({required this.child, this.now, super.key});

  /// Screen content.
  final Widget child;

  /// Override the clock (tests). Defaults to [DateTime.now].
  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tint = timeOfDayTint(now ?? ref.watch(clockProvider)());
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tint.withValues(alpha: 0.10), Colors.transparent],
        ),
      ),
      child: child,
    );
  }
}
