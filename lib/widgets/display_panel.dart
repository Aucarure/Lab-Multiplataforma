import 'package:flutter/material.dart';
import '../core/theme/neon_colors.dart';
import 'glass_container.dart';

/// Display panel showing the current expression and result with glow effects.
class DisplayPanel extends StatelessWidget {
  final String expression;
  final String result;
  final VoidCallback onBackspace;

  const DisplayPanel({
    super.key,
    required this.expression,
    required this.result,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      borderColor: NeonColors.cyan.withValues(alpha: 0.15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Expression
          GestureDetector(
            onHorizontalDragEnd: (details) {
              if (details.primaryVelocity != null &&
                  details.primaryVelocity! > 100) {
                onBackspace();
              }
            },
            child: SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Text(
                  expression.isEmpty ? '0' : expression,
                  style: TextStyle(
                    fontSize: expression.length > 20 ? 22 : 28,
                    color: NeonColors.textSecondary,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 1.5,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Result
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.15),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: SizedBox(
              key: ValueKey(result),
              width: double.infinity,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Text(
                  result,
                  style: TextStyle(
                    fontSize: result.length > 12 ? 36 : 48,
                    color: NeonColors.textPrimary,
                    fontWeight: FontWeight.w200,
                    letterSpacing: 2,
                    shadows: [
                      Shadow(
                        color: NeonColors.cyan.withValues(alpha: 0.5),
                        blurRadius: 20,
                      ),
                      Shadow(
                        color: NeonColors.cyan.withValues(alpha: 0.2),
                        blurRadius: 40,
                      ),
                    ],
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
