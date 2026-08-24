import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/glow_card.dart';
import '../../shared/widgets/immune_strength_gauge.dart';
import '../../shared/widgets/metric_chip.dart';
import 'data/lungs_conditions_models.dart';
import 'data/lungs_conditions_repository.dart';
import 'data/phenotype_models.dart';
import 'widgets/lungs_organ_view.dart';

class LungsConditionsOverviewScreen extends StatelessWidget {
  const LungsConditionsOverviewScreen({
    super.key,
    this.repository = const LungsConditionsRepository(),
  });

  final LungsConditionsRepository repository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF061208), Color(0xFF000000), Color(0xFF090203)],
            stops: [0, 0.42, 1],
          ),
        ),
        child: SafeArea(
          child: FutureBuilder<LungsConditionsData>(
            future: repository.load(),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.accentHolo),
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return Center(
                  child: Text(
                    'Unable to load lungs overview',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                );
              }

              final data = snapshot.data!;

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      4.0,
                      AppSpacing.screen,
                      AppSpacing.xxl,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _ScreenHeader(title: data.screenTitle),
                        const SizedBox(height: 4.0),
                        LungsOrganView(data: data.hero),
                        const SizedBox(height: 48.0),
                        ImmuneStrengthGauge(
                          title: data.gauge.title,
                          percent: data.gauge.percent,
                          accentColor: const Color(0xFFFFCC00),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _LungsRecommendationCard(data: data.recommendation),
                        const SizedBox(height: AppSpacing.xl),
                        _RiskAssessmentSection(data: data.riskAssessment),
                      ]),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ScreenHeader extends StatelessWidget {
  const _ScreenHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const Text(
              'Phenotype',
              style: TextStyle(
                fontFamily: AppFonts.display,
                color: Colors.white,
                fontSize: 15.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            const Icon(
              Icons.smart_toy_outlined,
              color: Colors.white70,
              size: 22,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: AppFonts.display,
            color: Colors.white,
            fontSize: 17.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _LungsRecommendationCard extends StatelessWidget {
  const _LungsRecommendationCard({required this.data});

  final LungsRecommendationData data;

  @override
  Widget build(BuildContext context) {
    return GlowCard(
      borderRadius: AppSpacing.radiusLg,
      borderColor: AppColors.accentHolo,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.title,
            style: const TextStyle(
              fontFamily: AppFonts.display,
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 17.5,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 12),
          ...data.items.map(
            (item) => Padding(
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
                      item,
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
          children: [
            for (final tag in tags)
              SizedBox(
                width: itemWidth,
                child: MetricChip(value: tag.value, name: tag.name, tone: tone),
              ),
          ],
        );
      },
    );
  }
}

class _RiskAssessmentSection extends StatelessWidget {
  const _RiskAssessmentSection({required this.data});

  final LungsRiskAssessmentData data;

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
          _RiskMetricCard(metric: metric),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _RiskMetricCard extends StatelessWidget {
  const _RiskMetricCard({required this.metric});

  final LungsRiskMetric metric;

  @override
  Widget build(BuildContext context) {
    final tone = metric.tone;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tone.borderColor.withValues(alpha: 0.85), width: 1.2),
        gradient: LinearGradient(
          colors: [tone.backgroundStart, const Color(0xFF060707)],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: tone.borderColor.withValues(alpha: 0.14),
              border: Border.all(
                color: tone.borderColor.withValues(alpha: 0.35),
                width: 1.0,
              ),
            ),
            child: Icon(
              Icons.verified_outlined,
              size: 20,
              color: tone.borderColor,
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
                    fontSize: 11.0,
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
              color: tone.valueColor,
              fontFamily: AppFonts.display,
              fontSize: 24.0,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

extension on LungsRiskTone {
  Color get borderColor => switch (this) {
    LungsRiskTone.positive => const Color(0xFF00FF44),
    LungsRiskTone.warning => const Color(0xFFFF9D00),
    LungsRiskTone.danger => const Color(0xFFFF3B3B),
  };

  Color get valueColor => switch (this) {
    LungsRiskTone.positive => const Color(0xFF00FF44),
    LungsRiskTone.warning => const Color(0xFFFF9D00),
    LungsRiskTone.danger => const Color(0xFFFF3B3B),
  };

  Color get backgroundStart => switch (this) {
    LungsRiskTone.positive => const Color(0xFF072111),
    LungsRiskTone.warning => const Color(0xFF261A05),
    LungsRiskTone.danger => const Color(0xFF270808),
  };
}
