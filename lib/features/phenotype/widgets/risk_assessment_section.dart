import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../data/lungs_conditions_models.dart';
import '../mentzer_detail_screen.dart';

/// Chronic disease risk assessment list for organ overview screens.
class RiskAssessmentSection extends StatelessWidget {
  const RiskAssessmentSection({
    super.key,
    required this.data,
    this.dangerAccent = const Color(0xFFFF3B3B),
    this.dangerBackgroundStart,
    this.cardGradientEnd = const Color(0xFF060707),
  });

  final LungsRiskAssessmentData data;
  final Color dangerAccent;
  final Color? dangerBackgroundStart;
  final Color cardGradientEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          data.title,
          style: const TextStyle(
            fontFamily: AppFonts.display,
            color: Colors.white,
            fontSize: 17.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 14),
        for (final metric in data.metrics) ...[
          _RiskMetricCard(
            metric: metric,
            dangerAccent: dangerAccent,
            dangerBackgroundStart: dangerBackgroundStart,
            cardGradientEnd: cardGradientEnd,
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _RiskMetricCard extends StatelessWidget {
  const _RiskMetricCard({
    required this.metric,
    required this.dangerAccent,
    required this.dangerBackgroundStart,
    required this.cardGradientEnd,
  });

  final LungsRiskMetric metric;
  final Color dangerAccent;
  final Color? dangerBackgroundStart;
  final Color cardGradientEnd;

  @override
  Widget build(BuildContext context) {
    final colors = metric.tone.colors(
      dangerAccent: dangerAccent,
      dangerBackgroundStart: dangerBackgroundStart,
    );
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MentzerDetailScreen(
              value: metric.value,
              status: metric.tone == LungsRiskTone.positive ? 'optimal' : 'moderate',
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colors.border.withValues(alpha: 0.85),
            width: 1.2,
          ),
          gradient: LinearGradient(
            colors: [colors.backgroundStart, cardGradientEnd],
          ),
        ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: colors.border.withValues(alpha: 0.14),
              border: Border.all(color: colors.border.withValues(alpha: 0.35)),
            ),
            child: Icon(
              Icons.verified_outlined,
              size: 20,
              color: colors.border,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metric.name,
                  style: const TextStyle(
                    fontFamily: AppFonts.body,
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  metric.reference,
                  style: const TextStyle(
                    fontFamily: AppFonts.body,
                    color: Color(0xFF9EA3A2),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            metric.value,
            style: TextStyle(
              color: colors.value,
              fontFamily: AppFonts.display,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    ),
    );
  }
}

extension LungsRiskToneColors on LungsRiskTone {
  ({Color border, Color value, Color backgroundStart}) colors({
    Color dangerAccent = const Color(0xFFFF3B3B),
    Color? dangerBackgroundStart,
  }) {
    return switch (this) {
      LungsRiskTone.positive => (
        border: const Color(0xFF00FF44),
        value: const Color(0xFF00FF44),
        backgroundStart: const Color(0xFF072111),
      ),
      LungsRiskTone.warning => (
        border: const Color(0xFFFF9D00),
        value: const Color(0xFFFF9D00),
        backgroundStart: const Color(0xFF261A05),
      ),
      LungsRiskTone.danger => (
        border: dangerAccent,
        value: dangerAccent,
        backgroundStart: dangerBackgroundStart ?? const Color(0xFF270808),
      ),
    };
  }
}
