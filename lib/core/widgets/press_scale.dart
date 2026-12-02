import 'package:duo/core/theme/duo_motion.dart';
import 'package:flutter/material.dart';

/// Scales its child down while pressed (spec Â§3: 0.97 scale, 150 ms).
///
/// Skips the scale when the OS requests reduced motion.
class PressScale extends StatefulWidget {
  /// Wraps [child] and calls [onTap] on a completed tap.
  const PressScale({
    required this.child,
    this.onTap,
    this.semanticLabel,
    super.key,
  });

  /// The widget to scale.
  final Widget child;

  /// Called on tap. When null the widget is not interactive.
  final VoidCallback? onTap;

  /// Accessible label announced by screen readers.
  final String? semanticLabel;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _setPressed({required bool value}) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = DuoMotion.reduced(context);
    final scale = (!reduced && _pressed) ? DuoMotion.pressScale : 1.0;
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTap == null
            ? null
            : (_) => _setPressed(value: true),
        onTapUp: widget.onTap == null ? null : (_) => _setPressed(value: false),
        onTapCancel: () => _setPressed(value: false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: scale,
          duration: DuoMotion.of(context, DuoMotion.press),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}
