import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// DNA double-helix for prediction score tiles.
class DnaHelixPainter extends CustomPainter {
  DnaHelixPainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final paintA = Paint()
      ..color = AppColors.onBackground.withValues(alpha: 0.9)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    final paintB = Paint()
      ..color = AppColors.accentHolo.withValues(alpha: 0.7)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final rung = Paint()
      ..color = AppColors.onBackground.withValues(alpha: 0.45)
      ..strokeWidth = 1;

    final cx = size.width / 2;
    final amp = size.width * 0.28;
    final pathA = Path();
    final pathB = Path();

    for (var i = 0; i <= 40; i++) {
      final t = i / 40;
      final y = size.height * 0.08 + size.height * 0.84 * t;
      final angle = t * math.pi * 4 + phase * math.pi * 2;
      final x1 = cx + math.sin(angle) * amp;
      final x2 = cx + math.sin(angle + math.pi) * amp;
      if (i == 0) {
        pathA.moveTo(x1, y);
        pathB.moveTo(x2, y);
      } else {
        pathA.lineTo(x1, y);
        pathB.lineTo(x2, y);
      }
      if (i % 4 == 0) {
        canvas.drawLine(Offset(x1, y), Offset(x2, y), rung);
      }
    }
    canvas.drawPath(pathA, paintA);
    canvas.drawPath(pathB, paintB);
  }

  @override
  bool shouldRepaint(covariant DnaHelixPainter oldDelegate) {
    return oldDelegate.phase != phase;
  }
}
