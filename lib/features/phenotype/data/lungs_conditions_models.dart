import 'dart:ui';

import 'phenotype_models.dart';

class LungsConditionsData {
  const LungsConditionsData({
    required this.screenTitle,
    required this.hero,
    required this.gauge,
    required this.recommendation,
    required this.riskAssessment,
  });

  final String screenTitle;
  final LungsHeroData hero;
  final LungsGaugeData gauge;
  final LungsRecommendationData recommendation;
  final LungsRiskAssessmentData riskAssessment;

  factory LungsConditionsData.fromJson(Map<String, dynamic> json) {
    return LungsConditionsData(
      screenTitle: json['screen_title'] as String,
      hero: LungsHeroData.fromJson(json['hero'] as Map<String, dynamic>),
      gauge: LungsGaugeData.fromJson(json['gauge'] as Map<String, dynamic>),
      recommendation: LungsRecommendationData.fromJson(
        json['recommendation'] as Map<String, dynamic>,
      ),
      riskAssessment: LungsRiskAssessmentData.fromJson(
        json['risk_assessment'] as Map<String, dynamic>,
      ),
    );
  }
}

class LungsHeroData {
  const LungsHeroData({
    required this.title,
    required this.imageAsset,
    required this.parts,
    required this.highlights,
  });

  final String title;
  final String imageAsset;
  final Map<String, Offset> parts;
  final List<LungsHighlight> highlights;

  factory LungsHeroData.fromJson(Map<String, dynamic> json) {
    final partsJson = json['parts'] as Map<String, dynamic>;
    final parts = partsJson.map(
      (key, value) => MapEntry(
        key,
        Offset((value['x'] as num).toDouble(), (value['y'] as num).toDouble()),
      ),
    );

    return LungsHeroData(
      title: json['title'] as String,
      imageAsset: json['image_asset'] as String,
      parts: parts,
      highlights: (json['highlights'] as List<dynamic>)
          .map(
            (entry) =>
                LungsHighlight.fromJson(entry as Map<String, dynamic>, parts),
          )
          .toList(),
    );
  }
}

class LungsHighlight {
  const LungsHighlight({
    required this.id,
    required this.part,
    required this.label,
    required this.type,
    required this.anchor,
    this.action,
    this.side = 'left',
  });

  final String id;
  final String part;
  final String label;
  final String type;
  final Offset anchor;
  final String? action;
  final String side;

  bool get isInfo => type == 'info';
  bool get tagOnLeft => side == 'left';

  factory LungsHighlight.fromJson(
    Map<String, dynamic> json,
    Map<String, Offset> parts,
  ) {
    final part = json['part'] as String;

    return LungsHighlight(
      id: json['id'] as String,
      part: part,
      label: json['label'] as String,
      type: json['type'] as String,
      action: json['action'] as String?,
      side: json['side'] as String? ?? 'left',
      anchor: parts[part] ?? const Offset(0.5, 0.5),
    );
  }
}

class LungsGaugeData {
  const LungsGaugeData({required this.title, required this.percent});

  final String title;
  final double percent;

  factory LungsGaugeData.fromJson(Map<String, dynamic> json) {
    return LungsGaugeData(
      title: json['title'] as String,
      percent: (json['percent'] as num).toDouble(),
    );
  }
}

class LungsRecommendationData {
  const LungsRecommendationData({
    required this.title,
    required this.items,
    required this.strengthsTitle,
    required this.weaknessTitle,
    required this.strengths,
    required this.weaknesses,
  });

  final String title;
  final List<String> items;
  final String strengthsTitle;
  final String weaknessTitle;
  final List<MetricTag> strengths;
  final List<MetricTag> weaknesses;

  factory LungsRecommendationData.fromJson(Map<String, dynamic> json) {
    return LungsRecommendationData(
      title: json['title'] as String,
      items: (json['items'] as List<dynamic>).cast<String>(),
      strengthsTitle: json['strengths_title'] as String,
      weaknessTitle: json['weakness_title'] as String,
      strengths: (json['strengths'] as List<dynamic>)
          .map((entry) => MetricTag.fromJson(entry as Map<String, dynamic>))
          .toList(),
      weaknesses: (json['weaknesses'] as List<dynamic>)
          .map((entry) => MetricTag.fromJson(entry as Map<String, dynamic>))
          .toList(),
    );
  }
}

class LungsRiskAssessmentData {
  const LungsRiskAssessmentData({required this.title, required this.metrics});

  final String title;
  final List<LungsRiskMetric> metrics;

  factory LungsRiskAssessmentData.fromJson(Map<String, dynamic> json) {
    return LungsRiskAssessmentData(
      title: json['title'] as String,
      metrics: (json['metrics'] as List<dynamic>)
          .map(
            (entry) => LungsRiskMetric.fromJson(entry as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class LungsRiskMetric {
  const LungsRiskMetric({
    required this.name,
    required this.reference,
    required this.value,
    required this.tone,
  });

  final String name;
  final String reference;
  final String value;
  final LungsRiskTone tone;

  factory LungsRiskMetric.fromJson(Map<String, dynamic> json) {
    return LungsRiskMetric(
      name: json['name'] as String,
      reference: json['reference'] as String,
      value: json['value'] as String,
      tone: LungsRiskTone.values.byName(json['tone'] as String),
    );
  }
}

enum LungsRiskTone { positive, warning, danger }
