import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Rotating 3D sci-fi pedestal platform + glowing blue circular hologram grid behind the body.
class PlatformRingOverlayPainter extends CustomPainter {
  PlatformRingOverlayPainter({
    required this.ringT,
    this.centerYFactor = 0.84,
  });

  final double ringT;
  final double centerYFactor;

  static const _blueMain = Color(0xFF003BE5);
  static const _blueBright = Color(0xFF007BFF);
  static const _cyanGlow = Color(0xFF00E5FF);
  static const _amberArc = Color(0xFFFF9D26);

  @override
  void paint(Canvas canvas, Size size) {
    // A. Glowing Blue Circular Background Disc & Hologram Grid behind body core
    final bodyCenter = Offset(size.width * 0.5, size.height * 0.36);
    final bgRadius = size.width * 0.38;

    // 1. Soft Radial Blue/Cyan Hologram Aura Disc behind body
    canvas.drawCircle(
      bodyCenter,
      bgRadius * 1.15,
      Paint()
        ..shader = ui.Gradient.radial(
          bodyCenter,
          bgRadius * 1.15,
          [
            _cyanGlow.withValues(alpha: 0.18),
            _blueMain.withValues(alpha: 0.12),
            Colors.transparent,
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    // 2. Concentric Hologram Circular Grid Rings
    final circlePaint = Paint()
      ..color = _cyanGlow.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawCircle(bodyCenter, bgRadius * 0.95, circlePaint);
    canvas.drawCircle(bodyCenter, bgRadius * 0.65, circlePaint);
    canvas.drawCircle(bodyCenter, bgRadius * 0.35, circlePaint);

    // 3. Rotating Dashed Circular Scanner Arc behind body
    final rotAngle = ringT * math.pi * 2;
    final arcPaint = Paint()
      ..color = _cyanGlow.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    final arcRect = Rect.fromCircle(center: bodyCenter, radius: bgRadius * 0.95);
    for (int i = 0; i < 4; i++) {
      canvas.drawArc(
        arcRect,
        rotAngle + (i * math.pi / 2) + 0.2,
        0.5,
        false,
        arcPaint,
      );
    }

    // B. Rotating 3D Sci-Fi Pedestal Platform Overlay under feet
    final c = Offset(size.width * 0.5, size.height * centerYFactor);
    final baseW = size.width * 0.78;
    final baseH = baseW * 0.32; // 3D perspective ellipse ratio

    // 1. Soft Cyan/Blue Bottom Radial Glow
    final glowRect = Rect.fromCenter(center: c, width: baseW * 1.20, height: baseH * 1.40);
    canvas.drawOval(
      glowRect,
      Paint()
        ..shader = ui.Gradient.radial(
          c,
          baseW * 0.58,
          [
            _cyanGlow.withValues(alpha: 0.35),
            _blueMain.withValues(alpha: 0.18),
            Colors.transparent,
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    // 2. Outer Dark Blue Ring (Layer 1)
    final outerOval = Rect.fromCenter(center: c, width: baseW, height: baseH);
    canvas.drawOval(
      outerOval,
      Paint()
        ..color = _blueMain
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6,
    );
    canvas.drawOval(
      outerOval,
      Paint()
        ..color = _blueBright.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Outer Perimeter White Dots
    const dotCount = 22;
    for (var i = 0; i < dotCount; i++) {
      final angle = (i / dotCount) * math.pi * 2 + (ringT * math.pi * 0.18);
      final px = c.dx + math.cos(angle) * (baseW * 0.49);
      final py = c.dy + math.sin(angle) * (baseH * 0.49);
      canvas.drawCircle(
        Offset(px, py),
        2.0,
        Paint()..color = Colors.white.withValues(alpha: 0.92),
      );
    }

    // 3. Middle Radial Segmented Disc (Layer 2)
    final midW = baseW * 0.84;
    final midH = baseH * 0.84;
    final midOval = Rect.fromCenter(center: c, width: midW, height: midH);

    // Dark blue fill band
    canvas.drawOval(
      midOval,
      Paint()
        ..color = const Color(0xFF001452).withValues(alpha: 0.85)
        ..style = PaintingStyle.fill,
    );
    canvas.drawOval(
      midOval,
      Paint()
        ..color = _blueBright
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Radial dash segments around middle ring
    final rot = ringT * math.pi * 2 * 0.12;
    const segCount = 30;
    final dashPaint = Paint()
      ..color = _cyanGlow.withValues(alpha: 0.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;

    for (var s = 0; s < segCount; s++) {
      if (s % 2 == 0) continue;
      canvas.drawArc(
        midOval,
        rot + (s / segCount) * math.pi * 2,
        (math.pi * 2 / segCount) * 0.65,
        false,
        dashPaint,
      );
    }

    // 4. Inner Cyan Ring + Amber Arc Segment (Layer 3)
    final innerW = baseW * 0.62;
    final innerH = baseH * 0.62;
    final innerOval = Rect.fromCenter(center: c, width: innerW, height: innerH);

    canvas.drawOval(
      innerOval,
      Paint()
        ..color = _cyanGlow
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );
    canvas.drawOval(
      innerOval,
      Paint()
        ..color = _cyanGlow.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Glowing Amber Arc Segment on right side
    final amberRot = -rot * 1.2;
    canvas.drawArc(
      innerOval,
      amberRot + 0.15,
      1.35,
      false,
      Paint()
        ..color = _amberArc
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.8
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      innerOval,
      amberRot + 0.15,
      1.35,
      false,
      Paint()
        ..color = _amberArc.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.5
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // 5. White/Cyan Center Platform Disc (under feet)
    final centerW = baseW * 0.38;
    final centerH = baseH * 0.38;
    final centerOval = Rect.fromCenter(center: c.translate(0, -2), width: centerW, height: centerH);

    // Platform gradient fill
    canvas.drawOval(
      centerOval,
      Paint()
        ..shader = ui.Gradient.radial(
          c.translate(0, -4),
          centerW * 0.5,
          [
            Colors.white.withValues(alpha: 0.98),
            const Color(0xFFA6F2FF).withValues(alpha: 0.85),
            _cyanGlow.withValues(alpha: 0.45),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );
    canvas.drawOval(
      centerOval,
      Paint()
        ..color = _cyanGlow
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant PlatformRingOverlayPainter oldDelegate) {
    return oldDelegate.ringT != ringT ||
        oldDelegate.centerYFactor != centerYFactor;
  }
}

/// Clean horizontal connector lines + pulsing hotspot dots.
class CalloutLinksPainter extends CustomPainter {
  CalloutLinksPainter({
    required this.highlights,
    required this.pulse,
  });

  final List<
      ({
        String id,
        Offset hotspot,
        Offset cardEdge,
        Color color,
        bool isInfo,
      })> highlights;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    for (final h in highlights) {
      final cardEdge = h.cardEdge;
      if (cardEdge != Offset.zero) {
        canvas.drawLine(
          cardEdge,
          h.hotspot,
          Paint()
            ..color = h.color.withValues(alpha: 0.85)
            ..strokeWidth = 1.6
            ..strokeCap = StrokeCap.round,
        );
      }

      if (h.isInfo) {
        // Green target ring for neck (concentric target ring + pulse glow + center core)
        final ringRadius = 9.0 + pulse * 2.5;
        final targetRingPaint = Paint()
          ..color = h.color.withValues(alpha: 0.90)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8;
        canvas.drawCircle(h.hotspot, ringRadius, targetRingPaint);

        final outerAuraPaint = Paint()
          ..color = h.color.withValues(alpha: 0.30)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.0
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
        canvas.drawCircle(h.hotspot, ringRadius + 3, outerAuraPaint);

        canvas.drawCircle(h.hotspot, 4.0, Paint()..color = h.color);
        canvas.drawCircle(h.hotspot, 1.8, Paint()..color = Colors.white);
      } else {
        // Hotspot glow aura for warning tags (lungs, knee)
        final r = 4.5 + pulse * 1.2;
        canvas.drawCircle(
          h.hotspot,
          r * 2.8,
          Paint()
            ..color = h.color.withValues(alpha: 0.40)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
        // Hotspot outer colored circle
        canvas.drawCircle(h.hotspot, r, Paint()..color = h.color);
        // Hotspot inner white core
        canvas.drawCircle(
          h.hotspot,
          r * 0.45,
          Paint()..color = Colors.white,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CalloutLinksPainter oldDelegate) {
    return oldDelegate.pulse != pulse ||
        oldDelegate.highlights != highlights;
  }
}
