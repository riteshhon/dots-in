import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Dark glass card with optional glowing border.
class GlowCard extends StatelessWidget {
  const GlowCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.glow = false,
    this.borderRadius = AppSpacing.radiusXl,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool glow;
  final double borderRadius;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final color = borderColor ?? AppColors.accentHolo;

    return Container(
      width: double.infinity,
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xF0080A08),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: glow
              ? color.withValues(alpha: 0.75)
              : (borderColor ?? AppColors.outline).withValues(alpha: 0.55),
          width: glow ? 1.2 : 0.9,
        ),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.32),
                  blurRadius: 24,
                  spreadRadius: 0,
                ),
                BoxShadow(
                  color: color.withValues(alpha: 0.12),
                  blurRadius: 40,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}
