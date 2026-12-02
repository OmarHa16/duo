import 'package:duo/core/theme/app_theme.dart';
import 'package:duo/core/theme/duo_colors.dart';
import 'package:duo/core/widgets/press_scale.dart';
import 'package:flutter/material.dart';

/// Primary call-to-action button: coral-to-lavender gradient, 16 radius,
/// at least 48 dp tall (spec Â§3).
class DuoButton extends StatelessWidget {
  /// Creates a gradient CTA with [label] and [onPressed].
  const DuoButton({required this.label, required this.onPressed, super.key});

  /// Visible text. Pass a localized string.
  final String label;

  /// Called when tapped. Null disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return PressScale(
      onTap: onPressed,
      semanticLabel: label,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: DuoShapes.minTapTarget,
            minWidth: DuoShapes.minTapTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [DuoColors.secondary, DuoColors.accent],
            ),
            borderRadius: BorderRadius.circular(DuoShapes.buttonRadius),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: DuoColors.surface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
