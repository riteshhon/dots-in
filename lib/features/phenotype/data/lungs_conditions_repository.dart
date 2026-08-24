import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/constants/app_assets.dart';
import 'lungs_conditions_models.dart';

class LungsConditionsRepository {
  const LungsConditionsRepository();

  /// Loads lungs seed JSON. For other organs (except Heart, which has its own
  /// screen/repo), reuses the same structure with renamed titles.
  Future<LungsConditionsData> load([String organName = 'Lungs']) async {
    final raw = await rootBundle.loadString(AppAssets.lungsConditionsJson);
    final base = LungsConditionsData.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );

    final organ = organName.trim();
    if (organ.isEmpty || organ.toLowerCase() == 'lungs') {
      return base;
    }

    return LungsConditionsData(
      screenTitle: '$organ Conditions Overview',
      hero: LungsHeroData(
        title: '$organ Organ Overview',
        imageAsset: base.hero.imageAsset,
        highlights: base.hero.highlights,
      ),
      gauge: LungsGaugeData(
        title: '$organ Condition',
        percent: base.gauge.percent,
      ),
      recommendation: LungsRecommendationData(
        title: '$organ Health Recommendation :',
        items: base.recommendation.items,
        strengthsTitle: base.recommendation.strengthsTitle,
        weaknessTitle: base.recommendation.weaknessTitle,
        strengths: base.recommendation.strengths,
        weaknesses: base.recommendation.weaknesses,
      ),
      riskAssessment: LungsRiskAssessmentData(
        title: '$organ Risk Assessment',
        metrics: base.riskAssessment.metrics,
      ),
    );
  }
}
