import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../painters/immune_gauge_painter.dart';

/// Responsive native UI gauge widget displaying animated tachometer meter.
class ImmuneStrengthGauge extends StatefulWidget {
  const ImmuneStrengthGauge({
    super.key,
    required this.percent,
    required this.title,
    this.accentColor = const Color(0xFFFF3B3B),
  });

  /// Percent value (e.g. 30 for 30%).
  final double percent;
  final String title;

  /// Custom gauge theme color (e.g. Yellow Color(0xFFFFCC00) for Lungs, Red for Immune).
  final Color accentColor;

  @override
  State<ImmuneStrengthGauge> createState() => _ImmuneStrengthGaugeState();
}

class _ImmuneStrengthGaugeState extends State<ImmuneStrengthGauge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _progress = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _animController.forward();
  }

  @override
  void didUpdateWidget(covariant ImmuneStrengthGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.percent != widget.percent || oldWidget.accentColor != widget.accentColor) {
      _animController
        ..value = 0.0
        ..forward();
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final targetFraction = (widget.percent / 100.0).clamp(0.0, 1.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: Text(
              widget.title,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: const TextStyle(
                fontFamily: AppFonts.display,
                color: Colors.white,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;
            final gaugeWidth = math.min(maxWidth, 420.0);
            final gaugeHeight = gaugeWidth * 0.90;

            return Center(
              child: SizedBox(
                width: gaugeWidth,
                height: gaugeHeight,
                child: AnimatedBuilder(
                  animation: _progress,
                  builder: (context, _) {
                    final currentProgress = targetFraction * _progress.value;
                    final animatedPercent =
                        (widget.percent * _progress.value).round().clamp(0, 100);

                    // Calculations matching hub center in painter
                    final minDim = math.min(gaugeWidth, gaugeHeight);
                    final radius = minDim * 0.38;
                    final hubRadius = radius - (radius * 0.36);
                    final hubCenterY = gaugeHeight * 0.46;
                    final fontSize = (hubRadius * 0.65).clamp(24.0, 48.0);

                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // Native Custom Paint Vector Meter
                        Positioned.fill(
                          child: CustomPaint(
                            painter: ImmuneGaugePainter(
                              progress: currentProgress,
                              accentColor: widget.accentColor,
                            ),
                          ),
                        ),

                        // Animated Center Percentage Text Display
                        Positioned(
                          top: hubCenterY - hubRadius,
                          left: (gaugeWidth / 2) - hubRadius,
                          width: hubRadius * 2,
                          height: hubRadius * 2,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '$animatedPercent%',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: fontSize,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  height: 1.0,
                                  letterSpacing: -1.0,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withValues(alpha: 0.8),
                                      offset: const Offset(0, 2),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

