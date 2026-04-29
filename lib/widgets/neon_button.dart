import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/neon_colors.dart';

/// A futuristic button with neon glow effect and press animation.
class NeonButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final Color glowColor;
  final Color? textColor;
  final Color? backgroundColor;
  final double fontSize;
  final bool isWide;
  final IconData? icon;

  const NeonButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.glowColor = NeonColors.cyan,
    this.textColor,
    this.backgroundColor,
    this.fontSize = 20,
    this.isWide = false,
    this.icon,
  });

  @override
  State<NeonButton> createState() => _NeonButtonState();
}

class _NeonButtonState extends State<NeonButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _glowAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    _controller.forward();
    HapticFeedback.lightImpact();
  }

  void _onTapUp(TapUpDetails _) {
    _controller.reverse();
    widget.onPressed();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.backgroundColor ?? NeonColors.btnNumber;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnim.value,
          child: GestureDetector(
            onTapDown: _onTapDown,
            onTapUp: _onTapUp,
            onTapCancel: _onTapCancel,
            child: Container(
              margin: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: widget.glowColor.withValues(
                    alpha: 0.15 + 0.35 * _glowAnim.value,
                  ),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.glowColor.withValues(
                      alpha: 0.1 + 0.25 * _glowAnim.value,
                    ),
                    blurRadius: 8 + 12 * _glowAnim.value,
                    spreadRadius: _glowAnim.value * 2,
                  ),
                ],
              ),
              child: Center(
                child: widget.icon != null
                    ? Icon(
                        widget.icon,
                        color: widget.textColor ?? widget.glowColor,
                        size: widget.fontSize,
                      )
                    : Text(
                        widget.label,
                        style: TextStyle(
                          color: widget.textColor ?? widget.glowColor,
                          fontSize: widget.fontSize,
                          fontWeight: FontWeight.w500,
                          shadows: [
                            Shadow(
                              color: widget.glowColor.withValues(
                                alpha: 0.4 + 0.4 * _glowAnim.value,
                              ),
                              blurRadius: 6 + 8 * _glowAnim.value,
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}
