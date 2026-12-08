import 'dart:math';

import 'package:flutter/material.dart';

const List<Color> _confettiColors = [
  Color(0xFFFF6B8A),
  Color(0xFFA78BFA),
  Color(0xFFFFD166),
  Color(0xFF06D6A0),
  Color(0xFF4CC9F0),
];

/// One falling piece of confetti, with its own start and speed.
class _Piece {
  const _Piece({
    required this.x,
    required this.speed,
    required this.drift,
    required this.size,
    required this.spin,
    required this.color,
  });

  final double x;
  final double speed;
  final double drift;
  final double size;
  final double spin;
  final Color color;
}

/// A one-off burst of confetti that falls once and fades out. Skipped when the
/// system asks for reduced motion.
class ConfettiBurst extends StatefulWidget {
  /// Creates the burst.
  const ConfettiBurst({super.key, this.pieceCount = 70});

  /// How many pieces fall.
  final int pieceCount;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  late final List<_Piece> _pieces = _makePieces(widget.pieceCount);
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) _controller.value = 1;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_Piece> _makePieces(int count) {
    final random = Random(7);
    return [
      for (var i = 0; i < count; i++)
        _Piece(
          x: random.nextDouble(),
          speed: 0.6 + random.nextDouble() * 0.8,
          drift: (random.nextDouble() - 0.5) * 0.3,
          size: 6 + random.nextDouble() * 6,
          spin: random.nextDouble() * pi * 4,
          color: _confettiColors[random.nextInt(_confettiColors.length)],
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _ConfettiPainter(_pieces, _controller.value),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.progress);

  final List<_Piece> pieces;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final piece in pieces) {
      final y = -0.05 + progress * piece.speed * 1.1;
      if (y > 1.05) continue;
      final x = piece.x + piece.drift * progress;
      final paint = Paint()
        ..color = piece.color.withValues(alpha: (1 - progress).clamp(0.0, 1.0));
      canvas
        ..save()
        ..translate(x * size.width, y * size.height)
        ..rotate(piece.spin * progress)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: piece.size,
            height: piece.size * 0.5,
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
