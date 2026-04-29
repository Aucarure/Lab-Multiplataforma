import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/neon_colors.dart';

/// Animated dark background with floating gradient orbs.
class AnimatedBackground extends StatefulWidget {
  final Widget child;
  const AnimatedBackground({super.key, required this.child});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _BgPainter(_controller.value),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _BgPainter extends CustomPainter {
  final double progress;
  _BgPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    // Dark base
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = NeonColors.bgDark,
    );

    // Floating orbs
    _drawOrb(canvas, size, 0.2, 0.3, NeonColors.cyan, 0.06, 0.0);
    _drawOrb(canvas, size, 0.8, 0.2, NeonColors.purple, 0.08, 0.33);
    _drawOrb(canvas, size, 0.5, 0.7, NeonColors.magenta, 0.07, 0.66);
    _drawOrb(canvas, size, 0.15, 0.85, NeonColors.electricBlue, 0.05, 0.5);
  }

  void _drawOrb(Canvas canvas, Size size, double baseX, double baseY,
      Color color, double radiusFactor, double phaseOffset) {
    double phase = (progress + phaseOffset) * 2 * math.pi;
    double x = size.width * (baseX + 0.05 * math.sin(phase));
    double y = size.height * (baseY + 0.04 * math.cos(phase * 0.7));
    double radius = size.width * radiusFactor;

    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: 0.12),
          color.withValues(alpha: 0.04),
          color.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(x, y), radius: radius));

    canvas.drawCircle(Offset(x, y), radius, paint);
  }

  @override
  bool shouldRepaint(covariant _BgPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
