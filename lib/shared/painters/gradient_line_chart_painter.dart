import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../features/phenotype/data/phenotype_models.dart';

/// Activity line chart matching Phenotype design:
/// green→yellow→red stroke, cyan nodes, dotted grid, dashed threshold.
class GradientLineChartPainter extends CustomPainter {
  GradientLineChartPainter({
    required this.series,
    required this.drawProgress,
    this.morphFrom,
    this.morphT = 1.0,
  });

  final ChartSeriesData series;
  final double drawProgress;
  final ChartSeriesData? morphFrom;
  final double morphT;

  static const _green = Color(0xFFA2FF00);
  static const _yellow = Color(0xFFF5C542);
  static const _orange = Color(0xFFFF8A3D);
  static const _red = Color(0xFFFF3B3B);
  static const _cyanDot = Color(0xFF7EE8FF);

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 36.0;
    const rightPad = 8.0;
    const topPad = 6.0;
    const bottomPad = 22.0;

    final chartRect = Rect.fromLTRB(
      leftPad,
      topPad,
      size.width - rightPad,
      size.height - bottomPad,
    );

    _drawBackground(canvas, chartRect);
    _drawGrid(canvas, chartRect);
    _drawThreshold(canvas, chartRect);
    _drawAxesLabels(canvas, chartRect);

    final points = _resolvedPoints(chartRect);
    if (points.length < 2) return;

    final path = _smoothPath(points);
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;

    final totalLen = metrics.fold<double>(0, (s, m) => s + m.length);
    final drawLen = totalLen * drawProgress.clamp(0.0, 1.0);

    var drawn = 0.0;
    for (final metric in metrics) {
      final remaining = drawLen - drawn;
      if (remaining <= 0) break;
      final extractLen = math.min(metric.length, remaining);
      final extract = metric.extractPath(0, extractLen);

      canvas.drawPath(
        extract,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..shader = ui.Gradient.linear(
            Offset(chartRect.left, chartRect.center.dy),
            Offset(chartRect.right, chartRect.center.dy),
            const [_green, _yellow, _orange, _red],
            const [0.0, 0.35, 0.65, 1.0],
          ),
      );

      drawn += extractLen;
    }

