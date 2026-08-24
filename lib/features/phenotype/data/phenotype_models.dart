import 'dart:ui' show Color, Offset;

import 'hologram_body_catalog.dart';

/// Root seed model for the Phenotype home screen.
class PhenotypeHomeData {
  const PhenotypeHomeData({
    required this.screenTitle,
    required this.tabs,
    required this.activeTab,
    required this.bodyOverview,
    required this.neuroMetrics,
    required this.condition,
    required this.immuneSystem,
  });

  final String screenTitle;
  final List<String> tabs;
  final String activeTab;
  final BodyOverviewData bodyOverview;
  final NeuroMetricsData neuroMetrics;
  final ConditionData condition;
  final ImmuneSystemData immuneSystem;

  factory PhenotypeHomeData.fromJson(
    Map<String, dynamic> json, {
    HologramBodyCatalog? bodyCatalog,
  }) {
    return PhenotypeHomeData(
      screenTitle: json['screen_title'] as String,
      tabs: (json['tabs'] as List<dynamic>).cast<String>(),
      activeTab: json['active_tab'] as String,
      bodyOverview: BodyOverviewData.fromJson(
        json['body_overview'] as Map<String, dynamic>,
        catalog: bodyCatalog,
      ),
      neuroMetrics: NeuroMetricsData.fromJson(
        json['neuro_metrics'] as Map<String, dynamic>,
      ),
      condition: ConditionData.fromJson(
        json['condition'] as Map<String, dynamic>,
      ),
      immuneSystem: ImmuneSystemData.fromJson(
        json['immune_system'] as Map<String, dynamic>,
      ),
    );
  }
}

class BodyOverviewData {
  const BodyOverviewData({
    required this.title,
    required this.highlights,
  });

  final String title;
  final List<BodyHighlight> highlights;

  factory BodyOverviewData.fromJson(
    Map<String, dynamic> json, {
    HologramBodyCatalog? catalog,
  }) {
    return BodyOverviewData(
      title: json['title'] as String,
      highlights: (json['highlights'] as List<dynamic>)
          .map(
            (e) => BodyHighlight.fromJson(
              e as Map<String, dynamic>,
              catalog: catalog,
            ),
          )
          .toList(),
    );
  }
}

class BodyHighlight {
  const BodyHighlight({
    required this.id,
    required this.location,
    required this.label,
    required this.type,
    required this.anchor,
    this.action,
    this.side,
  });

  final String id;
  final String location;
  final String label;
  final String type;
  final AnchorPoint anchor;
  final String? action;

  /// Screen side for the dialog: `left` or `right` (not anatomical side).
  final String? side;

  bool get isInfo => type == 'info';

  /// Dialog sits in this gutter; leader runs inward to the body hotspot.
  bool get tagOnLeft {
    if (side == 'left') return true;
    if (side == 'right') return false;
    // Default: warnings left, info right — matches hologram reference.
    return !isInfo;
  }

  factory BodyHighlight.fromJson(
    Map<String, dynamic> json, {
    HologramBodyCatalog? catalog,
  }) {
    final location = (json['location'] as String?) ?? '';
    final AnchorPoint anchor;
    if (json.containsKey('anchor') && json['anchor'] != null) {
      anchor = AnchorPoint.fromJson(
        json['anchor'] as Map<String, dynamic>,
        figureBounds: catalog?.figureBounds,
      );
    } else if (catalog != null) {
      final offset = catalog.anchorFor(location);
      anchor = AnchorPoint(
        x: offset.dx,
        y: offset.dy,
        figureBounds: catalog.figureBounds,
      );
    } else {
      anchor = const AnchorPoint(x: 0.5, y: 0.35);
    }
    return BodyHighlight(
      id: json['id'] as String,
      location: location,
      label: json['label'] as String,
      type: json['type'] as String,
      action: json['action'] as String?,
      side: json['side'] as String?,
      anchor: anchor,
    );
  }
}

class AnchorPoint {
  const AnchorPoint({
    required this.x,
    required this.y,
    this.space = AnchorSpace.image,
    this.figureBounds,
  });

  final double x;
  final double y;
  final AnchorSpace space;
  final FigureBounds? figureBounds;

  /// Normalized 0–1 coordinates relative to the full hologram PNG.
  Offset get normalized {
    switch (space) {
      case AnchorSpace.figure:
        final bounds = figureBounds ?? const FigureBounds(
          left: 0.05,
          top: 0.04,
          width: 0.90,
          height: 0.78,
        );
        return bounds.toImageSpace(Offset(x, y));
      case AnchorSpace.image:
        return Offset(x, y);
    }
  }

  factory AnchorPoint.fromJson(
    Map<String, dynamic> json, {
    FigureBounds? figureBounds,
  }) {
    final spaceRaw = json['space'] as String?;
    return AnchorPoint(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      space: spaceRaw == 'figure' ? AnchorSpace.figure : AnchorSpace.image,
      figureBounds: figureBounds,
    );
  }
}

enum AnchorSpace { image, figure }

class NeuroMetricsData {
  const NeuroMetricsData({
    required this.options,
    required this.active,
    required this.series,
  });

