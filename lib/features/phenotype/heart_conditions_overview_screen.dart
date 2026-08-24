import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/immune_strength_gauge.dart';
import '../../shared/widgets/metric_chip.dart';
import '../../shared/widgets/metric_grid.dart';
import 'data/heart_conditions_repository.dart';
import 'data/lungs_conditions_models.dart';
import 'widgets/lungs_organ_view.dart';
import 'widgets/organ_conditions_app_bar.dart';
import 'widgets/risk_assessment_section.dart';

/// Heart Conditions Overview — crimson theme variant of organ overview.
class HeartConditionsOverviewScreen extends StatelessWidget {
  const HeartConditionsOverviewScreen({
    super.key,
    this.repository = const HeartConditionsRepository(),
  });

  final HeartConditionsRepository repository;

  static const _accent = Color(0xFFFF2A2A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2E0303), Color(0xFF000000), Color(0xFF1E0202)],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: FutureBuilder<LungsConditionsData>(
            future: repository.load(),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(
                  child: CircularProgressIndicator(color: _accent),
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return Center(
                  child: Text(
                    'Unable to load heart overview',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                );
              }

              final data = snapshot.data!;

              return Column(
                children: [
                  const OrganConditionsAppBar(organName: 'Heart'),
                  Expanded(
                    child: CustomScrollView(
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.screen,
                            4,
                            AppSpacing.screen,
                            AppSpacing.xxl,
                          ),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate([
                              OrganConditionsScreenTitle(
                                title: data.screenTitle,
                              ),
                              const SizedBox(height: 4),
                              LungsOrganView(data: data.hero),
                              const SizedBox(height: 48),
                              ImmuneStrengthGauge(
                                title: data.gauge.title,
                                percent: data.gauge.percent,
                                accentColor: _accent,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              _HeartRecommendationCard(
                                data: data.recommendation,
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              _HeartWeaknessSection(data: data.recommendation),
                              const SizedBox(height: AppSpacing.xl),
                              RiskAssessmentSection(
                                data: data.riskAssessment,
                                dangerAccent: _accent,
                                dangerBackgroundStart: const Color(0xFF330808),
                                cardGradientEnd: const Color(0xFF0E0202),
                              ),
                            ]),
                          ),
                        ),
                      ],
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

class _HeartRecommendationCard extends StatelessWidget {
  const _HeartRecommendationCard({required this.data});

  final LungsRecommendationData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: HeartConditionsOverviewScreen._accent.withValues(alpha: 0.40),
          width: 1.2,
        ),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2C0404), Color(0xFF140101)],
        ),
      ),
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
              fontSize: 16.5,
              height: 1.35,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 14),
          ...data.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                item,
                style: const TextStyle(
                  fontFamily: AppFonts.body,
                  color: Colors.white,
                  fontSize: 11.5,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeartWeaknessSection extends StatelessWidget {
  const _HeartWeaknessSection({required this.data});

  final LungsRecommendationData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          data.weaknessTitle,
          style: const TextStyle(
            fontFamily: AppFonts.display,
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 19,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 10),
        MetricGrid(tags: data.weaknesses, tone: MetricChipTone.weakness),
      ],
    );
  }
}
