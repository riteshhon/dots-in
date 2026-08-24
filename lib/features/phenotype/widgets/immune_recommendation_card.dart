import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/metric_chip.dart';
import '../data/phenotype_models.dart';

/// Card presenting immune system recommendations, strengths, and weaknesses.
class ImmuneRecommendationCard extends StatelessWidget {
  const ImmuneRecommendationCard({super.key, required this.data});

  final ImmuneSystemData data;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF070D0E),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: AppColors.accentHolo.withValues(alpha: 0.50),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Title ────────────────────────────────────────────────────────
          Text(
            data.recommendationTitle,
            style: tt.headlineSmall?.copyWith(
              fontFamily: AppFonts.display,
              color: AppColors.onBackground,
              fontWeight: FontWeight.w600,
              fontSize: 15,
              letterSpacing: 0.35,
              height: 1.2,
            ),
          ),

          // ── Optional intro line ──────────────────────────────────────────
          if (data.recommendationIntro != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              data.recommendationIntro!,
              style: tt.bodySmall?.copyWith(
                fontFamily: AppFonts.body,
                color: AppColors.onSurfaceMuted,
                fontSize: 12.5,
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],

          // ── Bullet list ──────────────────────────────────────────────────
          const SizedBox(height: AppSpacing.sm),
          ...data.recommendations.map(
            (tip) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 6, right: 8),
                    child: Icon(Icons.circle, size: 5, color: AppColors.onBackground),
                  ),
                  Expanded(
                    child: Text(
                      tip,
                      style: tt.bodySmall?.copyWith(
                        fontFamily: AppFonts.body,
                        color: AppColors.onBackground,
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Strengths ────────────────────────────────────────────────────
          const SizedBox(height: AppSpacing.md),
          Text(
            data.strengthsTitle,
            style: tt.titleSmall?.copyWith(
              fontFamily: AppFonts.display,
              color: AppColors.onBackground,
              fontWeight: FontWeight.w600,
              fontSize: 13,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _MetricGrid(tags: data.strengths, tone: MetricChipTone.strength),

          // ── Weakness ─────────────────────────────────────────────────────
          const SizedBox(height: AppSpacing.lg),
          Text(
            data.weaknessTitle,
            style: tt.titleSmall?.copyWith(
              fontFamily: AppFonts.display,
              color: AppColors.onBackground,
              fontWeight: FontWeight.w600,
              fontSize: 13,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _MetricGrid(tags: data.weaknesses, tone: MetricChipTone.weakness),
        ],
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.tags, required this.tone});

  final List<MetricTag> tags;
  final MetricChipTone tone;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 8.0;
        final itemWidth = (constraints.maxWidth - gap * 2) / 3;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: tags
              .map(
                (tag) => SizedBox(
                  width: itemWidth,
                  child: MetricChip(value: tag.value, name: tag.name, tone: tone),
                ),
              )
              .toList(),
        );
      },
    );
  }
}
