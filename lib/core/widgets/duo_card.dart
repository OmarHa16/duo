import 'package:duo/core/theme/app_theme.dart';
import 'package:duo/core/widgets/press_scale.dart';
import 'package:flutter/material.dart';

/// Standard content card: 20 radius, soft shadow (spec Â§3), optional tap.
class DuoCard extends StatelessWidget {
  /// Creates a card around [child]. Pass [onTap] to make it interactive.
  const DuoCard({
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.padding = const EdgeInsets.all(20),
    super.key,
  });

  /// Card content.
  final Widget child;

  /// Optional tap handler. Enables the 0.97 press scale.
  final VoidCallback? onTap;

  /// Accessible label for interactive cards.
  final String? semanticLabel;

  /// Inner padding. Defaults to the 20 dp container padding from spec Â§3.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(DuoShapes.cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return card;
    return PressScale(onTap: onTap, semanticLabel: semanticLabel, child: card);
  }
}
