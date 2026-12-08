import 'package:duo/core/theme/duo_motion.dart';
import 'package:duo/core/widgets/duo_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// A grey bar that shimmers while data loads (spec §2.3 skeletons). Stays
/// still when the OS asks for reduced motion.
class SkeletonBlock extends StatelessWidget {
  /// Creates a placeholder bar. A null [width] fills the parent's width.
  const SkeletonBlock({this.width, this.height = 16, super.key});

  /// Bar width, or null to fill the parent.
  final double? width;

  /// Bar height.
  final double height;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.onSurface
        .withValues(alpha: 0.08);
    final bar = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(8),
      ),
    );
    if (DuoMotion.reduced(context)) return bar;
    return bar
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(duration: 1400.ms, color: Colors.white.withValues(alpha: 0.4));
  }
}

/// Card-shaped placeholder shown while a home card loads.
class HomeSkeletonCard extends StatelessWidget {
  /// Creates the placeholder card.
  const HomeSkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const DuoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBlock(width: 140, height: 18),
          SizedBox(height: 16),
          SkeletonBlock(height: 14),
          SizedBox(height: 8),
          SkeletonBlock(width: 200, height: 14),
        ],
      ),
    );
  }
}

/// Card shown when a home card fails to load.
class HomeErrorCard extends StatelessWidget {
  /// Creates an error card with a localized [message].
  const HomeErrorCard({required this.message, super.key});

  /// What went wrong, already localized.
  final String message;

  @override
  Widget build(BuildContext context) {
    return DuoCard(child: Text(message));
  }
}
