import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A short burst of confetti over the screen, played once when a game is won.
/// Draws nothing when the system asks for reduced motion.
class Confetti extends StatefulWidget {
  final List<Color> colors;
  const Confetti({super.key, required this.colors});

  static const duration = Duration(milliseconds: 2600);

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Confetti.duration,
  );
  late final List<_Piece> _pieces;

  @override
  void initState() {
    super.initState();
    final random = math.Random();
    _pieces = List.generate(90, (_) => _Piece.random(random));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _ConfettiPainter(_controller, _pieces, widget.colors),
        ),
      ),
    );
  }
}

class _Piece {
  final double x; // Start across the width, 0 to 1
  final double drift; // Sideways travel, in widths
  final double speed; // Fall speed multiplier
  final double delay; // Fraction of the run before it appears
  final double spin;
  final double size;
  final int color;

  _Piece(
    this.x,
    this.drift,
    this.speed,
    this.delay,
    this.spin,
    this.size,
    this.color,
  );

  factory _Piece.random(math.Random r) => _Piece(
    r.nextDouble(),
    (r.nextDouble() - 0.5) * 0.4,
    0.8 + r.nextDouble() * 0.6,
    r.nextDouble() * 0.25,
    (r.nextDouble() - 0.5) * 16,
    6 + r.nextDouble() * 6,
    r.nextInt(1 << 16),
  );
}

class _ConfettiPainter extends CustomPainter {
  final Animation<double> progress;
  final List<_Piece> pieces;
  final List<Color> colors;

  _ConfettiPainter(this.progress, this.pieces, this.colors)
    : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (colors.isEmpty) return;
    final paint = Paint();
    final t = progress.value;
    for (final p in pieces) {
      final local = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (local <= 0 || local >= 1) continue;
      // Falls from just above the screen to just below it, fading at the end
      final y = -20 + (size.height + 40) * local * p.speed;
      if (y > size.height + 20) continue;
      final x =
          size.width * (p.x + p.drift * local) +
          math.sin(local * math.pi * 4 + p.x * 10) * 12;
      final fade = local > 0.8 ? (1 - local) / 0.2 : 1.0;
      paint.color = colors[p.color % colors.length].withValues(alpha: fade);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(p.spin * local);
      // Scale on one axis so each piece looks like it is tumbling
      canvas.scale(1, math.cos(local * math.pi * 3 + p.x * 7).abs() + 0.2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.6,
          ),
          const Radius.circular(1.5),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}