  final List<String> options;
  final String active;
  final Map<String, ChartSeriesData> series;

  ChartSeriesData seriesFor(String key) => series[key]!;

  factory NeuroMetricsData.fromJson(Map<String, dynamic> json) {
    final raw = json['series'] as Map<String, dynamic>;
    return NeuroMetricsData(
      options: (json['options'] as List<dynamic>).cast<String>(),
      active: json['active'] as String,
      series: raw.map(
        (k, v) => MapEntry(k, ChartSeriesData.fromJson(v as Map<String, dynamic>)),
      ),
    );
  }
}

class ChartSeriesData {
  const ChartSeriesData({
    required this.title,
    required this.yLabel,
    required this.xMin,
    required this.xMax,
    required this.yMin,
    required this.yMax,
    required this.threshold,
    required this.legend,
    required this.points,
  });

  final String title;
  final String yLabel;
  final double xMin;
  final double xMax;
  final double yMin;
  final double yMax;
  final double threshold;
  final List<ChartLegendItem> legend;
  final List<ChartPoint> points;

  factory ChartSeriesData.fromJson(Map<String, dynamic> json) {
    return ChartSeriesData(
      title: json['title'] as String,
      yLabel: json['y_label'] as String,
      xMin: (json['x_min'] as num).toDouble(),
      xMax: (json['x_max'] as num).toDouble(),
      yMin: (json['y_min'] as num).toDouble(),
      yMax: (json['y_max'] as num).toDouble(),
      threshold: (json['threshold'] as num).toDouble(),
      legend: (json['legend'] as List<dynamic>)
          .map((e) => ChartLegendItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      points: (json['points'] as List<dynamic>)
          .map((e) => ChartPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ChartPoint {
  const ChartPoint({required this.x, required this.y});

  final double x;
  final double y;

  factory ChartPoint.fromJson(Map<String, dynamic> json) {
    return ChartPoint(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
    );
  }
}

class ChartLegendItem {
  const ChartLegendItem({required this.label, required this.color});

  final String label;
  final Color color;

  factory ChartLegendItem.fromJson(Map<String, dynamic> json) {
    return ChartLegendItem(
      label: json['label'] as String,
      color: _parseHexColor(json['color'] as String),
    );
  }
}

class ConditionData {
  const ConditionData({
    required this.name,
    required this.predictionPercent,
    required this.predictionLabel,
    required this.aboutTitle,
    required this.description,
    required this.scoreTitle,
    required this.scoreSubtitle,
  });

  final String name;
  final int predictionPercent;
  final String predictionLabel;
  final String aboutTitle;
  final String description;
  final String scoreTitle;
  final String scoreSubtitle;

  factory ConditionData.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as String;
    return ConditionData(
      name: name,
      predictionPercent: json['prediction_percent'] as int,
      predictionLabel: json['prediction_label'] as String,
      aboutTitle: json['about_title'] as String,
      description: json['description'] as String,
      scoreTitle: json['score_title'] as String? ?? '$name Score',
      scoreSubtitle: json['score_subtitle'] as String? ?? 'From all projects',
    );
  }
}

class ImmuneSystemData {
  const ImmuneSystemData({
    required this.title,
    required this.strengthPercent,
    this.cardHeader,
    required this.recommendationTitle,
    this.recommendationIntro,
    required this.recommendations,
    required this.strengthsTitle,
    required this.weaknessTitle,
    required this.strengths,
    required this.weaknesses,
  });

  final String title;
  final double strengthPercent;
  final String? cardHeader;
  final String recommendationTitle;
  final String? recommendationIntro;
  final List<String> recommendations;
  final String strengthsTitle;
  final String weaknessTitle;
  final List<MetricTag> strengths;
  final List<MetricTag> weaknesses;

  factory ImmuneSystemData.fromJson(Map<String, dynamic> json) {
    return ImmuneSystemData(
      title: json['title'] as String,
      strengthPercent: (json['strength_percent'] as num).toDouble(),
      cardHeader: json['card_header'] as String?,
      recommendationTitle: json['recommendation_title'] as String,
      recommendationIntro: json['recommendation_intro'] as String?,
      recommendations:
          (json['recommendations'] as List<dynamic>).cast<String>(),
      strengthsTitle: json['strengths_title'] as String,
      weaknessTitle: json['weakness_title'] as String,
      strengths: (json['strengths'] as List<dynamic>)
          .map((e) => MetricTag.fromJson(e as Map<String, dynamic>))
          .toList(),
      weaknesses: (json['weaknesses'] as List<dynamic>)
          .map((e) => MetricTag.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MetricTag {
  const MetricTag({required this.value, required this.name});

  final String value;
  final String name;

  factory MetricTag.fromJson(Map<String, dynamic> json) {
    return MetricTag(
      value: json['value'] as String,
      name: json['name'] as String,
    );
  }
}

Color _parseHexColor(String hex) {
  var value = hex.replaceFirst('#', '');
  if (value.length == 6) value = 'FF$value';
  return Color(int.parse(value, radix: 16));
}