    if (drawProgress > 0.72) {
      final opacity = ((drawProgress - 0.72) / 0.28).clamp(0.0, 1.0);
      for (final p in points) {
        canvas.drawCircle(
          p,
          3.4,
          Paint()..color = _cyanDot.withValues(alpha: opacity),
        );
        canvas.drawCircle(
          p,
          1.4,
          Paint()..color = Colors.white.withValues(alpha: 0.9 * opacity),
        );
      }
    }
  }

  void _drawBackground(Canvas canvas, Rect chartRect) {
    final rrect = RRect.fromRectAndRadius(chartRect, const Radius.circular(6));
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = ui.Gradient.linear(
          chartRect.topCenter,
          chartRect.bottomCenter,
          [
            const Color(0xFF0C2A0C).withValues(alpha: 0.75),
            const Color(0xFF0A0A0A).withValues(alpha: 0.55),
            const Color(0xFF2A0808).withValues(alpha: 0.65),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = Colors.white.withValues(alpha: 0.08),
    );
  }

  void _drawGrid(Canvas canvas, Rect chartRect) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..strokeWidth = 0.7
      ..style = PaintingStyle.stroke;

    // Horizontal dotted lines (50..100 step 10 → 6 lines)
    for (var i = 0; i <= 5; i++) {
      final y = chartRect.top + chartRect.height * (i / 5);
      _drawDottedLine(
        canvas,
        Offset(chartRect.left, y),
        Offset(chartRect.right, y),
        paint,
      );
    }

    // Vertical dotted lines (0..120 step 20 → 7 lines)
    for (var i = 0; i <= 6; i++) {
      final x = chartRect.left + chartRect.width * (i / 6);
      _drawDottedLine(
        canvas,
        Offset(x, chartRect.top),
        Offset(x, chartRect.bottom),
        paint,
      );
    }
  }

  void _drawDottedLine(Canvas canvas, Offset a, Offset b, Paint paint) {
    const dash = 3.0;
    const gap = 4.0;
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len == 0) return;
    final ux = dx / len;
    final uy = dy / len;
    var d = 0.0;
    while (d < len) {
      final x1 = a.dx + ux * d;
      final y1 = a.dy + uy * d;
      final x2 = a.dx + ux * math.min(d + dash, len);
      final y2 = a.dy + uy * math.min(d + dash, len);
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
      d += dash + gap;
    }
  }

  void _drawThreshold(Canvas canvas, Rect chartRect) {
    final ny =
        (series.threshold - series.yMin) / (series.yMax - series.yMin);
    final y = chartRect.bottom - ny * chartRect.height;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    const dash = 6.0;
    const gap = 5.0;
    var x = chartRect.left;
    while (x < chartRect.right) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dash, chartRect.right), y),
        paint,
      );
      x += dash + gap;
    }
  }

  void _drawAxesLabels(Canvas canvas, Rect chartRect) {
    final tp = TextPainter(textDirection: TextDirection.ltr);
    const style = TextStyle(
      color: Color(0xFFB0B0B0),
      fontSize: 10,
      fontFamily: 'Manrope',
      fontWeight: FontWeight.w500,
    );

    for (var i = 0; i <= 5; i++) {
      final v = series.yMax - (series.yMax - series.yMin) * (i / 5);
      final y = chartRect.top + chartRect.height * (i / 5);
      tp.text = TextSpan(text: v.round().toString(), style: style);
      tp.layout();
      tp.paint(
        canvas,
        Offset(chartRect.left - tp.width - 8, y - tp.height / 2),
      );
    }

    for (var i = 0; i <= 6; i++) {
      final v = series.xMin + (series.xMax - series.xMin) * (i / 6);
      final x = chartRect.left + chartRect.width * (i / 6);
      tp.text = TextSpan(text: v.round().toString(), style: style);
      tp.layout();
      tp.paint(canvas, Offset(x - tp.width / 2, chartRect.bottom + 8));
    }
  }

  List<Offset> _resolvedPoints(Rect chartRect) {
    final to = series.points;
    final from = morphFrom?.points;
    final result = <Offset>[];
    for (var i = 0; i < to.length; i++) {
      final target = to[i];
      final source = (from != null && i < from.length) ? from[i] : target;
      final x = _lerp(source.x, target.x, morphT);
      final y = _lerp(source.y, target.y, morphT);
      result.add(_mapPoint(x, y, chartRect));
    }
    return result;
  }

  Offset _mapPoint(double x, double y, Rect chartRect) {
    final nx = (x - series.xMin) / (series.xMax - series.xMin);
    final ny = (y - series.yMin) / (series.yMax - series.yMin);
    return Offset(
      chartRect.left + nx * chartRect.width,
      chartRect.bottom - ny * chartRect.height,
    );
  }

  Path _smoothPath(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = i > 0 ? points[i - 1] : points[i];
      final p1 = points[i];
      final p2 = points[i + 1];
      final p3 = i + 2 < points.length ? points[i + 2] : p2;

      final cp1 = Offset(
        p1.dx + (p2.dx - p0.dx) / 6,
        p1.dy + (p2.dy - p0.dy) / 6,
      );
      final cp2 = Offset(
        p2.dx - (p3.dx - p1.dx) / 6,
        p2.dy - (p3.dy - p1.dy) / 6,
      );
      path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p2.dx, p2.dy);
    }
    return path;
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  bool shouldRepaint(covariant GradientLineChartPainter oldDelegate) {
    return oldDelegate.drawProgress != drawProgress ||
        oldDelegate.morphT != morphT ||
        oldDelegate.series != series ||
        oldDelegate.morphFrom != morphFrom;
  }
}
