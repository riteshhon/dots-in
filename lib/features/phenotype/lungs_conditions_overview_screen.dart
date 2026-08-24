import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/glow_card.dart';
import '../../shared/widgets/immune_strength_gauge.dart';
import '../../shared/widgets/metric_chip.dart';
import '../../shared/widgets/metric_grid.dart';
import 'data/lungs_conditions_models.dart';
import 'data/lungs_conditions_repository.dart';
import 'widgets/lungs_organ_view.dart';
import 'widgets/organ_conditions_app_bar.dart';
import 'widgets/risk_assessment_section.dart';

class LungsConditionsOverviewScreen extends StatelessWidget {
  const LungsConditionsOverviewScreen({
    super.key,
    this.organName = 'Lungs',
    this.repository = const LungsConditionsRepository(),
  });

  final String organName;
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
            colors: [Color(0xFF281F03), Color(0xFF000000), Color(0xFF1E1702)],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: FutureBuilder<LungsConditionsData>(
            future: repository.load(organName),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.accentHolo),
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return Center(
                  child: Text(
                    'Unable to load organ overview',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                );
              }

              final data = snapshot.data!;

              return Column(
                children: [
                  OrganConditionsAppBar(organName: organName),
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
                                accentColor: const Color(0xFFFFCC00),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              _LungsRecommendationCard(
                                data: data.recommendation,
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              RiskAssessmentSection(data: data.riskAssessment),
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
              fontSize: 19,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 10),
          MetricGrid(tags: data.strengths, tone: MetricChipTone.strength),
          const SizedBox(height: 16),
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
      ),
    );
  }
}
