import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../features/phenotype/data/phenotype_models.dart';
import '../painters/gradient_line_chart_painter.dart';
import 'glow_card.dart';

/// Line-chart card showing physical activity levels for the active neuro metric.
///
/// Animates on series change (draw-in on first load, morph between series).
class ActivityLevelsChart extends StatefulWidget {
  const ActivityLevelsChart({
    super.key,
    required this.series,
    required this.previousSeries,
  });

  final ChartSeriesData series;
  final ChartSeriesData? previousSeries;

  @override
  State<ActivityLevelsChart> createState() => _ActivityLevelsChartState();
}

class _ActivityLevelsChartState extends State<ActivityLevelsChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drawCtrl;
  late Animation<double> _draw;
  late Animation<double> _morph;

  @override
  void initState() {
    super.initState();
    _drawCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _configure();
    _drawCtrl.forward();
  }

  void _configure({bool morphing = false}) {
    if (morphing) {
      _morph = CurvedAnimation(parent: _drawCtrl, curve: Curves.easeInOutCubic);
      _draw = const AlwaysStoppedAnimation(1);
    } else {
      _draw = CurvedAnimation(parent: _drawCtrl, curve: Curves.easeOutCubic);
      _morph = const AlwaysStoppedAnimation(1);
    }
  }

  @override
  void didUpdateWidget(covariant ActivityLevelsChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.series != widget.series) {
      _configure(morphing: widget.previousSeries != null);
      _drawCtrl
        ..value = 0
        ..forward();
    }
  }

  @override
  void dispose() {
    _drawCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlowCard(
      glow: false,
      borderColor: AppColors.accentPositive,
      borderRadius: AppSpacing.radiusLg,
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.series.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.onBackground,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  letterSpacing: 0.15,
                  height: 1.3,
                ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 148,
            child: AnimatedBuilder(
              animation: _drawCtrl,
              builder: (context, _) {
                return LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Y-axis label
                        Positioned(
                          left: 0,
                          top: 32,
                          bottom: 28,
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: Text(
                              widget.series.yLabel,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppColors.onSurfaceMuted,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.3,
                                  ),
                            ),
                          ),
                        ),
                        // Chart
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: RepaintBoundary(
                              child: CustomPaint(
                                size: Size(constraints.maxWidth - 8, constraints.maxHeight),
                                painter: GradientLineChartPainter(
                                  series: widget.series,
                                  morphFrom: widget.previousSeries,
                                  drawProgress: _draw.value,
                                  morphT: _morph.value,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Legend
                        Positioned(
                          top: 2,
                          right: 2,
                          child: _ChartLegend(items: widget.series.legend),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Legend ──────────────────────────────────────────────────────────────────

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.items});

  final List<ChartLegendItem> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xE6080A08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.outline.withValues(alpha: 0.8)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: items
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: item.color,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: item.color.withValues(alpha: 0.65),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          item.label,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                fontSize: 8.5,
                                color: AppColors.onSurfaceMuted,
                                fontWeight: FontWeight.w500,
                                height: 1.2,
                              ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}
