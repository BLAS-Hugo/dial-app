import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../domain/recipes/pour_guide.dart';

/// Water on the scale over time for a [PourGuide]: solid segments are
/// pours, dashed ones are waits, and Switch phases get a valve marker on
/// the time axis (filled = closed, ring = open).
class PourChart extends StatelessWidget {
  const PourChart({super.key, required this.guide, this.height = 180});

  final PourGuide guide;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme.labelSmall!;
    return Semantics(
      label: '${guide.waterG.round()} g',
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: PourChartPainter(
            guide: guide,
            line: scheme.primary,
            wait: scheme.onSurfaceVariant,
            grid: scheme.outlineVariant,
            label: text.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}

/// A point of the chart: seconds and grams.
typedef ChartPoint = ({double s, double g});

/// One stretch of the curve.
typedef ChartSegment = ({ChartPoint from, ChartPoint to, bool pouring});

/// Pouring speed used to draw the slope of a pour, in g/s. The guide's
/// times are targets, so this is only for the drawing.
const pourRateGPerS = 6.0;

/// The curve of [guide]: each pour rises from its start at
/// [pourRateGPerS] (cut short by the next phase), then waits flat.
List<ChartSegment> chartSegments(PourGuide guide) {
  final segments = <ChartSegment>[];
  var at = (s: 0.0, g: 0.0);
  final phases = guide.phases;
  for (var i = 0; i < phases.length; i++) {
    final p = phases[i];
    final start = (s: p.atS.toDouble(), g: at.g);
    if (start.s > at.s) segments.add((from: at, to: start, pouring: false));
    at = start;
    if (p.pourG > 0) {
      final next = i + 1 < phases.length
          ? phases[i + 1].atS.toDouble()
          : guide.endS.toDouble();
      final room = math.max(next - start.s, 1.0);
      final duration = math.min(p.pourG / pourRateGPerS, room);
      final end = (s: start.s + duration, g: p.toG);
      segments.add((from: start, to: end, pouring: true));
      at = end;
    }
  }
  if (guide.endS > at.s) {
    segments.add((
      from: at,
      to: (s: guide.endS.toDouble(), g: at.g),
      pouring: false,
    ));
  }
  return segments;
}

class PourChartPainter extends CustomPainter {
  PourChartPainter({
    required this.guide,
    required this.line,
    required this.wait,
    required this.grid,
    required this.label,
  });

  final PourGuide guide;
  final Color line;
  final Color wait;
  final Color grid;
  final TextStyle label;

  static const _left = 40.0;
  static const _bottom = 22.0;
  static const _top = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTRB(
      _left,
      _top,
      size.width - 8,
      size.height - _bottom,
    );
    final maxS = math.max(guide.endS, 1).toDouble();
    final maxG = math.max(guide.waterG, 1).toDouble();
    Offset at(ChartPoint p) => Offset(
      plot.left + plot.width * p.s / maxS,
      plot.bottom - plot.height * p.g / maxG,
    );

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    canvas
      ..drawLine(plot.bottomLeft, plot.bottomRight, gridPaint)
      ..drawLine(plot.topLeft, plot.bottomLeft, gridPaint);

    // Scale readings at the end of each pour.
    final readings = {for (final p in guide.pours) p.toG};
    for (final g in readings) {
      final y = at((s: 0, g: g)).dy;
      _dashed(canvas, Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      _text(canvas, '${g.round()}', Offset(plot.left - 4, y), right: true);
    }

    final pourPaint = Paint()
      ..color = line
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final waitPaint = Paint()
      ..color = wait
      ..strokeWidth = 2;
    for (final seg in chartSegments(guide)) {
      if (seg.pouring) {
        canvas.drawLine(at(seg.from), at(seg.to), pourPaint);
      } else {
        _dashed(canvas, at(seg.from), at(seg.to), waitPaint);
      }
    }

    // Phase starts on the time axis, with the valve state for the Switch.
    final markFill = Paint()..color = line;
    final markRing = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final p in guide.phases) {
      final x = at((s: p.atS.toDouble(), g: 0)).dx;
      _text(
        canvas,
        '${p.atS ~/ 60}:${(p.atS % 60).toString().padLeft(2, '0')}',
        Offset(x, plot.bottom + 4),
        centred: true,
      );
      if (p.valve case final valve?) {
        canvas.drawCircle(
          Offset(x, plot.bottom),
          4,
          valve == Valve.closed ? markFill : markRing,
        );
      }
    }
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
    const dash = 5.0;
    const gap = 4.0;
    final total = (b - a).distance;
    if (total == 0) return;
    final dir = (b - a) / total;
    for (var d = 0.0; d < total; d += dash + gap) {
      canvas.drawLine(a + dir * d, a + dir * math.min(d + dash, total), paint);
    }
  }

  void _text(
    Canvas canvas,
    String text,
    Offset anchor, {
    bool right = false,
    bool centred = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: label),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    final dx = right
        ? anchor.dx - painter.width
        : centred
        ? anchor.dx - painter.width / 2
        : anchor.dx;
    final dy = right ? anchor.dy - painter.height / 2 : anchor.dy;
    painter
      ..paint(canvas, Offset(dx, dy))
      ..dispose();
  }

  @override
  bool shouldRepaint(PourChartPainter old) =>
      old.guide != guide ||
      old.line != line ||
      old.wait != wait ||
      old.grid != grid ||
      old.label != label;
}
