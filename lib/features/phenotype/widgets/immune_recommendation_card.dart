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
    final headerTitle = data.cardHeader ?? 'Immune System Recommendation:';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF070D0E),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: AppColors.accentHolo.withValues(alpha: 0.50),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header Title ("Immune System Recommendation:") ───────────────
          Text(
            headerTitle,
            style: const TextStyle(
              fontFamily: AppFonts.display,
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 17.5,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 8),

          // ── Subtitle / Intro ─────────────────────────────────────────────
          Text(
            data.recommendationTitle,
            style: const TextStyle(
              fontFamily: AppFonts.body,
              color: Colors.white,
              fontSize: 11.5,
              height: 1.40,
              fontWeight: FontWeight.w500,
            ),
          ),

          // ── "We recommend:" label ───────────────────────────────────────
          if (data.recommendationIntro != null) ...[
            const SizedBox(height: 10),
            Text(
              data.recommendationIntro!,
              style: const TextStyle(
                fontFamily: AppFonts.body,
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],

          // ── Bullet list ──────────────────────────────────────────────────
          const SizedBox(height: 8),
          ...data.recommendations.map(
            (tip) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 6, right: 8),
                    child: Icon(Icons.circle, size: 4.5, color: Colors.white),
                  ),
                  Expanded(
                    child: Text(
                      tip,
                      style: const TextStyle(
                        fontFamily: AppFonts.body,
                        color: Colors.white,
                        fontSize: 11.5,
                        height: 1.40,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // ── Strengths ────────────────────────────────────────────────────
          Text(
            data.strengthsTitle,
            style: const TextStyle(
              fontFamily: AppFonts.display,
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 19.0,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 10),
          _MetricGrid(tags: data.strengths, tone: MetricChipTone.strength),
          const SizedBox(height: 16),

          // ── Weakness ─────────────────────────────────────────────────────
          Text(
            data.weaknessTitle,
            style: const TextStyle(
              fontFamily: AppFonts.display,
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 19.0,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 10),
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
