import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../core/theme/app_typography.dart';

/// Custom Painter for the 180° Rainbow Arc Gauge Dial with Needle Pointer.
class RainbowArcGaugePainter extends CustomPainter {
  RainbowArcGaugePainter({
    required this.value,
    this.minValue = 0.0,
    this.maxValue = 100.0,
  });

  final double value;
  final double minValue;
  final double maxValue;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.88);
    final outerRadius = math.min(size.width / 2, size.height * 0.88) - 12;
    const arcWidth = 24.0;

    // Segment definition: startFraction, endFraction, color, label
    final segments = [
      (0.00, 0.166, const Color(0xFFFF3B3B), 'VERY LOW'),
      (0.166, 0.333, const Color(0xFFFF8833), 'LOW'),
      (0.333, 0.500, const Color(0xFFFFD700), 'MODERATE'),
      (0.500, 0.666, const Color(0xFF99EE00), 'OPTIMAL'),
      (0.666, 0.833, const Color(0xFF00FF44), 'HIGH'),
      (0.833, 1.000, const Color(0xFF008833), 'VERY HIGH'),
    ];

    // ── 1. Draw Arc Segments ────────────────────────────────────────────────
    for (final seg in segments) {
      final startAngle = math.pi + (seg.$1 * math.pi);
      final sweepAngle = (seg.$2 - seg.$1) * math.pi;

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = arcWidth
        ..strokeCap = StrokeCap.butt
        ..color = seg.$3;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: outerRadius - arcWidth / 2),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      // ── Draw Outer Segment Labels ─────────────────────────────────────────
      final midFraction = (seg.$1 + seg.$2) / 2;
      final midAngle = math.pi + (midFraction * math.pi);
      final labelRadius = outerRadius + 14;
      final labelX = center.dx + labelRadius * math.cos(midAngle);
      final labelY = center.dy + labelRadius * math.sin(midAngle);

      final textSpan = TextSpan(
        text: seg.$4,
        style: TextStyle(
          fontFamily: AppFonts.display,
          color: Colors.white.withValues(alpha: 0.70),
          fontSize: 7.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      );

      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(labelX - textPainter.width / 2, labelY - textPainter.height / 2),
      );
    }

    // ── 2. Draw Inner Shadow / Dark Fill ────────────────────────────────────
    final innerPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = RadialGradient(
        colors: [
          Colors.black,
          Colors.black.withValues(alpha: 0.85),
          Colors.transparent,
        ],
        stops: const [0.0, 0.75, 1.0],
      ).createShader(
        Rect.fromCircle(center: center, radius: outerRadius - arcWidth),
      );

    canvas.drawCircle(center, outerRadius - arcWidth, innerPaint);

    // ── 3. Draw Pointer Needle ─────────────────────────────────────────────
    final normValue = ((value - minValue) / (maxValue - minValue)).clamp(0.0, 1.0);
    final needleAngle = math.pi + (normValue * math.pi);
    final needleLength = outerRadius - 16;

    final needleEnd = Offset(
      center.dx + needleLength * math.cos(needleAngle),
      center.dy + needleLength * math.sin(needleAngle),
    );

    // Glow under needle
    final needleGlowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
    canvas.drawLine(center, needleEnd, needleGlowPaint);

    // Sharp Needle Line
    final needlePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, needleEnd, needlePaint);

    // Pivot Hub
    final hubGlow = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);
    canvas.drawCircle(center, 12, hubGlow);

    final hubOuter = Paint()
      ..color = const Color(0xFF222222)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 10, hubOuter);

    final hubInner = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 7, hubInner);
  }

  @override
  bool shouldRepaint(covariant RainbowArcGaugePainter oldDelegate) {
    return oldDelegate.value != value;
  }
}
