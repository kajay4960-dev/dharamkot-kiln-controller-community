// Copyright 2026 Sunil, Dharamkot Studio
// SPDX-License-Identifier: Apache-2.0

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'kiln_feature_colors.dart';

/// One temperature sample at [minute] minutes since the firing started.
class CurvePoint {
  const CurvePoint(this.minute, this.temperatureC);
  final double minute;
  final double temperatureC;
}

/// Temperature-over-time chart: planned profile (dashed) and measured
/// temperature (solid). No dependencies beyond Flutter.
class FiringCurveChart extends StatelessWidget {
  const FiringCurveChart({
    super.key,
    required this.measured,
    this.planned = const [],
    this.height = 220,
  });

  final List<CurvePoint> measured;
  final List<CurvePoint> planned;
  final double height;

  @override
  Widget build(BuildContext context) {
    final last = measured.isEmpty ? null : measured.last.temperatureC.round();
    return Semantics(
      label: last == null
          ? 'Firing chart, no data yet'
          : 'Firing chart, latest $last degrees Celsius',
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: FiringCurvePainter(
            measured: measured,
            planned: planned,
            measuredColor: KilnFeatureColors.temperature,
            plannedColor: KilnFeatureColors.target,
            gridColor: Theme.of(context).dividerColor,
            labelStyle:
                Theme.of(context).textTheme.labelSmall ??
                const TextStyle(fontSize: 10),
          ),
        ),
      ),
    );
  }
}

class FiringCurvePainter extends CustomPainter {
  FiringCurvePainter({
    required this.measured,
    required this.planned,
    required this.measuredColor,
    required this.plannedColor,
    required this.gridColor,
    required this.labelStyle,
  });

  final List<CurvePoint> measured;
  final List<CurvePoint> planned;
  final Color measuredColor;
  final Color plannedColor;
  final Color gridColor;
  final TextStyle labelStyle;

  static const double _left = 40;
  static const double _bottom = 18;

  /// Axis range covering both series, rounded up to tidy steps.
  static ({double maxMinute, double maxTemp}) range(
    List<CurvePoint> a,
    List<CurvePoint> b,
  ) {
    var maxMinute = 60.0;
    var maxTemp = 100.0;
    for (final p in [...a, ...b]) {
      maxMinute = math.max(maxMinute, p.minute);
      maxTemp = math.max(maxTemp, p.temperatureC);
    }
    return (
      maxMinute: (maxMinute / 60).ceil() * 60.0,
      maxTemp: (maxTemp / 200).ceil() * 200.0,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final r = range(measured, planned);
    final plot = Rect.fromLTRB(_left, 4, size.width - 4, size.height - _bottom);
    Offset at(CurvePoint p) => Offset(
      plot.left + plot.width * (p.minute / r.maxMinute),
      plot.bottom - plot.height * (p.temperatureC / r.maxTemp),
    );

    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 0.5;
    for (var t = 0.0; t <= r.maxTemp; t += r.maxTemp / 4) {
      final y = plot.bottom - plot.height * (t / r.maxTemp);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      _label(canvas, '${t.round()}', Offset(0, y - 6));
    }
    _label(
      canvas,
      '${(r.maxMinute / 60).round()} h',
      Offset(plot.right - 24, plot.bottom + 2),
    );

    if (planned.length > 1) {
      final paint = Paint()
        ..color = plannedColor.withValues(alpha: 0.7)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      for (var i = 0; i < planned.length - 1; i++) {
        _dashed(canvas, at(planned[i]), at(planned[i + 1]), paint);
      }
    }
    if (measured.length > 1) {
      final path = Path()..moveTo(at(measured.first).dx, at(measured.first).dy);
      for (final p in measured.skip(1)) {
        final o = at(p);
        path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = measuredColor
          ..strokeWidth = 2.2
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  void _label(Canvas canvas, String text, Offset offset) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
    const dash = 6.0, gap = 4.0;
    final total = (b - a).distance;
    if (total == 0) return;
    final dir = (b - a) / total;
    for (var d = 0.0; d < total; d += dash + gap) {
      canvas.drawLine(a + dir * d, a + dir * math.min(d + dash, total), paint);
    }
  }

  @override
  bool shouldRepaint(FiringCurvePainter old) =>
      old.measured != measured ||
      old.planned != planned ||
      old.measuredColor != measuredColor;
}
