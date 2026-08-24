import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Futuristic tachometer circular gauge painter matching reference UI design.
class ImmuneGaugePainter extends CustomPainter {
  ImmuneGaugePainter({
    required this.progress,
    this.glowPulse = 1.0,
  });

  /// Clamped progress value (0.0 to 1.0).
  final double progress;

  /// Optional glow pulse multiplier for subtle ambient breathing effect.
  final double glowPulse;

  @override
  void paint(Canvas canvas, Size size) {
    final clampedProgress = progress.clamp(0.0, 1.0);
    final minDim = math.min(size.width, size.height);
    final center = Offset(size.width / 2, size.height * 0.46);
    final radius = minDim * 0.38;

    if (radius <= 0) return;

    // Tachometer scale angles: start at ~130° (~7 o'clock) sweep 280° to ~410° (~5 o'clock)
    const startAngle = math.pi * 0.72; // ~130°
    const sweepAngle = math.pi * 1.56; // ~280°

    // -------------------------------------------------------------------------
    // 1. Ambient Background Soft Radial Glow
    // -------------------------------------------------------------------------
    final bgGlowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF6E0D0D).withValues(alpha: 0.45 * glowPulse),
          const Color(0xFF280505).withValues(alpha: 0.20 * glowPulse),
          Colors.transparent,
        ],
        stops: const [0.0, 0.60, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.45));
    canvas.drawCircle(center, radius * 1.45, bgGlowPaint);

    // -------------------------------------------------------------------------
    // 2. Outer Glowing Crimson Ring Circle
    // -------------------------------------------------------------------------
    final outerRingRadius = radius + (radius * 0.14);

    // Soft Outer Glow Aura
    canvas.drawCircle(
      center,
      outerRingRadius,
      Paint()
        ..color = const Color(0xFFFF3B3B).withValues(alpha: 0.35 * glowPulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(3.0, radius * 0.03)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.035),
    );

    // Crisp Outer Ring Line
    canvas.drawCircle(
      center,
      outerRingRadius,
      Paint()
        ..color = const Color(0xFFFF3B3B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, radius * 0.012),
    );

    // -------------------------------------------------------------------------
    // 3. Top Cyan Downward Arrow Indicator (▼ at 12 o'clock, value 40)
    // -------------------------------------------------------------------------
    final arrowTipY = center.dy - outerRingRadius + (radius * 0.01);
    final arrowSize = math.max(7.0, radius * 0.075);
    final cyanColor = const Color(0xFF70FFD0);

    final arrowPath = Path()
      ..moveTo(center.dx - arrowSize, arrowTipY - arrowSize * 1.2)
      ..lineTo(center.dx + arrowSize, arrowTipY - arrowSize * 1.2)
      ..lineTo(center.dx, arrowTipY)
      ..close();

    // Arrow Glow
    canvas.drawPath(
      arrowPath,
      Paint()
        ..color = cyanColor.withValues(alpha: 0.5)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.02),
    );

    // Solid Arrow
    canvas.drawPath(
      arrowPath,
      Paint()..color = cyanColor,
    );

    // Top Cyan "40" Text Label right below the arrow tip
    final topTextPainter = TextPainter(
      text: TextSpan(
        text: '40',
        style: TextStyle(
          color: cyanColor,
          fontSize: math.max(11.0, radius * 0.095),
          fontWeight: FontWeight.w800,
          fontFamily: 'Manrope',
          letterSpacing: 0.5,
          shadows: [
            Shadow(
              color: cyanColor.withValues(alpha: 0.6),
              blurRadius: 6,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    topTextPainter.paint(
      canvas,
      Offset(
        center.dx - topTextPainter.width / 2,
        arrowTipY + (radius * 0.04),
      ),
    );

    // -------------------------------------------------------------------------
    // 4. Perimeter Radial Scale Ticks
    // -------------------------------------------------------------------------
    const totalTicks = 72;
    final tickInnerR = radius + (radius * 0.02);
    final tickOuterR = radius + (radius * 0.10);

    for (var i = 0; i <= totalTicks; i++) {
      final t = i / totalTicks;
      final angle = startAngle + (sweepAngle * t);
      final isMajor = i % 18 == 0;
      final isPassed = t <= clampedProgress;

      final currentInnerR = isMajor ? tickInnerR - (radius * 0.03) : tickInnerR;
      final currentOuterR = tickOuterR;

      final p1 = Offset(
        center.dx + math.cos(angle) * currentInnerR,
        center.dy + math.sin(angle) * currentInnerR,
      );
      final p2 = Offset(
        center.dx + math.cos(angle) * currentOuterR,
        center.dy + math.sin(angle) * currentOuterR,
      );

      final tickColor = isPassed
          ? const Color(0xFFFF4D4D)
          : (isMajor ? const Color(0xFF7A2020) : const Color(0xFF381010));

      final tickWidth = isMajor ? math.max(1.8, radius * 0.016) : math.max(1.0, radius * 0.008);

      if (isPassed && isMajor) {
        // Glow for active major ticks
        canvas.drawLine(
          p1,
          p2,
          Paint()
            ..color = const Color(0xFFFF4D4D).withValues(alpha: 0.6)
            ..strokeWidth = tickWidth * 2
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.015),
        );
      }

      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = tickColor
          ..strokeWidth = tickWidth,
      );
    }

    // -------------------------------------------------------------------------
    // 5. Scale Numeric Labels (0, 20, 60, 80 - excluding top 40 drawn above)
    // -------------------------------------------------------------------------
    final labelConfigs = [
      (val: '0', t: 0.0, isTop: false),
      (val: '20', t: 0.25, isTop: false),
      (val: '60', t: 0.75, isTop: false),
      (val: '80', t: 1.00, isTop: false),
    ];

    final labelR = radius - (radius * 0.04);
    final labelFontSize = math.max(10.0, radius * 0.085);

    for (final cfg in labelConfigs) {
      final angle = startAngle + (sweepAngle * cfg.t);
      final pos = Offset(
        center.dx + math.cos(angle) * labelR,
        center.dy + math.sin(angle) * labelR,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: cfg.val,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.90),
            fontSize: labelFontSize,
            fontWeight: FontWeight.w700,
            fontFamily: 'Manrope',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(
        canvas,
        Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2),
      );
    }

    // -------------------------------------------------------------------------
    // 6. Inner Glowing Segmented Progress Bar Arc
    // -------------------------------------------------------------------------
    const blockCount = 32;
    final activeBlocks = (clampedProgress * blockCount).round();
    final blockSweep = sweepAngle / blockCount;
    final segInnerR = radius - (radius * 0.32);
    final segOuterR = radius - (radius * 0.16);
    final segStrokeWidth = math.max(2.5, radius * 0.024);

    // Glowing Backdrop Sweep Arc for active region
    if (clampedProgress > 0.01) {
      final backdropGlowPaint = Paint()
        ..shader = SweepGradient(
          startAngle: startAngle,
          endAngle: startAngle + sweepAngle,
          colors: const [
            Color(0xFFFF6600),
            Color(0xFFFF3B3B),
            Color(0xFFFF1A1A),
          ],
          transform: GradientRotation(startAngle),
        ).createShader(Rect.fromCircle(center: center, radius: (segInnerR + segOuterR) / 2))
        ..style = PaintingStyle.stroke
        ..strokeWidth = segOuterR - segInnerR
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.06);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: (segInnerR + segOuterR) / 2),
        startAngle,
        sweepAngle * clampedProgress,
        false,
        backdropGlowPaint,
      );
    }

    // Individual Segmented Bars
    for (var b = 0; b < blockCount; b++) {
      final blockAngle = startAngle + (b * blockSweep) + (blockSweep * 0.25);
      final isActive = b < activeBlocks;

      final pInner = Offset(
        center.dx + math.cos(blockAngle) * segInnerR,
        center.dy + math.sin(blockAngle) * segInnerR,
      );
      final pOuter = Offset(
        center.dx + math.cos(blockAngle) * segOuterR,
        center.dy + math.sin(blockAngle) * segOuterR,
      );

      if (isActive) {
        final blockGradient = SweepGradient(
          startAngle: startAngle,
          endAngle: startAngle + sweepAngle,
          colors: const [
            Color(0xFFFF7700),
            Color(0xFFFF3B3B),
            Color(0xFFFF1A1A),
          ],
          transform: GradientRotation(startAngle),
        ).createShader(Rect.fromCircle(center: center, radius: radius));

        // Active Segment Line
        canvas.drawLine(
          pInner,
          pOuter,
          Paint()
            ..shader = blockGradient
            ..strokeWidth = segStrokeWidth
            ..strokeCap = StrokeCap.round,
        );
      } else {
        // Inactive Segment Line (Subtle Dark Slot)
        canvas.drawLine(
          pInner,
          pOuter,
          Paint()
            ..color = const Color(0xFF230808)
            ..strokeWidth = segStrokeWidth * 0.8
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    // -------------------------------------------------------------------------
    // 7. Inner Dark Hub Circle & Glowing Crimson Border
    // -------------------------------------------------------------------------
    final hubRadius = radius - (radius * 0.36);

    // Hub Shadow & Dark Gradient Fill
    final hubShader = RadialGradient(
      colors: const [
        Color(0xFF141722),
        Color(0xFF0A0C12),
        Color(0xFF05060A),
      ],
      stops: const [0.0, 0.70, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: hubRadius));

    canvas.drawCircle(center, hubRadius, Paint()..shader = hubShader);

    // Glowing Crimson Inner Border Ring
    canvas.drawCircle(
      center,
      hubRadius,
      Paint()
        ..color = const Color(0xFFFF1A1A).withValues(alpha: 0.45 * glowPulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(4.0, radius * 0.04)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.03),
    );

    canvas.drawCircle(
      center,
      hubRadius,
      Paint()
        ..color = const Color(0xFFFF2A2A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.8, radius * 0.015),
    );

    // -------------------------------------------------------------------------
    // 8. White Sheen Line Pointer (Needle)
    // -------------------------------------------------------------------------
    final needleAngle = startAngle + (sweepAngle * clampedProgress);
    final needleStartR = hubRadius * 0.25;
    final needleTipR = segOuterR + (radius * 0.02);

    final needleStart = Offset(
      center.dx + math.cos(needleAngle) * needleStartR,
      center.dy + math.sin(needleAngle) * needleStartR,
    );
    final needleTip = Offset(
      center.dx + math.cos(needleAngle) * needleTipR,
      center.dy + math.sin(needleAngle) * needleTipR,
    );

    // Needle Glow Pass
    canvas.drawLine(
      needleStart,
      needleTip,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.6)
        ..strokeWidth = math.max(4.0, radius * 0.03)
        ..strokeCap = StrokeCap.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.02),
    );

    // Solid White Needle Line
    canvas.drawLine(
      needleStart,
      needleTip,
      Paint()
        ..color = Colors.white
        ..strokeWidth = math.max(2.2, radius * 0.018)
        ..strokeCap = StrokeCap.round,
    );

    // Small Hub Center Dot on Needle Base
    canvas.drawCircle(
      center,
      math.max(3.0, radius * 0.025),
      Paint()..color = Colors.white,
    );

    // -------------------------------------------------------------------------
    // 9. Bottom Curved Crimson Accent Arc (Base Glass Reflection)
    // -------------------------------------------------------------------------
    final bottomArcCenter = Offset(size.width / 2, size.height * 0.94);
    final bottomArcRect = Rect.fromCenter(
      center: bottomArcCenter,
      width: size.width * 0.85,
      height: size.height * 0.35,
    );

    // Soft Ambient Glow underneath
    canvas.drawArc(
      bottomArcRect,
      math.pi * 1.08,
      math.pi * 0.84,
      false,
      Paint()
        ..color = const Color(0xFFFF3B3B).withValues(alpha: 0.35 * glowPulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(5.0, radius * 0.04)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.035),
    );

    // Crisp Reflection Arc
    canvas.drawArc(
      bottomArcRect,
      math.pi * 1.08,
      math.pi * 0.84,
      false,
      Paint()
        ..color = const Color(0xFFFF4D4D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.6, radius * 0.014),
    );
  }

  @override
  bool shouldRepaint(covariant ImmuneGaugePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.glowPulse != glowPulse;
  }
}

