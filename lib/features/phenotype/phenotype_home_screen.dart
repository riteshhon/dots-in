import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/activity_levels_chart.dart';
import '../../shared/widgets/immune_strength_gauge.dart';
import '../../shared/widgets/segmented_pill.dart';
import 'data/phenotype_models.dart';
import 'data/phenotype_repository.dart';
import 'lungs_conditions_overview_screen.dart';
import 'widgets/condition_about_card.dart';
import 'widgets/health_conditions_overview.dart';
import 'widgets/immune_recommendation_card.dart';
import 'widgets/phenotype_header.dart';

/// Phenotype home screen — data-driven from JSON seed.
class PhenotypeHomeScreen extends StatefulWidget {
  const PhenotypeHomeScreen({
    super.key,
    this.repository = const PhenotypeRepository(),
  });

  final PhenotypeRepository repository;

  @override
  State<PhenotypeHomeScreen> createState() => _PhenotypeHomeScreenState();
}

class _PhenotypeHomeScreenState extends State<PhenotypeHomeScreen> {
  late Future<PhenotypeHomeData> _future;
  String? _activeTab;
  String? _activeNeuro;
  ChartSeriesData? _previousSeries;

  @override
  void initState() {
    super.initState();
    _future = widget.repository.loadHome();
  }

  void _onNeuroChanged(String next, NeuroMetricsData neuro) {
    if (next == _activeNeuro) return;
    setState(() {
      _previousSeries = neuro.seriesFor(_activeNeuro ?? neuro.active);
      _activeNeuro = next;
    });
  }

  void _onHighlightTap(BodyHighlight highlight) {
    if (highlight.id == 'lungs') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const LungsConditionsOverviewScreen(),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          highlight.action != null
              ? '${highlight.label} - ${highlight.action}'
              : highlight.label,
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF06140A), Color(0xFF000000), Color(0xFF0A0505)],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: FutureBuilder<PhenotypeHomeData>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.accentHolo),
                );
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return Center(
                  child: Text(
                    'Unable to load phenotype data',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                );
              }

              final data = snapshot.data!;
              final activeTab = _activeTab ?? data.activeTab;
              final activeNeuro = _activeNeuro ?? data.neuroMetrics.active;
              final series = data.neuroMetrics.seriesFor(activeNeuro);

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen,
                    ),
                    child: PhenotypeHeader(
                      title: data.screenTitle,
                      tabs: data.tabs,
                      activeTab: activeTab,
                      onTabSelected: (tab) =>
                          setState(() => _activeTab = tab),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: CustomScrollView(
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.screen,
                            AppSpacing.sm,
                            AppSpacing.screen,
                            AppSpacing.xxl,
                          ),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate([
                              HealthConditionsOverview(
                                data: data.bodyOverview,
                                onHighlightTap: _onHighlightTap,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Center(
                                child: SegmentedPill(
                                  options: data.neuroMetrics.options,
                                  selected: activeNeuro,
                                  accentSelected: true,
                                  onSelected: (v) =>
                                      _onNeuroChanged(v, data.neuroMetrics),
                                ),
                              ),
                        const SizedBox(height: AppSpacing.xl),
                        ActivityLevelsChart(
                          series: series,
                          previousSeries: _previousSeries,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        ConditionAboutCard(data: data.condition),
                        const SizedBox(height: AppSpacing.xl),
                        ImmuneStrengthGauge(
                          title: data.immuneSystem.title,
                          percent: data.immuneSystem.strengthPercent,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        ImmuneRecommendationCard(data: data.immuneSystem),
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
