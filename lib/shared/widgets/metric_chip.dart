import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Compact metric capsule used in Strengths / Weakness grids.
class MetricChip extends StatelessWidget {
  const MetricChip({
    super.key,
    required this.value,
    required this.name,
    required this.tone,
  });

  final String value;
  final String name;
  final MetricChipTone tone;

  @override
  Widget build(BuildContext context) {
    final valueColor = switch (tone) {
      MetricChipTone.strength => const Color(0xFF00FF44),
      MetricChipTone.weakness => const Color(0xFFFF4500),
    };

    final borderColor = switch (tone) {
      MetricChipTone.strength => const Color(0xFF00E63D),
      MetricChipTone.weakness => const Color(0xFFFF1A1A),
    };

    final bgColor = switch (tone) {
      MetricChipTone.strength => const Color(0xFF041A0B),
      MetricChipTone.weakness => const Color(0xFF1E0606),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: AppFonts.display,
              color: valueColor,
              fontWeight: FontWeight.w800,
              fontSize: 13.5,
              height: 1.1,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppFonts.display,
              color: AppColors.onBackground,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

enum MetricChipTone { strength, weakness }

